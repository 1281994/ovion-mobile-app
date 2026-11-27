import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../widgets/custom_back_header.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_supervisor_service.dart';

import 'client_supervisor_update_screen.dart';

class ClientSupervisorDetailsScreen extends StatefulWidget {
  final ClientSupervisor supervisor;

  const ClientSupervisorDetailsScreen({super.key, required this.supervisor});

  @override
  State<ClientSupervisorDetailsScreen> createState() =>
      _ClientSupervisorDetailsScreenState();
}

class _ClientSupervisorDetailsScreenState
    extends State<ClientSupervisorDetailsScreen> {
  bool _isLoading = false;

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
    // 1: Active, others Inactive
    return status == 1 ? Colors.green.withValues(alpha: 0.2) : Colors.red;
  }

  Color _getStatusTextColor(int status) {
    return status == 1 ? Colors.green : Colors.white;
  }

  Color _getStatusBorderColor(int status) {
    return status == 1 ? Colors.green : Colors.red;
  }

  Future<void> _handleDelete() async {
    showDialog(
      context: context,
      builder: (ctx) => CustomAlertDialog(
        title: 'Confirm Delete',
        message:
            'Are you sure you want to delete this supervisor? This action cannot be undone.',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.red,
        okText: 'Delete',
        cancelText: 'Cancel',
        showCancel: true,
        onOk: () async {
          Navigator.pop(ctx); // Close dialog
          await _performDelete();
        },
        onCancel: () => Navigator.pop(ctx),
      ),
    );
  }

  Future<void> _performDelete() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    final s = widget.supervisor;

    // Use ToggleStatus for soft delete (status: 3) as requested
    final error = await ClientSupervisorService.toggleStatus(
      token: token,
      userId: s.userId,
      status: 3,
    );

    if (mounted) {
      if (error == null) {
        // Success
        Navigator.pop(context); // Go back to list
      } else {
        // Error
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Delete failed: $error')));
      }
    }
  }

  void _handleUpdate() {
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        pageBuilder: (context, animation, secondaryAnimation) =>
            ClientSupervisorUpdateScreen(supervisor: widget.supervisor),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(0.0, 1.0);
          const end = Offset.zero;
          const curve = Curves.easeInOut;
          var tween = Tween(
            begin: begin,
            end: end,
          ).chain(CurveTween(curve: curve));
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    ).then((result) {
      // Only pop if update was successful (indicated by returning true)
      if (result == true && mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.supervisor;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Positioned(
            top: 60,
            left: 20,
            right: 20,
            child: CustomBackHeader(title: 'Supervisor Details'),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 130),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),

                  // Head Profile Section (Centered)
                  Center(
                    child: Column(
                      children: [
                        const CircleAvatar(
                          radius: 50,
                          backgroundColor: Color(0xFFDA6C21),
                          child: Icon(
                            Icons.person,
                            size: 50,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          s.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(s.status),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _getStatusBorderColor(s.status),
                            ),
                          ),
                          child: Text(
                            _getStatusText(s.status),
                            style: TextStyle(
                              color: _getStatusTextColor(s.status),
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
                        _buildDetailSection('Contact Info', [
                          _DetailItem('Email', s.email),
                          _DetailItem('Phone', s.phoneNumber),
                          _DetailItem(
                            'Email Confirmed',
                            s.emailConfirmed ? 'Yes' : 'No',
                          ),
                        ]),

                        const SizedBox(height: 24),

                        _buildDetailSection('Address Info', [
                          _DetailItem('Address', s.addressOne),
                          _DetailItem('City', s.city),
                        ]),

                        const SizedBox(height: 24),

                        // Projects Section
                        _buildProjectsSection(s),

                        const SizedBox(height: 24),

                        _buildDetailSection('Audit Info', [
                          _DetailItem('Created At', _formatDate(s.createdAt)),
                        ]),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _handleUpdate,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDA6C21),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Update',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleDelete,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red.withValues(
                                alpha: 0.9,
                              ),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Delete',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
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
          ),
        ],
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

  Widget _buildProjectsSection(ClientSupervisor supervisor) {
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
            'Assigned Projects',
            style: TextStyle(
              color: Color(0xFFDA6C21),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: Colors.grey),
          const SizedBox(height: 8),
          if (supervisor.assignedProjects.isEmpty)
            const Text(
              'No projects assigned',
              style: TextStyle(color: Colors.white54),
            )
          else
            ...supervisor.assignedProjects.map(
              (p) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    const Icon(Icons.circle, size: 6, color: Colors.white70),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        p.name,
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
    );
  }
}

class _DetailItem {
  final String label;
  final String value;
  _DetailItem(this.label, this.value);
}
