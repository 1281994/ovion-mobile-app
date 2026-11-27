import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/supervisor_worked_hours_service.dart';
import '../../../../models/supervisor_worked_hours_model.dart';
import '../../../../models/supervisor_employee_model.dart';
import '../../../../widgets/custom_top_button.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import 'supervisor_register_worked_hours_screen.dart';
import 'supervisor_update_worked_hours_screen.dart';

class SupervisorWorkedHoursCompleteScreen extends StatefulWidget {
  final SupervisorEmployee employee;

  const SupervisorWorkedHoursCompleteScreen({
    super.key,
    required this.employee,
  });

  @override
  State<SupervisorWorkedHoursCompleteScreen> createState() =>
      _SupervisorWorkedHoursCompleteScreenState();
}

class _SupervisorWorkedHoursCompleteScreenState
    extends State<SupervisorWorkedHoursCompleteScreen> {
  bool _isLoading = true;
  bool _showWarning = true;
  double _totalRegular = 0.0;
  double _totalOvertime = 0.0;
  double _totalDriving = 0.0;
  List<WorkedHourItem> _workedHours = [];

  @override
  void initState() {
    super.initState();
    _fetchAllWorkedHours();
  }

  Future<void> _fetchAllWorkedHours() async {
    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    // print('Fetching worked hours for hireId: ${widget.employee.hireId}');
    // First fetch to get total records
    final initialResponse = await SupervisorWorkedHoursService.getByEmployee(
      token: token,
      hireId: widget.employee.hireId,
      pageNumber: 1,
      pageSize: 1,
    );

    if (initialResponse != null) {
      final totalRecords = initialResponse.workedHours.totalRecords;

      if (totalRecords > 0) {
        // Fetch all records
        final fullResponse = await SupervisorWorkedHoursService.getByEmployee(
          token: token,
          hireId: widget.employee.hireId,
          pageNumber: 1,
          pageSize: totalRecords,
        );

        if (fullResponse != null && mounted) {
          setState(() {
            _totalRegular = fullResponse.totalWeeklyRegular;
            _totalOvertime = fullResponse.totalWeeklyOvertime;
            _totalDriving = fullResponse.totalWeeklyDriving;
            _workedHours = fullResponse.workedHours.data;
            _isLoading = false;
          });
          return;
        }
      } else {
        if (mounted) {
          setState(() {
            _totalRegular = initialResponse.totalWeeklyRegular;
            _totalOvertime = initialResponse.totalWeeklyOvertime;
            _totalDriving = initialResponse.totalWeeklyDriving;
            _workedHours = [];
            _isLoading = false;
          });
          return;
        }
      }
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _navigateToAddHours() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SupervisorRegisterWorkedHoursScreen(
        hiresId: [widget.employee.hireId],
      ),
    ).then((result) {
      if (result == true) {
        _fetchAllWorkedHours();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: CustomTopButton(
                text: 'Worked Hours',
                onTap: () => Navigator.pop(context),
                icon: Icons.arrow_back,
              ),
            ),
            const SizedBox(height: 16),

            // Header Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.employee.workerName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Summary Badges
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _buildSummaryBadge(
                        'Regular',
                        _totalRegular,
                        const Color(0xFFFFA726),
                      ), // Orange
                      _buildSummaryBadge(
                        'Overtime',
                        _totalOvertime,
                        const Color(0xFF1E88E5),
                      ), // Blue
                      _buildSummaryBadge(
                        'Driving',
                        _totalDriving,
                        const Color(0xFF43A047),
                      ), // Green
                    ],
                  ),

                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _navigateToAddHours,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF47721),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Add Hours',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Warning Banner
            if (_showWarning)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFACC78), // Light Orange/Yellow
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Only worked hours from the last 5 days can be edited or deleted to ensure data accuracy.',
                        style: TextStyle(
                          color: Color(0xFF8B5E00),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.black),
                      onPressed: () {
                        setState(() {
                          _showWarning = false;
                        });
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
            if (_showWarning) const SizedBox(height: 16),

            // List Header? (Optional, skipping as per previous screen style, just listing)

            // List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.orange),
                    )
                  : _workedHours.isEmpty
                  ? const Center(
                      child: Text(
                        'No worked hours found',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _workedHours.length,
                      itemBuilder: (context, index) {
                        return _WorkedHourItemTile(
                          item: _workedHours[index],
                          onRefresh: _fetchAllWorkedHours,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryBadge(String label, double val, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '${val % 1 == 0 ? val.toInt() : val} $label hours',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _WorkedHourItemTile extends StatefulWidget {
  final WorkedHourItem item;
  final VoidCallback onRefresh;

  const _WorkedHourItemTile({required this.item, required this.onRefresh});

  @override
  State<_WorkedHourItemTile> createState() => _WorkedHourItemTileState();
}

class _WorkedHourItemTileState extends State<_WorkedHourItemTile> {
  bool _isExpanded = false;

  void _handleUpdate() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          SupervisorUpdateWorkedHoursScreen(item: widget.item),
    ).then((result) {
      if (result == true) {
        widget.onRefresh();
      }
    });
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Confirm deletion',
        message: 'Are you sure you want to delete this worked hour record?',
        icon: Icons.warning_amber_rounded,
        iconColor: Colors.red,
        cancelText: 'Cancel',
        okText: 'Delete',
        showCancel: true,
        buttonColor: Colors.red,
        onOk: () async {
          Navigator.pop(dialogContext); // Close alert

          final userProvider = Provider.of<UsuarioProvider>(
            context,
            listen: false,
          );
          final token = userProvider.usuario?.token;
          if (token == null) return;

          final error = await SupervisorWorkedHoursService.deleteHours(
            token: token,
            hoursIds: [widget.item.hourId],
          );

          if (mounted) {
            if (error == null) {
              // Success
              widget.onRefresh();
            } else {
              // Error
              showDialog(
                context: context,
                builder: (ctx) => CustomAlertDialog(
                  title: 'Error',
                  message: error,
                  icon: Icons.error_outline,
                  iconColor: Colors.red,
                  onOk: () => Navigator.pop(ctx),
                ),
              );
            }
          }
        },
      ),
    );
  }

  Color _getTypeColor(int type) {
    switch (type) {
      case 1:
        return const Color(0xFFFFA726); // Regular - Orange
      case 2:
        return const Color(0xFF1E88E5); // Overtime - Blue
      case 3:
        return const Color(0xFF43A047); // Driving - Green
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Format Date
    final dateStr = DateFormat('MM/dd/yyyy').format(widget.item.workingDate);

    // Check if editable (within last 5 days)
    final now = DateTime.now();
    final difference = now.difference(widget.item.workingDate).inDays;
    final isEditable = difference <= 5;

    return Column(
      children: [
        // Header (Orange)
        InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF47721), // Orange Header
              borderRadius: _isExpanded
                  ? const BorderRadius.vertical(top: Radius.circular(12))
                  : BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Date',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      Text(
                        dateStr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ),

        // Expanded Details (Dark Body)
        if (_isExpanded)
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 8), // Gap after card
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E), // Dark background
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(12),
              ),
              border: Border.all(color: const Color(0xFF333333)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildFieldBox('Date', text: dateStr), // Shows Date again
                // Type Field with color badge logic in text? Or custom?
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Type',
                        style: TextStyle(
                          color: Color(0xFFDA6C21),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _getTypeColor(widget.item.type),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          widget.item.typeName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                _buildFieldBox('Start Time', text: widget.item.startTime),
                _buildFieldBox('End Time', text: widget.item.endTime),
                _buildFieldBox(
                  'Lunch Time',
                  text: '${widget.item.lunchTime ?? 0} mins',
                ),
                _buildFieldBox(
                  'Total Hours',
                  text: widget.item.totalHours % 1 == 0
                      ? widget.item.totalHours.toInt().toString()
                      : widget.item.totalHours.toString(),
                ),

                const SizedBox(height: 16),

                // Actions
                Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isEditable ? _handleUpdate : null,
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Update'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          disabledBackgroundColor: Colors.grey.shade800,
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isEditable ? _handleDelete : null,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF47721),
                          disabledBackgroundColor: Colors.grey.shade800,
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildFieldBox(String label, {String? text}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFFDA6C21),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            text ?? '',
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
