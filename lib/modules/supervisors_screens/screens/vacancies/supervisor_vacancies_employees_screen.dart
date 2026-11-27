import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../models/supervisor_employee_model.dart';
import '../../../../services/supervisor_vacancy_service.dart';
import '../../../../widgets/custom_top_button.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../services/supervisor_feedback_service.dart';
import 'supervisor_add_per_diems_screen.dart';
import 'supervisor_register_worked_hours_screen.dart';
import 'supervisor_per_diems_complete_screen.dart';
import 'supervisor_worked_hours_complete_screen.dart';
import 'supervisor_profile_vacancies_screen.dart';

class SupervisorVacanciesEmployeesScreen extends StatefulWidget {
  final String vacancyId;
  final String? projectId; // Can be null

  const SupervisorVacanciesEmployeesScreen({
    super.key,
    required this.vacancyId,
    this.projectId,
  });

  @override
  State<SupervisorVacanciesEmployeesScreen> createState() =>
      _SupervisorVacanciesEmployeesScreenState();
}

class _SupervisorVacanciesEmployeesScreenState
    extends State<SupervisorVacanciesEmployeesScreen> {
  List<SupervisorEmployee> _employees = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchEmployees();
  }

  Future<void> _fetchEmployees() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token != null) {
      final employees = await SupervisorVacancyService.getEmployeesGroup(
        token: token,
        vacancyId: widget.vacancyId,
        projectId: widget.projectId,
      );
      if (mounted) {
        setState(() {
          _employees = employees;
          _isLoading = false;
        });
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  final Set<String> _selectedIds = {};

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool hasSelection = _selectedIds.isNotEmpty;
    String roleText = _employees.isNotEmpty ? _employees.first.role : '';

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            CustomTopButton(
              text: 'Vacancy Employees',
              onTap: () => Navigator.pop(context),
              icon: Icons.arrow_back,
            ),
            const SizedBox(height: 16),

            // Role and Bulk Action Section
            if (_employees.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Vacancy: $roleText',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: PopupMenuButton<String>(
                  enabled: hasSelection,
                  onSelected: (value) {
                    if (value == 'per_diems') {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => SupervisorAddPerDiemsScreen(
                          hiresId: _selectedIds.toList(),
                        ),
                      ).then((result) {
                        if (result == true) {
                          setState(() => _selectedIds.clear());
                        }
                      });
                    } else if (value == 'hours') {
                      // "Last week" logic: Yesterday + 6 days prior (7 days total).
                      // Exclude today as it hasn't finished.
                      final now = DateTime.now();
                      final yesterday = now.subtract(const Duration(days: 1));

                      final maxDate = DateTime(
                        yesterday.year,
                        yesterday.month,
                        yesterday.day,
                        23,
                        59,
                        59,
                      );
                      final minDate = DateTime(
                        yesterday.year,
                        yesterday.month,
                        yesterday.day,
                      ).subtract(const Duration(days: 6));

                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) =>
                            SupervisorRegisterWorkedHoursScreen(
                              hiresId: _selectedIds.toList(),
                              minDate: minDate,
                              maxDate: maxDate,
                            ),
                      ).then((result) {
                        if (result == true) {
                          setState(() => _selectedIds.clear());
                        }
                      });
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'hours',
                      child: Text('Add worked hours'),
                    ),
                    const PopupMenuItem(
                      value: 'per_diems',
                      child: Text('Add per diems'),
                    ),
                  ],
                  offset: const Offset(0, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Opacity(
                    opacity: hasSelection ? 1.0 : 0.5,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text(
                            'Action',
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(Icons.keyboard_arrow_down, color: Colors.black),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    )
                  : _employees.isEmpty
                  ? const Center(
                      child: Text(
                        'No workers found',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _employees.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final emp = _employees[index];
                        return _EmployeeCard(
                          employee: emp,
                          vacancyId: widget.vacancyId,
                          isSelected: _selectedIds.contains(emp.hireId),
                          onSelectionChanged: (val) {
                            if (val != null) _toggleSelection(emp.hireId);
                          },
                          onRefresh: _fetchEmployees,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmployeeCard extends StatefulWidget {
  final SupervisorEmployee employee;
  final String vacancyId;
  final bool isSelected;
  final ValueChanged<bool?> onSelectionChanged;
  final VoidCallback onRefresh;

  const _EmployeeCard({
    required this.employee,
    required this.vacancyId,
    required this.isSelected,
    required this.onSelectionChanged,
    required this.onRefresh,
  });

  @override
  State<_EmployeeCard> createState() => _EmployeeCardState();
}

class _EmployeeCardState extends State<_EmployeeCard> {
  // Removed _isExpanded state

  Color _getStatusColor(int status) {
    switch (status) {
      case 1:
        return const Color(0xFF2E7D32); // Active Green
      case 2:
        return Colors.grey; // Inactive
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

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final contractPeriod =
        '${_formatDate(widget.employee.contractStart)} - ${_formatDate(widget.employee.contractEnd)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Checkbox + Name + Status Badge (moved here)
          Row(
            children: [
              if (widget.employee.status == 1) ...[
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: widget.isSelected,
                    onChanged: widget.onSelectionChanged,
                    side: const BorderSide(color: Colors.white, width: 2),
                    checkColor: const Color(0xFFF47721),
                    activeColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  widget.employee.workerName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              // Status Badge (moved from body)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _getStatusColor(
                    widget.employee.status,
                  ).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _getStatusText(widget.employee.status),
                  style: TextStyle(
                    color: _getStatusColor(widget.employee.status),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const Divider(color: Colors.white24, height: 24),

          // Content Fields
          _buildInfoField('Role', widget.employee.role),
          _buildInfoField('Contract Period', contractPeriod),
          _buildInfoField(
            'Worked Hours',
            '${widget.employee.workedHours.toStringAsFixed(2)} hrs',
          ),

          // Rating
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Rating',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                _buildStarRating(widget.employee.feedback.rating),
              ],
            ),
          ),

          _buildInfoField(
            'Review',
            widget.employee.feedback.comment.isEmpty
                ? 'N/A'
                : widget.employee.feedback.comment,
          ),
          _buildInfoField(
            'Change reason',
            widget.employee.changeReason.isEmpty
                ? 'N/A'
                : widget.employee.changeReason,
          ),

          const SizedBox(height: 16),

          // View Button (Moved here)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDA6C21),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SupervisorProfileVacanciesScreen(
                      userId: widget.employee.userId,
                      applicationId: widget.employee.applicationId,
                      hireId: widget.employee.hireId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.visibility, color: Colors.white, size: 20),
              label: const Text(
                'View',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Options Button (Renamed from Actions)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF47721),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                disabledBackgroundColor: Colors.grey,
              ),
              onPressed: widget.employee.status == 1
                  ? _showActionsDialog
                  : null,
              icon: const Icon(Icons.settings, color: Colors.white, size: 20),
              label: const Text(
                'Options',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStarRating(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Icons.star,
          color: index < rating ? const Color(0xFFFFC107) : Colors.grey,
          size: 20,
        );
      }),
    );
  }

  Widget _buildInfoField(
    String label,
    String value, {
    bool isStatus = false,
    int statusCode = 0,
  }) {
    if (isStatus) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(statusCode).withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getStatusText(statusCode),
                style: TextStyle(
                  color: _getStatusColor(statusCode),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionsDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF2C252F),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFF47721), width: 1),
          ),
          title: const Text(
            'Options',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildActionButton('Manage Worked Hours', () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SupervisorWorkedHoursCompleteScreen(
                      employee: widget.employee,
                    ),
                  ),
                ).then((_) => widget.onRefresh());
              }),
              const SizedBox(height: 12),
              _buildActionButton('Add Feedback', () {
                Navigator.pop(context);
                _showFeedbackModal();
              }),
              const SizedBox(height: 12),
              _buildActionButton('Manage Per diems', () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SupervisorPerDiemsCompleteScreen(
                      employee: widget.employee,
                    ),
                  ),
                ).then((_) => widget.onRefresh());
              }),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF47721),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFeedbackModal() {
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            opaque: false,
            pageBuilder: (BuildContext context, _, _) =>
                _FeedbackDialog(employee: widget.employee),
          ),
        )
        .then((result) {
          if (result == true) {
            // success
            widget.onRefresh();
          }
        });
  }

  // Helper widget for dialog buttons to keep code clean
  Widget _buildActionButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(
          0xFF383838,
        ), // Slightly lighter dark for buttons
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.white10),
        ),
        elevation: 0,
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.white70),
        ],
      ),
    );
  }
}

