import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../../../providers/usuario_provider.dart';
import '../../../widgets/custom_back_header.dart';

class WorkExperienceWorkedHoursScreen extends StatefulWidget {
  final String hireId;
  final String workerName;

  const WorkExperienceWorkedHoursScreen({
    super.key,
    required this.hireId,
    required this.workerName,
  });

  @override
  State<WorkExperienceWorkedHoursScreen> createState() =>
      _WorkExperienceWorkedHoursScreenState();
}

class _WorkExperienceWorkedHoursScreenState
    extends State<WorkExperienceWorkedHoursScreen> {
  bool _loading = true;
  String? _error;

  double _totalWeeklyRegular = 0.0;
  double _totalWeeklyOvertime = 0.0;
  double _totalWeeklyDriving = 0.0;

  List<dynamic> _workedHours = [];
  int _currentPage = 1;
  int _pageSize = 25;
  int? _totalPages;

  @override
  void initState() {
    super.initState();
    _fetchWorkedHours();
  }

  Future<void> _fetchWorkedHours() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final url =
          Uri.parse(
            'https://ovion-rest.azurewebsites.net/api/Supervisor/Hours/GetByEmployee',
          ).replace(
            queryParameters: {
              'hireId': widget.hireId,
              'pageNumber': _currentPage.toString(),
              'pageSize': _pageSize.toString(),
            },
          );

      final usuarioProvider = Provider.of<UsuarioProvider>(
        context,
        listen: false,
      );
      final token = usuarioProvider.usuario?.token ?? '';

      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Extraer totales semanales (SIN REDONDEAR)
        _totalWeeklyRegular = (data['totalWeeklyRegular'] ?? 0.0).toDouble();
        _totalWeeklyOvertime = (data['totalWeeklyOvertime'] ?? 0.0).toDouble();
        _totalWeeklyDriving = (data['totalWeeklyDriving'] ?? 0.0).toDouble();

        // Extraer datos de horas trabajadas
        final workedHoursData = data['workedHours'];
        if (workedHoursData != null && workedHoursData['data'] is List) {
          _workedHours = List<dynamic>.from(workedHoursData['data']);

          if (workedHoursData['totalPages'] != null) {
            _totalPages = int.tryParse(
              workedHoursData['totalPages'].toString(),
            );
          }
        }

        setState(() {
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error loading data: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Connection error: $e';
        _loading = false;
      });
    }
  }

  String _getTypeLabel(int type) {
    switch (type) {
      case 1:
        return 'Regular';
      case 2:
        return 'Overtime';
      case 3:
        return 'Driving';
      default:
        return 'Unknown';
    }
  }

  Color _getTypeColor(int type) {
    switch (type) {
      case 1:
        return const Color(0xFFF47721); // Naranja - Regular
      case 2:
        return const Color(0xFF1E88E5); // Azul - Overtime
      case 3:
        return const Color(0xFF43A047); // Verde - Driving
      default:
        return Colors.grey;
    }
  }

  String _formatDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }

  String _formatTime(String time) {
    try {
      // time viene como "10:10:00"
      final parts = time.split(':');
      if (parts.length >= 2) {
        int hour = int.parse(parts[0]);
        int minute = int.parse(parts[1]);
        String period = hour >= 12 ? 'PM' : 'AM';
        hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
        return '$hour:${minute.toString().padLeft(2, '0')}\n$period';
      }
      return time;
    } catch (e) {
      return time;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Header con botón de regreso
          Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: CustomBackHeader(title: widget.workerName),
          ),

          // Contenido principal
          Padding(
            padding: const EdgeInsets.only(top: 130, left: 0, right: 0),
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFF47721)),
                  )
                : _error != null
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _fetchWorkedHours,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF47721),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      // Header con totales semanales
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "This week's hours:",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              children: [
                                _buildWeeklyTotal(
                                  'Regular hours',
                                  _totalWeeklyRegular,
                                  const Color(0xFFF47721),
                                ),
                                _buildWeeklyTotal(
                                  'Overtime Hours',
                                  _totalWeeklyOvertime,
                                  const Color(0xFF1E88E5),
                                ),
                                _buildWeeklyTotal(
                                  'Driving hours',
                                  _totalWeeklyDriving,
                                  const Color(0xFF43A047),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Paginación
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Text(
                                  'Page size:',
                                  style: TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2C252F),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: DropdownButton<int>(
                                    value: _pageSize,
                                    isDense: true,
                                    dropdownColor: const Color(0xFF2C252F),
                                    underline: const SizedBox.shrink(),
                                    icon: const Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                    onChanged: (v) {
                                      if (v == null) return;
                                      setState(() {
                                        _pageSize = v;
                                        _currentPage = 1;
                                      });
                                      _fetchWorkedHours();
                                    },
                                    items: [25, 50, 75, 100].map((v) {
                                      return DropdownMenuItem<int>(
                                        value: v,
                                        child: Text('$v'),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.chevron_left,
                                    color: Colors.white,
                                  ),
                                  onPressed: _currentPage > 1
                                      ? () {
                                          setState(
                                            () =>
                                                _currentPage = _currentPage - 1,
                                          );
                                          _fetchWorkedHours();
                                        }
                                      : null,
                                ),
                                Container(
                                  height: 32,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2C252F),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Center(
                                    child: Text(
                                      '$_currentPage${_totalPages != null ? ' / $_totalPages' : ''}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.chevron_right,
                                    color: Colors.white,
                                  ),
                                  onPressed:
                                      (_totalPages == null ||
                                          _currentPage < _totalPages!)
                                      ? () {
                                          setState(
                                            () =>
                                                _currentPage = _currentPage + 1,
                                          );
                                          _fetchWorkedHours();
                                        }
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Lista de horas trabajadas
                      Expanded(
                        child: _workedHours.isEmpty
                            ? const Center(
                                child: Text(
                                  'No worked hours found',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                itemCount: _workedHours.length,
                                itemBuilder: (context, index) {
                                  final item = _workedHours[index];
                                  return _buildWorkedHourCard(item);
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTotal(String label, double hours, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          '$hours $label', // SIN REDONDEAR
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildWorkedHourCard(Map<String, dynamic> item) {
    final type = item['type'] ?? 0;
    final typeLabel = _getTypeLabel(type);
    final typeColor = _getTypeColor(type);
    final workingDate = _formatDate(item['workingDate'] ?? '');
    final startTime = _formatTime(item['startTime'] ?? '');
    final endTime = _formatTime(item['endTime'] ?? '');
    final totalHours = item['totalHours'] ?? 0.0;
    final lunchTime = item['lunchTime'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          // Primera fila: Fecha y Tipo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Fecha
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DATE',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    workingDate,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
              // Tipo
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: typeColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  typeLabel.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Colors.white10, height: 1),
          const SizedBox(height: 16),

          // Segunda fila: Start Time, End Time, Lunch Break, Total Hours
          Row(
            children: [
              // Start Time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'START\nTIME',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      startTime,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
              // End Time
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'END\nTIME',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      endTime,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFF47721),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // Lunch Break
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'MINUTES\nDEDUCTED FOR\nLUNCH BREAK',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lunchTime != null ? '$lunchTime' : '—',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                  ],
                ),
              ),
              // Total Hours
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'TOTAL\nHOURS',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$totalHours',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
