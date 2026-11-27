
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../models/labor_report_model.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/labor_report_service.dart';
import 'package:ovion/modules/supervisors_screens/screens/labor_hours/labor_report_export_utils.dart';
import 'package:ovion/modules/supervisors_screens/screens/labor_hours/supervisor_full_labor_report_list.dart';
import 'package:ovion/modules/supervisors_screens/screens/labor_hours/supervisor_summary_labor_report_list.dart';

class ClientWorkReportScreen extends StatefulWidget {
  const ClientWorkReportScreen({super.key});

  @override
  State<ClientWorkReportScreen> createState() => _ClientWorkReportScreenState();
}

class _ClientWorkReportScreenState extends State<ClientWorkReportScreen> {
  // Navigation State
  late DateTime _startDate;
  late DateTime _endDate;
  int _weekNumber = 1;
  bool _isFullReport = true; // true = Full Report, false = Summary

  // Data State
  Future<LaborReportResponse?>? _reportFuture;

  @override
  void initState() {
    super.initState();
    // Initialize Week Range
    final now = DateTime.now();
    final daysToSubtract = now.weekday - 1; // Assuming week starts Monday
    _startDate = now.subtract(Duration(days: daysToSubtract));
    // Clear time part
    _startDate = DateTime(_startDate.year, _startDate.month, _startDate.day);
    _endDate = _startDate.add(const Duration(days: 6));
    _weekNumber = _getWeekNumber(_startDate);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  int _getWeekNumber(DateTime date) {
    int dayOfYear = int.parse(DateFormat("D").format(date));
    return ((dayOfYear - date.weekday + 10) / 7).floor();
  }

  void _loadData() {
    final token = Provider.of<UsuarioProvider>(context, listen: false).usuario?.token;
    if (token != null) {
      setState(() {
        _reportFuture = LaborReportService.getLaborReport(
          token: token,
          startDate: _startDate,
          endDate: _endDate,
        );
      });
    }
  }

  void _prevWeek() {
    setState(() {
      _startDate = _startDate.subtract(const Duration(days: 7));
      _endDate = _endDate.subtract(const Duration(days: 7));
      _weekNumber = _getWeekNumber(_startDate);
    });
    _loadData();
  }

  void _nextWeek() {
    final nextWeekStart = _startDate.add(const Duration(days: 7));
    if (nextWeekStart.isAfter(DateTime.now())) return;

    setState(() {
      _startDate = nextWeekStart;
      _endDate = _endDate.add(const Duration(days: 7));
      _weekNumber = _getWeekNumber(_startDate);
    });
    _loadData();
  }

  bool get _canGoNext {
    final nextWeekStart = _startDate.add(const Duration(days: 7));
    return !nextWeekStart.isAfter(DateTime.now());
  }

  Future<void> _exportPdf(LaborReportResponse? data) async {
    if (data == null) return;
    try {
      await LaborReportExportUtils.exportGlobalPdf(data);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting PDF: $e')),
        );
      }
    }
  }

  Future<void> _exportExcel(LaborReportResponse? data) async {
    if (data == null) return;
    try {
      if (_isFullReport) {
        await LaborReportExportUtils.exportFullReportToExcel(data);
      } else {
        await LaborReportExportUtils.exportSummaryReportToExcel(data);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting Excel: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
         toolbarHeight: 0,
         backgroundColor: Colors.transparent, // Hide default app bar, using custom header
         elevation: 0,
       ),
      body: SafeArea(
        child: Transform.translate(
           offset: const Offset(0, -15),
           child: Column(
             children: [
            // 1. Week Navigator Header
            Container(
              height: 50,
              // Removed top margin/padding to move it up
              margin: const EdgeInsets.only(left: 16, right: 16, bottom: 8), 
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4), 
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, size: 16, color: Colors.black),
                    onPressed: _prevWeek,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  Expanded(
                    child: Text(
                      'Week $_weekNumber: ${DateFormat('MM/dd/yyyy').format(_startDate)} - ${DateFormat('MM/dd/yyyy').format(_endDate)}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.arrow_forward_ios, size: 16, color: _canGoNext ? Colors.black : Colors.grey),
                    onPressed: _canGoNext ? _nextWeek : null,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
            
            // 2. Tabs
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildTabButton('Full Labor Report', true),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildTabButton('Summary by Project', false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            FutureBuilder<LaborReportResponse?>(
              future: _reportFuture,
              builder: (context, snapshot) {
                 final data = snapshot.data;
                 final isLoading = snapshot.connectionState == ConnectionState.waiting;

                 return Expanded(
                   child: Column(
                     children: [
                        // 3. Export Excel Button (Context Sensitive)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: (data != null && !isLoading) ? () => _exportExcel(data) : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF37021), // Orange
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                              child: Text(
                                _isFullReport ? 'Export Full Labor Report Excel' : 'Export Summary to Excel',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                        
                        // 4. Content Area (The Cards)
                        Expanded(
                          child: isLoading 
                            ? const Center(child: CircularProgressIndicator(color: Color(0xFFF37021)))
                            : (data == null) 
                                ? const Center(child: Text('Failed to load data', style: TextStyle(color: Colors.white)))
                                : _isFullReport 
                                    ? FullLaborReportList(data: data)
                                    : SummaryLaborReportList(data: data),
                        ),

                        // 5. Bottom Export PDF Button
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(20),
                              topRight: Radius.circular(20),
                            ),
                            border: Border(top: BorderSide(color: Colors.orange, width: 1))
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: (data != null && !isLoading) ? () => _exportPdf(data) : null,
                              icon: const Icon(Icons.picture_as_pdf),
                              label: const Text('Export to PDF'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFF37021),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                     ],
                   ),
                 );
              },
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTabButton(String title, bool isTabFullReport) {
    bool isSelected = _isFullReport == isTabFullReport;
    return GestureDetector(
      onTap: () => setState(() => _isFullReport = isTabFullReport),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : const Color(0xFFF37021),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
