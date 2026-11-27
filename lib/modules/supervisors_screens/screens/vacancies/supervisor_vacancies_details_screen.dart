import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/supervisor_vacancy_model.dart';
import '../../../../widgets/custom_top_button.dart';
import 'supervisor_vacancies_employees_screen.dart';

class SupervisorVacanciesDetailsScreen extends StatefulWidget {
  final SupervisorVacancy vacancy;

  const SupervisorVacanciesDetailsScreen({super.key, required this.vacancy});

  @override
  State<SupervisorVacanciesDetailsScreen> createState() =>
      _SupervisorVacanciesDetailsScreenState();
}

class _SupervisorVacanciesDetailsScreenState
    extends State<SupervisorVacanciesDetailsScreen> {
  late SupervisorVacancy _vacancy;

  @override
  void initState() {
    super.initState();
    _vacancy = widget.vacancy;
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 1:
        return Colors.green; // Active
      case 2:
        return const Color(0xFF8E9092); // Inactive
      case 3:
        return Colors.red; // Deleted
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(int status) {
    switch (status) {
      case 1:
        return 'Active';
      case 2:
        return 'Inactive';
      case 3:
        return 'Deleted';
      default:
        return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    CustomTopButton(
                      text: 'Vacancy Details',
                      onTap: () => Navigator.pop(context),
                      icon: Icons.arrow_back,
                    ),
                    const SizedBox(height: 32),

                    // Header Section (Centered Icon like Client Screen)
                    Center(
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 50,
                            backgroundColor: Color(0xFFDA6C21),
                            child: Icon(
                              Icons.work,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _vacancy.vacancyTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(_vacancy.status),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getStatusText(_vacancy.status),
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

                    const SizedBox(height: 32),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        children: [
                          _buildDetailSection('General Info', [
                            _DetailItem('Description', _vacancy.description),
                            _DetailItem(
                              'Positions',
                              '${_vacancy.requiredPositions}',
                            ),
                            _DetailItem('Category', _vacancy.jobCategory.name),
                            _DetailItem(
                              'Availability',
                              _vacancy.workAvailability.name,
                            ),
                          ]),

                          const SizedBox(height: 24),

                          _buildDetailSection('Location', [
                            _DetailItem(
                              'Address',
                              _vacancy.location,
                            ), // Assuming location field is address
                            _DetailItem(
                              'City/State',
                              '${_vacancy.city}, ${_vacancy.state}',
                            ),
                            if (_vacancy.zipCode != null)
                              _DetailItem('Zip Code', _vacancy.zipCode!),
                          ]),

                          const SizedBox(height: 24),

                          _buildDetailSection('Dates', [
                            _DetailItem(
                              'Start Date',
                              _formatDate(_vacancy.startDate),
                            ),
                            _DetailItem(
                              'End Date',
                              _formatDate(_vacancy.endDate),
                            ),
                            _DetailItem(
                              'Created At',
                              _formatDate(_vacancy.createdAt),
                            ),
                          ]),

                          const SizedBox(height: 24),

                          // Physical Requirements
                          Container(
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
                                  'Physical Requirements',
                                  style: TextStyle(
                                    color: Color(0xFFDA6C21),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(color: Colors.grey),
                                const SizedBox(height: 8),
                                if (_vacancy.physicalRequirements.isEmpty)
                                  const Text(
                                    'None specified',
                                    style: TextStyle(color: Colors.white54),
                                  )
                                else
                                  ..._vacancy.physicalRequirements.map(
                                    (r) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_outline,
                                            size: 16,
                                            color: Colors.orange,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              r.name,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Supervisors
                          Container(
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
                                  'Supervisors',
                                  style: TextStyle(
                                    color: Color(0xFFDA6C21),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(color: Colors.grey),
                                const SizedBox(height: 8),
                                if (_vacancy.supervisors.isEmpty)
                                  const Text(
                                    'No supervisors assigned',
                                    style: TextStyle(color: Colors.white54),
                                  )
                                else
                                  ..._vacancy.supervisors.map(
                                    (s) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.person,
                                            size: 20,
                                            color: Colors.orange,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              s.supervisorName,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          // ElevatedButton(
                                          //   style: ElevatedButton.styleFrom(
                                          //     backgroundColor: const Color(
                                          //       0xFFDA6C21,
                                          //     ),
                                          //     padding:
                                          //         const EdgeInsets.symmetric(
                                          //           horizontal: 12,
                                          //           vertical: 8,
                                          //         ),
                                          //     minimumSize: const Size(60, 30),
                                          //   ),
                                          //   onPressed: () => _updateSupervisor(
                                          //     context,
                                          //     s.supervisorId,
                                          //   ),
                                          //   child: const Text(
                                          //     'Update',
                                          //     style: TextStyle(
                                          //       color: Colors.white,
                                          //       fontSize: 12,
                                          //     ),
                                          //   ),
                                          // ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Workers (Button to View)
                          Container(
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
                                  'Assigned Workers',
                                  style: TextStyle(
                                    color: Color(0xFFDA6C21),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(color: Colors.grey),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDA6C21),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              SupervisorVacanciesEmployeesScreen(
                                                vacancyId: _vacancy.vacancyId,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'View (${_vacancy.workers.length})',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        const Icon(
                                          Icons.person,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
