import 'package:flutter/material.dart';
import '../../../../models/client_employee_model.dart';
import '../../../../widgets/custom_top_button.dart';

import 'package:intl/intl.dart';

class ClientEmployeesDetailsScreen extends StatelessWidget {
  final ClientEmployee employee;

  const ClientEmployeesDetailsScreen({super.key, required this.employee});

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

  Color _getStatusColor(int status) {
    switch (status) {
      case 1: // Active
        return const Color.fromARGB(120, 0, 255, 0);
      case 0: // Inactive
      case 2: // Inactive
        return const Color.fromARGB(120, 128, 128, 128);
      case 3: // Deleted
        return const Color.fromARGB(120, 255, 0, 0);
      case 4: // Archived
        return const Color.fromARGB(120, 121, 85, 72);
      default:
        return const Color.fromARGB(120, 128, 128, 128);
    }
  }

  Widget _buildDocumentsSection(List<EmployeeDocument> documents) {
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
          const Text(
            'Documents',
            style: TextStyle(
              color: Color(0xFFDA6C21),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.grey),
          const SizedBox(height: 8),
          ...documents.map(
            (doc) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.description, color: Colors.white70),
              title: Text(
                doc.name,
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
              subtitle: Text(
                'Type: ${doc.type}',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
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
                        color: _getStatusColor(hire?.status ?? 0),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _getStatusText(hire?.status ?? 0),
                        style: const TextStyle(
                          color: Colors.white,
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
                      _DetailItem('Location', hire?.location ?? 'N/A'),
                      _DetailItem('Modality', hire?.workModality ?? 'N/A'),
                    ]),

                    const SizedBox(height: 24),

                    _buildDetailSection('Application Dates', [
                      _DetailItem(
                        'Postulated At',
                        _formatDate(hire?.postulatedAt),
                      ),
                      _DetailItem('Finalist At', _formatDate(hire?.finalistAt)),
                      _DetailItem('Hiring Date', _formatDate(hire?.hiringDate)),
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

                    if (hire?.documents != null &&
                        hire!.documents.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      _buildDocumentsSection(hire.documents),
                    ],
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
