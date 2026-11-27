import 'package:flutter/material.dart';
import '../../../../models/client_employee_model.dart';
import '../../../../widgets/custom_top_button.dart';

import 'package:intl/intl.dart';

class ClientProjectEmployeesDetailsScreen extends StatelessWidget {
  final ClientEmployee employee;

  const ClientProjectEmployeesDetailsScreen({
    super.key,
    required this.employee,
  });

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Active';
      case 2:
      case 0:
      default:
        return 'Inactive';
    }
  }

  @override
  Widget build(BuildContext context) {
    final hire = employee.hireDetails;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              CustomTopButton(
                text: 'Employee Details',
                onTap: () => Navigator.pop(context),
                icon: Icons.arrow_back,
              ),
              const SizedBox(height: 24),
              // Head Profile Section
              Center(
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 50,
                      backgroundColor: Color(0xFFDA6C21),
                      child: Icon(Icons.person, size: 50, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      employee.applicantName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: hire?.status == 1
                            ? Colors.green.withValues(alpha: 0.2)
                            : Colors.red,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: hire?.status == 1 ? Colors.green : Colors.red,
                        ),
                      ),
                      child: Text(
                        _getStatusText(hire?.status ?? 0),
                        style: TextStyle(
                          color: hire?.status == 1
                              ? Colors.green
                              : Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Details Cards
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    _buildDetailSection('Professional Info', [
                      _DetailItem(
                        'Last Postulated',
                        employee.lastPostulatedPosition,
                      ),
                      _DetailItem('Last Enterprise', employee.lastEnterprise),
                      _DetailItem(
                        'Hired Position',
                        hire?.vacancyTitle ?? 'N/A',
                      ),
                      _DetailItem('Enterprise', hire?.enterpriseName ?? 'N/A'),
                    ]),

                    const SizedBox(height: 24),

                    _buildDetailSection('Contract Info', [
                      _DetailItem('Start Date', _formatDate(hire?.startDate)),
                      _DetailItem('End Date', _formatDate(hire?.endDate)),
                      _DetailItem(
                        'Salary',
                        hire?.agreedSalary != null
                            ? '\$${hire!.agreedSalary}'
                            : 'N/A',
                      ),
                    ]),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailSection(String title, List<_DetailItem> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFDA6C21),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.grey),
          const SizedBox(height: 8),
          ...items.map(
            (item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 120,
                    child: Text(
                      item.label,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      item.value,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailItem {
  final String label;
  final String value;
  _DetailItem(this.label, this.value);
}
