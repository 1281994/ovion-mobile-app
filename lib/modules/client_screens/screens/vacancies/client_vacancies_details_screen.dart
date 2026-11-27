import 'package:flutter/material.dart';
import '../../../../models/client_vacancy_model.dart';
import 'package:intl/intl.dart';
import '../../../../widgets/custom_top_button.dart';

import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../widgets/custom_alert_dialog.dart';

import 'client_vacancies_update_screen.dart';
import 'client_employees_move_to_another_project_screen.dart';

class ClientVacanciesDetailsScreen extends StatefulWidget {
  final ClientVacancy vacancy;

  const ClientVacanciesDetailsScreen({super.key, required this.vacancy});

  @override
  State<ClientVacanciesDetailsScreen> createState() =>
      _ClientVacanciesDetailsScreenState();
}

class _ClientVacanciesDetailsScreenState
    extends State<ClientVacanciesDetailsScreen> {
  bool _isLoading = false;
  late ClientVacancy _vacancy;

  @override
  void initState() {
    super.initState();
    _vacancy = widget.vacancy;
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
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
      case 4:
        return Colors.orange; // Pending
      case 5:
        return Colors.redAccent; // Rejected
      case 6:
        return Colors.blue; // Approved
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
      case 4:
        return 'Pending';
      case 5:
        return 'Rejected';
      case 6:
        return 'Approved';
      default:
        return 'Unknown';
    }
  }

  Future<void> _handleDelete() async {
    showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Delete Vacancy',
        message:
            'Are you sure you want to delete this vacancy? This action cannot be undone.',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.red,
        onOk: () async {
          Navigator.pop(dialogContext); // Close confirmation dialog FIRST

          setState(() => _isLoading = true);
          final userProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          ); // Use outer context
          final token = userProvider.usuario?.token;

          if (token != null) {
            final error = await ClientVacancyService.toggleStatus(
              token: token,
              vacancyId: _vacancy.vacancyId,
              status: 3, // Deleted status
            );

            if (mounted) {
              setState(() => _isLoading = false);
              if (error == null) {
                // Success - Pop the screen using the State's context
                Navigator.pop(context, true);
              } else {
                // Error - Use the screen's context
                showDialog(
                  context: context,
                  builder: (context) => CustomAlertDialog(
                    title: 'Error',
                    message: error,
                    icon: Icons.error_outline,
                    iconColor: Colors.red,
                    onOk: () => Navigator.pop(context),
                  ),
                );
              }
            }
          }
        },
        onCancel: () => Navigator.pop(dialogContext),
      ),
    );
  }

  /* Future<void> _handleSupervisorUpdate(String supervisorId) async {
    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token != null) {
      final supervisorMap = await ClientSupervisorService.getSupervisorById(
        token,
        supervisorId,
      );
      setState(() => _isLoading = false);

      if (supervisorMap != null && mounted) {
        final supervisor = ClientSupervisor.fromJson(supervisorMap);

        final result = await showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) =>
              ClientSupervisorUpdateScreen(supervisor: supervisor),
        );

        if (result == true) {
          // User requested to close the details screen and refresh the main list
          if (mounted) {
            Navigator.pop(context, true);
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not load supervisor details')),
          );
        }
      }
    } else {
      setState(() => _isLoading = false);
    }
  } */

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

                    // Header Section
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
                              color: _getStatusColor(
                                _vacancy.post?.status ?? _vacancy.status,
                              ), // Solid color
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _getStatusText(
                                _vacancy.post?.status ?? _vacancy.status,
                              ),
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
                            if (_vacancy.jobCategory != null)
                              _DetailItem(
                                'Category',
                                _vacancy.jobCategory!.name,
                              ),
                            if (_vacancy.workAvailability != null)
                              _DetailItem(
                                'Availability',
                                _vacancy.workAvailability!.name,
                              ),
                          ]),

                          const SizedBox(height: 24),

                          _buildDetailSection('Location', [
                            _DetailItem('Address', _vacancy.location),
                            _DetailItem(
                              'City/State',
                              '${_vacancy.city}, ${_vacancy.state}',
                            ),
                            _DetailItem('Zip Code', _vacancy.zipCode),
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

                          _buildDetailSection('Project', [
                            _DetailItem(
                              'Name',
                              _vacancy.project?.name ?? 'No Project Assigned',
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
                                          const SizedBox(width: 8),
                                          /* SizedBox(
                                            height: 30,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: const Color(
                                                  0xFFF47721,
                                                ),
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                    ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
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
                                          ), */
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),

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

                          // Employees Section (Conditional)
                          if (_vacancy.workers.isNotEmpty) ...[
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
                                    'Employees',
                                    style: TextStyle(
                                      color: Color(0xFFDA6C21),
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Divider(color: Colors.grey),
                                  const SizedBox(height: 8),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 45,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(
                                          0xFFF47721,
                                        ), // Orange as per image
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                      onPressed: () async {
                                        final result = await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ClientEmployeesMoveToAnotherProjectScreen(
                                                  vacancyId: _vacancy.vacancyId,
                                                ),
                                          ),
                                        );

                                        if (result == true) {
                                          // Close details and refresh main list since data changed (worker moved)
                                          if (context.mounted) {
                                            Navigator.pop(context, true);
                                          }
                                        }
                                      },
                                      child: Text(
                                        'View (${_vacancy.workers.length})',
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
                          ],

                          const SizedBox(height: 10),

                          // New Button Layout (Stacked, Inside ScrollView)
                          Column(
                            children: [
                              // Update Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF47721),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final result = await showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) =>
                                          ClientVacanciesUpdateScreen(
                                            vacancy: _vacancy,
                                          ),
                                    );

                                    if (result == true) {
                                      // Close this screen and return true to refresh the main list
                                      if (context.mounted) {
                                        Navigator.pop(context, true);
                                      }
                                    }
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        'Update',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.edit, color: Colors.white),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Delete Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  // Changed to ElevatedButton for orange filled style
                                  onPressed: _isLoading ? null : _handleDelete,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(
                                      0xFFF47721,
                                    ), // Also orange as per image request
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: const [
                                            Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.delete_outline,
                                              color: Colors.white,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                              const SizedBox(height: 30),
                            ],
                          ),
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
