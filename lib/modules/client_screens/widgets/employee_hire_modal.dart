import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../models/client_employee_model.dart';

class EmployeeHireModal extends StatelessWidget {
  final ClientEmployee employee;

  const EmployeeHireModal({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    // Determine Theme Colors (Keeping consistency with Dark Theme app but clean look)
    const headerColor = Color(0xFFDA6C21); // Orange
    const textColor = Colors.white; // White text for dark mode
    // const labelColor = Colors.grey;
    const bgColor = Color(0xFF1E1E1E); // Dark Modal Background
    const cardColor = Color(0xFF2C2C2C); // Slightly lighter for sections

    final hire = employee.hireDetails;

    // Formatting Helpers
    String formatDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return 'N/A';
      try {
        final date = DateTime.parse(dateStr);
        return DateFormat('MM/dd/yyyy').format(date);
      } catch (_) {
        return dateStr;
      }
    }

    String formatCurrency(double? amount) {
      if (amount == null) return 'N/A';
      return '\$${amount.toStringAsFixed(2)}';
    }

    return Dialog(
      backgroundColor: bgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          width:
              500, // Fixed width for desktop/tablet look, responsive on mobile
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header title "Hire"
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Hire',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.grey),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              if (hire == null)
                const Center(
                  child: Text(
                    'No hire details available',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              else ...[
                // Section 1: Vacancy Details
                _buildSection(
                  title: 'Vacancy Details',
                  color: headerColor,
                  bgColor: cardColor,
                  children: [
                    _buildRow('Title:', hire.vacancyTitle, textColor, true),
                    _buildRow('Location:', hire.location, textColor),
                    _buildRow(
                      'Work Modality:',
                      hire.workModality,
                      const Color(0xFF4CAF50),
                    ), // Greenish for modality?
                    _buildRow('Enterprise:', hire.enterpriseName, textColor),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 2: Applicant Information
                _buildSection(
                  title: 'Applicant Information',
                  color: headerColor,
                  bgColor: cardColor,
                  children: [
                    _buildRow('Name:', employee.applicantName, textColor),
                  ],
                ),
                const SizedBox(height: 16),

                // Section 3: Contract Details
                _buildSection(
                  title: 'Contract Details',
                  color: headerColor,
                  bgColor: cardColor,
                  children: [
                    _buildRow(
                      'Start Date:',
                      formatDate(hire.startDate),
                      headerColor,
                    ), // Orange Date
                    _buildRow(
                      'End Date:',
                      formatDate(hire.endDate),
                      headerColor,
                    ),
                    _buildRow(
                      'Hourly Rate:',
                      formatCurrency(hire.agreedSalary),
                      headerColor,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Color color, // Accent color for the bar
    required Color bgColor,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with accent bar
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                color: color,
                margin: const EdgeInsets.only(right: 8),
              ),
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildRow(
    String label,
    String value,
    Color valueColor, [
    bool isBold = false,
  ]) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white70, // Label color
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: valueColor,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
