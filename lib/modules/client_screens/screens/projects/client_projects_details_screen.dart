import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../models/client_project_model.dart';
import '../../../../widgets/custom_top_button.dart';

import 'client_projects_add_vacancy_screen.dart';

import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_project_service.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import 'client_projects_assign_vacancies_screen.dart';

import 'client_projects_update_screen.dart';

import 'client_project_move_to_another_project_screen.dart';

class ClientProjectDetailsScreen extends StatefulWidget {
  final ClientProject project;

  const ClientProjectDetailsScreen({super.key, required this.project});

  @override
  State<ClientProjectDetailsScreen> createState() =>
      _ClientProjectDetailsScreenState();
}

class _ClientProjectDetailsScreenState
    extends State<ClientProjectDetailsScreen> {
  bool _isLoading = false;

  Future<void> _handleDelete(BuildContext context) async {
    showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Confirm Delete',
        message: 'Are you sure you want to delete this project?',
        iconColor: Colors.red,
        showCancel: true,
        okText: 'Accept',
        cancelText: 'Cancel',
        onOk: () async {
          Navigator.pop(dialogContext); // Close dialog using dialogContext

          setState(() => _isLoading = true);
          final userProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          );
          final token = userProvider.usuario?.token;

          if (token == null) {
            setState(() => _isLoading = false);
            return;
          }

          // Call ToggleStatus with status 3 (Deleted)
          final error = await ClientProjectService.toggleProjectStatus(
            token: token,
            projectId: widget.project.projectId,
            status: 3,
          );

          if (context.mounted) {
            setState(() => _isLoading = false);
            if (error == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Project deleted successfully'),
                  backgroundColor: Colors.green,
                ),
              );
              Navigator.pop(context, true); // Return true using screen context
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(error), backgroundColor: Colors.red),
              );
            }
          }
        },
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is String) {
      if (date.isEmpty) return 'N/A';
      try {
        final d = DateTime.parse(date);
        return DateFormat('MM/dd/yyyy').format(d);
      } catch (_) {
        return date;
      }
    }
    return 'N/A';
  }

  Color _getStatusColor(int status) {
    if (status == 1) return Colors.green;
    if (status == 2) return const Color(0xFF8E9092);
    if (status == 3) return Colors.red;
    return Colors.grey;
  }

  String _getStatusText(int status) {
    if (status == 1) return 'Active';
    if (status == 2) return 'Inactive';
    if (status == 3) return 'Deleted';
    return 'Unknown';
  }

  Future<void> _showAddVacancyModal(BuildContext context) async {
    final result = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => ClientAddVacancyScreen(project: widget.project),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vacancy added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      // Here we would refresh the vacancies list if it existed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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

                        // Header Section (Centered)
                        Center(
                          child: Column(
                            children: [
                              const CircleAvatar(
                                radius: 50,
                                backgroundColor: Color(0xFFDA6C21),
                                child: Icon(
                                  Icons.folder_shared,
                                  size: 50,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                ),
                                child: Text(
                                  widget.project.name,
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
                                  color: _getStatusColor(
                                    widget.project.status,
                                  ), // Solid color
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _getStatusText(widget.project.status),
                                  style: const TextStyle(
                                    color: Colors.white, // White text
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
                                _DetailItem(
                                  'Enterprise',
                                  widget.project.enterpriseName,
                                ),
                                _DetailItem(
                                  'Description',
                                  widget.project.description,
                                ),
                              ]),

                              const SizedBox(height: 24),

                              _buildDetailSection('Dates', [
                                _DetailItem(
                                  'Start Date',
                                  _formatDate(widget.project.startDate),
                                ),
                                _DetailItem(
                                  'End Date',
                                  _formatDate(widget.project.endDate),
                                ),
                                _DetailItem(
                                  'Created At',
                                  _formatDate(widget.project.createdAt),
                                ),
                                _DetailItem(
                                  'Created By',
                                  widget.project.createdByUser,
                                ),
                              ]),

                              const SizedBox(height: 24),

                              // Supervisors Section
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
                                      'Assigned Supervisors',
                                      style: TextStyle(
                                        color: Color(0xFFDA6C21),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const Divider(color: Colors.grey),
                                    const SizedBox(height: 8),
                                    if (widget.project.supervisors.isEmpty)
                                      const Text(
                                        'No supervisors assigned',
                                        style: TextStyle(color: Colors.white54),
                                      )
                                    else
                                      ...widget.project.supervisors.map(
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
                                              const SizedBox(width: 8),
                                              /*
                                              SizedBox(
                                                height: 30,
                                                child: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFFF47721),
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 12,
                                                        ),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                  ),
                                                  onPressed: () =>
                                                      _handleSupervisorUpdate(
                                                        s.supervisorId,
                                                      ),
                                                  child: const Text(
                                                    'Update',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              */
                                            ],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Workers Section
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
                                    const SizedBox(height: 8),
                                    if (widget.project.workers.isEmpty)
                                      const Text(
                                        'No workers assigned',
                                        style: TextStyle(color: Colors.white54),
                                      )
                                    else
                                      SizedBox(
                                        width: double.infinity,
                                        height: 45,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(
                                              0xFFF47721,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    ClientProjectMoveToAnotherProjectScreen(
                                                      employees: widget
                                                          .project
                                                          .workers,
                                                    ),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            'View (${widget.project.workers.length})',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 30),

                              // Action Buttons (Moved inside scrollable area)
                              _buildActionButton(
                                label: 'Update Project',
                                icon: Icons.edit_outlined,
                                onTap: () async {
                                  final result = await showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (context) =>
                                        ClientProjectsUpdateScreen(
                                          project: widget.project,
                                        ),
                                  );
                                  if (result == true && context.mounted) {
                                    Navigator.pop(context, true);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),

                              _buildActionButton(
                                label: 'Delete Project',
                                icon: Icons.delete_outline,
                                onTap: () => _handleDelete(context),
                              ),
                              const SizedBox(height: 16),

                              _buildActionButton(
                                label: 'Add Vacancy',
                                icon: Icons.add_circle_outline,
                                onTap: () => _showAddVacancyModal(context),
                              ),

                              if (widget.project.status == 1) ...[
                                const SizedBox(height: 16),
                                _buildActionButton(
                                  label: 'Assign Vacancies',
                                  icon: Icons.assignment_ind_outlined,
                                  onTap: () {
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          ClientAssignVacanciesScreen(
                                            projectId: widget.project.projectId,
                                          ),
                                    );
                                  },
                                ),
                              ],

                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Removed fixed bottom padding
              ],
            ),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.orange),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56, // Slightly taller for the "design" look
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF47721), // Common Orange
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ), // More rounded as per typical design
          elevation: 2,
        ),
        onPressed: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 12),
            Icon(icon, color: Colors.white, size: 24),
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