class _FeedbackDialog extends StatefulWidget {
  final SupervisorEmployee employee;

  const _FeedbackDialog({required this.employee});

  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog> {
  late int _rating;
  late TextEditingController _commentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _rating = widget.employee.feedback.rating;
    _commentController = TextEditingController(
      text: widget.employee.feedback.comment,
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);

    final token = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    ).usuario?.token;
    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    String? error;
    final feedbackId = widget.employee.feedback.feedbackId;
    final isUpdate = feedbackId.isNotEmpty;

    if (isUpdate) {
      error = await SupervisorFeedbackService.updateFeedback(
        token: token,
        hireId: widget.employee.hireId,
        rating: _rating,
        comment: _commentController.text,
        feedbackId: feedbackId,
      );
    } else {
      error = await SupervisorFeedbackService.addFeedback(
        token: token,
        hireId: widget.employee.hireId,
        rating: _rating,
        comment: _commentController.text,
      );
    }

    setState(() => _isLoading = false);

    if (error == null) {
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => CustomAlertDialog(
            title: 'Success',
            message: isUpdate
                ? 'Feedback updated successfully.'
                : 'Feedback registered successfully.',
            icon: Icons.check_circle_outline,
            iconColor: Colors.green,
            onOk: () {
              Navigator.pop(ctx);
              Navigator.pop(context, true);
            },
          ),
        );
      }
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => CustomAlertDialog(title: 'Error', message: error!),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(
        alpha: 0.85,
      ), // Dark dimmed background
      body: Stack(
        // Remove alignment to allow full screen content if needed, but Center is better for modal
        children: [
          // Close on tap outside
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(color: Colors.transparent),
          ),

          Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              // Using BackdropFilter locally if we wanted local blur,
              // but the requested image looks like a full screen overlay or a centered modal on dark bg.
              // The prompt says "modo oscuro con fondo desenfocado" (dark mode with blurred background).
              child: Container(
                width: MediaQuery.of(context).size.width * 0.9,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(
                    0xFF1E1E1E,
                  ).withValues(alpha: 0.95), // Dark surface
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black54,
                      blurRadius: 20,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Register Feedback',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Stars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        return IconButton(
                          icon: Icon(
                            Icons.star,
                            color: index < _rating
                                ? const Color(0xFFFFC107)
                                : Colors.grey,
                            size: 32,
                          ),
                          onPressed: () => setState(() => _rating = index + 1),
                        );
                      }),
                    ),
                    Text(
                      '($_rating)',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Comment Field
                    Align(
                      alignment: Alignment.centerLeft,
                      child: const Text(
                        'Comment',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C2C2C),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFF47721),
                        ), // Orange border
                      ),
                      child: TextField(
                        controller: _commentController,
                        maxLines: null,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          hintText: 'Write a comment...',
                          hintStyle: TextStyle(color: Colors.white38),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.all(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Buttons
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading ? null : _submit,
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
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Text(
                                    'Send',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Icon(
                                    Icons.send,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: _isLoading
                            ? null
                            : () => Navigator.pop(context),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
