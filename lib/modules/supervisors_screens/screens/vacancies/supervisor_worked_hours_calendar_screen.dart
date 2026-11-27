import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../../providers/usuario_provider.dart';

import 'package:intl/date_symbol_data_local.dart'; // Import this

class SupervisorWorkedHoursCalendarScreen extends StatefulWidget {
  final String userId; // Or hireId
  final String hireId; // Passed explicitly if available

  const SupervisorWorkedHoursCalendarScreen({
    super.key,
    required this.userId,
    required this.hireId,
  });

  @override
  State<SupervisorWorkedHoursCalendarScreen> createState() =>
      _SupervisorWorkedHoursCalendarScreenState();
}

class _SupervisorWorkedHoursCalendarScreenState
    extends State<SupervisorWorkedHoursCalendarScreen> {
  // Calendar State
  int _selectedYear = DateTime.now().year;
  int? _selectedMonth; // If null -> Yearly view. If set -> Monthly view.

  // Data State
  bool _isLoading = false;
  Map<String, List<dynamic>> _yearData =
      {}; // Key: "MonthIndex" (1-12), Value: List of worked hours

  // Colors

  final Color _cardDark = const Color(0xFF1E1E1E);
  final Color _orange = const Color(0xFFF47721);
  final Color _greenRegex = const Color(0xFF4CAF50); // Regular
  final Color _yellowOver = const Color(0xFFFFC107); // Overtime
  final Color _blueDriving = const Color(0xFF2196F3); // Driving

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('es_ES', null);
    _fetchYearData();
  }

  Future<void> _fetchYearData() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    // Fetch whole year: Jan 1 to Dec 31
    final startDate = DateTime(_selectedYear, 1, 1).toIso8601String();
    final endDate = DateTime(_selectedYear, 12, 31).toIso8601String();

    try {
      // URL format: /api/Supervisor/Hours/GetByEmployeeArray?hireId=...&startDate=...&endDate=...
      final uri =
          Uri.parse(
            'https://ovion-rest.azurewebsites.net/api/Supervisor/Hours/GetByEmployeeArray',
          ).replace(
            queryParameters: {
              'hireId': widget.hireId, // Using hireId as primary key
              'startDate': startDate,
              'endDate': endDate,
              // 'type': '0', // Optional? Assuming all types if omitted
            },
          );

      debugPrint('Fetching Hours URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _processData(data);
      } else {
        debugPrint(
          'Error fetching hours: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Exception fetching hours: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _processData(Map<String, dynamic> data) {
    // API returns object with "workedHours": [...]
    final List<dynamic> hours = data['workedHours'] ?? [];

    // Group by month
    final Map<String, List<dynamic>> grouped = {};
    for (var h in hours) {
      final dateStr = h['workingDate']; // "2026-01-19T00:00:00"
      if (dateStr == null) continue;
      final date = DateTime.parse(dateStr);
      final monthKey = date.month.toString();

      if (!grouped.containsKey(monthKey)) grouped[monthKey] = [];
      grouped[monthKey]!.add(h);
    }

    _yearData = grouped;
  }

  // --- Views ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Main background
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF47721),
                      ),
                    )
                  : _selectedMonth == null
                  ? _buildYearlyView()
                  : _buildMonthlyView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // If monthly view, show Back button, else show Year title
          if (_selectedMonth != null)
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => setState(() => _selectedMonth = null),
            ),

          Expanded(
            child: GestureDetector(
              onTap: _showYearPicker,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: _selectedMonth != null
                    ? MainAxisAlignment.center
                    : MainAxisAlignment.start,
                children: [
                  Text(
                    _selectedMonth != null
                        ? '${_getMonthName(_selectedMonth!)} $_selectedYear'
                        : '$_selectedYear',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.white),
                ],
              ),
            ),
          ),

          // Placeholder for totals or actions
          if (_selectedMonth == null)
            const SizedBox(width: 48), // Balance spacing
        ],
      ),
    );
  }

  // --- Year View ---

  Widget _buildYearlyView() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 months per row
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: 12,
      itemBuilder: (context, index) {
        final month = index + 1;
        return _buildMiniMonth(month);
      },
    );
  }

  Widget _buildMiniMonth(int month) {
    return GestureDetector(
      onTap: () => setState(() => _selectedMonth = month),
      child: Container(
        decoration: BoxDecoration(
          color: _cardDark,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _getMonthName(month),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _buildMiniCalendarGrid(month), // Tiny grid of dots/days
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniCalendarGrid(int month) {
    // Simple visual representation: check if day has hours -> show colored dot
    // We need to know how many days in month and start day
    final daysInMonth = DateUtils.getDaysInMonth(_selectedYear, month);
    // Simple grid: 7 columns
    // We can just show dots for days that have data
    final monthData = _yearData[month.toString()] ?? [];

    // Create a Set of days with data map: day -> color
    final Map<int, Color> dayStatus = {};
    for (var d in monthData) {
      final date = DateTime.parse(d['workingDate']);
      final type = d['type']; // 1, 2, 3
      Color c = _greenRegex;
      if (type == 2) c = _yellowOver;
      if (type == 3) c = _blueDriving;

      // Override priority: Overtime/Driving > Regular? Or show multiple dots?
      // For mini view, show "highest urgency" or mix.
      // Let's stick to last one found or priority.
      dayStatus[date.day] = c;
    }

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 2,
        crossAxisSpacing: 2,
      ),
      itemCount: daysInMonth,
      itemBuilder: (context, i) {
        final day = i + 1;
        final color = dayStatus[day];
        return Container(
          decoration: BoxDecoration(
            color: color ?? Colors.white10,
            shape: BoxShape.circle,
          ),
          margin: const EdgeInsets.all(2), // tiny dots
        );
      },
    );
  }

  // --- Monthly View ---

  Widget _buildMonthlyView() {
    if (_selectedMonth == null) return const SizedBox.shrink();

    // Summary Headers (Totals)
    // Filter data for this month
    final monthData = _yearData[_selectedMonth.toString()] ?? [];

    // Calculate totals locally since API returns totals for the REQUEST range (year)
    double totalRegular = 0;
    double totalOvertime = 0;
    double totalDriving = 0;

    for (var h in monthData) {
      final type = h['type'];
      final hrs = (h['totalHours'] ?? 0).toDouble();
      if (type == 1) {
        totalRegular += hrs;
      } else if (type == 2) {
        totalOvertime += hrs;
      } else if (type == 3) {
        totalDriving += hrs;
      }
    }

    return Column(
      children: [
        // Legend / Totals
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _buildLegendHtml(
                _greenRegex,
                '${totalRegular.toStringAsFixed(1)} Regular hours',
              ),
              const SizedBox(width: 12),
              _buildLegendHtml(
                _yellowOver,
                '${totalOvertime.toStringAsFixed(1)} Overtime hours',
              ),
              const SizedBox(width: 12),
              _buildLegendHtml(
                _blueDriving,
                '${totalDriving.toStringAsFixed(1)} Driving hours',
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Month Calendar Grid -> But user mocks show a list of days with cards?
        // User image shows a GRID of days for the month view as well.
        // "lun 01", "mar 02", etc.
        // And each cell has "9:00 am - 1:00 pm", "4 hrs", colored dot.
        Expanded(child: _buildDetailedMonthGrid(monthData)),
      ],
    );
  }

  Widget _buildDetailedMonthGrid(List<dynamic> data) {
    if (_selectedMonth == null) return const SizedBox.shrink();

    final daysInMonth = DateUtils.getDaysInMonth(
      _selectedYear,
      _selectedMonth!,
    );

    // Find what day of week starts (1=Mon, 7=Sun)

    // User image shows "dom", "lun", "mar"...
    // Grid 4 columns? Or 3? Image shows 4 columns: dom, lun, mar, mier.
    // It looks like a scrolling grid or a calendar grid.
    // Standard calendar is 7 cols.
    // The image "uploaded_image_2" shows 4 columns clearly. "dom 31, lun 01, mar 02, mier 03".
    // This looks like a custom grid, possibly scrollable.

    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4, // As seen in mockup
        childAspectRatio: 0.65, // Tall cards
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: daysInMonth, // Should we include offset for weekday alignment?
      // Mockup shows sequential days.
      // If we want alignment with weekdays (Sunday col 1?), we need blanks.
      // But mockup "dom 31" implies previous month days shown.
      // I'll stick to simple list of days for current month for now.
      itemBuilder: (context, index) {
        final day = index + 1;
        final date = DateTime(_selectedYear, _selectedMonth!, day);
        final dayOfWeek = DateFormat(
          'EEE',
          'es_ES',
        ).format(date); // Need locale? Default to EN or simple logic

        // Find data for this day
        // There could be multiple entries (shifts) per day?
        // Mockup shows multiple blocks or just one summary?
        // Mockup shows ONE block with "9:00 am - 1:00 pm".
        // If multiple shifts, maybe sum them or show first?
        // We will filter data for this day.
        final dayEntries = data.where((e) {
          final d = DateTime.parse(e['workingDate']);
          return d.year == date.year && d.month == date.month && d.day == day;
        }).toList();

        return _buildDayCard(day, dayOfWeek, dayEntries);
      },
    );
  }

  Widget _buildDayCard(int day, String dayOfWeek, List<dynamic> entries) {
    // Empty state
    if (entries.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: _cardDark,
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$dayOfWeek.          ${day.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$dayOfWeek.',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                day.toString().padLeft(2, '0'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // List of Shifts
          Expanded(
            child: ListView.separated(
              itemCount: entries.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final type = entry['type'];
                final total = entry['totalHours'] ?? 0;

                // Times from API usually "00:00:00" or ISO. Assuming "HH:mm:ss" part of ISO or substring.
                String rawStart = entry['startTime']?.toString() ?? '';
                String rawEnd = entry['endTime']?.toString() ?? '';
                String startTime = rawStart.length >= 5
                    ? rawStart.substring(0, 5)
                    : '--:--';
                String endTime = rawEnd.length >= 5
                    ? rawEnd.substring(0, 5)
                    : '--:--';

                // Convert 24h to 12h for nicer display
                try {
                  final now = DateTime.now();
                  // Handle "HH:mm:ss" or "HH:mm"
                  if (rawStart.contains(':')) {
                    final parts = rawStart.split(':');
                    final dt = DateTime(
                      now.year,
                      now.month,
                      now.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                    startTime = DateFormat('h:mm a').format(dt);
                  }
                  if (rawEnd.contains(':')) {
                    final parts = rawEnd.split(':');
                    final dt = DateTime(
                      now.year,
                      now.month,
                      now.day,
                      int.parse(parts[0]),
                      int.parse(parts[1]),
                    );
                    endTime = DateFormat('h:mm a').format(dt);
                  }
                } catch (_) {}

                Color dotColor = _greenRegex;
                if (type == 2) dotColor = _yellowOver; // Overtime
                if (type == 3) dotColor = _blueDriving; // Driving

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '$startTime - $endTime',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12),
                      child: Text(
                        '$total hrs',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendHtml(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }

  Future<void> _showYearPicker() async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: _cardDark,
          title: const Text(
            'Select Year',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, i) {
                final year = DateTime.now().year - 5 + i;
                return ListTile(
                  title: Text(
                    '$year',
                    style: TextStyle(
                      color: year == _selectedYear ? _orange : Colors.white,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, year),
                );
              },
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (picked != null && picked != _selectedYear) {
      setState(() {
        _selectedYear = picked;
        _yearData.clear();
      });
      _fetchYearData();
    }
  }

  String _getMonthName(int month) {
    const months = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    if (month < 1 || month > 12) return '';
    return months[month - 1];
  }
}
