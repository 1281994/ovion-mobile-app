import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/supervisor_project_model.dart';
import '../../../../widgets/custom_top_button.dart';

import '../vacancies/supervisor_vacancies_employees_screen.dart';

class SupervisorProjectsDetailsScreen extends StatefulWidget {
  final SupervisorProject project;

  const SupervisorProjectsDetailsScreen({super.key, required this.project});

  @override
  State<SupervisorProjectsDetailsScreen> createState() =>
      _SupervisorProjectsDetailsScreenState();
}

class _SupervisorProjectsDetailsScreenState
    extends State<SupervisorProjectsDetailsScreen> {
  late SupervisorProject _project;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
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
                      text: 'Project Details',
                      onTap: () => Navigator.pop(context),
                      icon: Icons.arrow_back,
                    ),
                    const SizedBox(height: 32),

                    // Header Section
                    Center(
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 50,
                            backgroundColor: Color(0xFFDA6C21),
                            child: Icon(
                              Icons.assignment,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Text(
                              _project.name,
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
                              color: _getStatusColor(_project.status),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getStatusText(_project.status),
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
                            _DetailItem('Description', _project.description),
                            _DetailItem('Created By', _project.createdBy),
                            _DetailItem('Enterprise', _project.enterpriseName),
                          ]),

                          const SizedBox(height: 24),

                          _buildDetailSection('Dates', [
                            _DetailItem(
                              'Start Date',
                              _formatDate(_project.startDate),
                            ),
                            _DetailItem(
                              'End Date',
                              _formatDate(_project.endDate),
                            ),
                            _DetailItem(
                              'Created At',
                              _formatDate(_project.createdAt),
                            ),
                          ]),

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
                                if (_project.supervisors.isEmpty)
                                  const Text(
                                    'No supervisors assigned',
                                    style: TextStyle(color: Colors.white54),
                                  )
                                else
                                  ..._project.supervisors.map(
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

                          // Workers (assuming structure if available, otherwise generic)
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
                                  'Workers',
                                  style: TextStyle(
                                    color: Color(0xFFDA6C21),
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Divider(color: Colors.grey),
                                const SizedBox(height: 8),
                                if (_project.workers.isEmpty)
                                  const Text(
                                    'No workers assigned',
                                    style: TextStyle(color: Colors.white54),
                                  )
                                else
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFDA6C21,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        elevation: 0,
                                      ),
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                SupervisorVacanciesEmployeesScreen(
                                                  vacancyId: '',
                                                  projectId: _project.projectId,
                                                ),
                                          ),
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            'View (${_project.workers.length})',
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
