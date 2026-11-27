import 'package:flutter/material.dart';
import '../../../../models/labor_report_model.dart';
import 'package:intl/intl.dart';

class FullLaborReportList extends StatelessWidget {
  final LaborReportResponse data;

  const FullLaborReportList({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Flatten data
    final List<Map<String, dynamic>> flatList = [];
    for (var ent in data.enterprises) {
      for (var vac in ent.vacancies) {
        for (var worker in vac.workers) {
          flatList.add({
            'enterprise': ent.enterpriseName,
            'project': vac.projectName,
            'worker': worker,
          });
        }
      }
    }

    if (flatList.isEmpty) {
      return const Center(
        child: Text(
          'No data found for this period',
          style: TextStyle(color: Colors.white),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: flatList.length,
      itemBuilder: (context, index) {
        final item = flatList[index];
        final String enterprise = item['enterprise'];
        final String project = item['project'];
        final LaborReportWorker worker = item['worker'];

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.orange,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            worker.userName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$enterprise - $project',
                            style: TextStyle(
                              color: Colors.grey[400],
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatDate(worker.workedDateStart)} - ${_formatDate(worker.workedDateEnd)}',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2C),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.orange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            "TOTAL",
                            style: TextStyle(color: Colors.grey, fontSize: 10),
                          ),
                          Text(
                            '${worker.totalHours.toStringAsFixed(1)} h',
                            style: const TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatItem(
                      'Regular',
                      worker.hours.toStringAsFixed(1),
                      Colors.greenAccent,
                    ),
                    _buildVerticalDivider(),
                    _buildStatItem(
                      'Overtime',
                      worker.overtimeHours.toStringAsFixed(1),
                      Colors.orangeAccent,
                    ),
                    _buildVerticalDivider(),
                    _buildStatItem(
                      'Per Diem',
                      '\$${worker.perDiem.toStringAsFixed(2)}',
                      Colors.purpleAccent,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVerticalDivider() {
    return Container(height: 24, width: 1, color: Colors.white10);
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}
