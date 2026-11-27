import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/supervisor_worked_hours_service.dart';
import '../../../../models/supervisor_worked_hours_model.dart';

class SupervisorUpdateWorkedHoursScreen extends StatefulWidget {
  final WorkedHourItem item;

  const SupervisorUpdateWorkedHoursScreen({super.key, required this.item});

  @override
  State<SupervisorUpdateWorkedHoursScreen> createState() =>
      _SupervisorUpdateWorkedHoursScreenState();
}

class _SupervisorUpdateWorkedHoursScreenState
    extends State<SupervisorUpdateWorkedHoursScreen> {
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  bool _isDriving = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill data
    _startTimeController.text = _formatTime(widget.item.startTime);
    _endTimeController.text = _formatTime(widget.item.endTime);
    _isDriving = widget.item.type == 3;
  }

  String _formatTime(String time) {
    // Try to parse typical "HH:mm:ss" api format to "HH:mm"
    try {
      final parts = time.split(':');
      if (parts.length >= 2) {
        return '${parts[0]}:${parts[1]}';
      }
      return time;
    } catch (_) {
      return time;
    }
  }

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  Future<void> _selectTime(TextEditingController controller) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF47721),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF1E1E1E),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final now = DateTime.now();
      final dt = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
      final formatted = DateFormat('HH:mm').format(dt);
      setState(() {
        controller.text = formatted;
      });
    }
  }

  Future<void> _handleSave() async {
    if (_startTimeController.text.isEmpty || _endTimeController.text.isEmpty) {
      _showError('Please select both Start Time and End Time.');
      return;
    }

    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Format for API "HH:mm:ss" or "HH:mm" depends on API.
    // Usually API accepts "HH:mm". Let's send what we have.
    // Ensure we send seconds if API is strict? Controller has HH:mm.
    // Let's assume HH:mm is fine or append :00.

    final startTimeToSend =
        _startTimeController.text.contains(':') &&
            _startTimeController.text.split(':').length == 2
        ? '${_startTimeController.text}:00'
        : _startTimeController.text;

    final endTimeToSend =
        _endTimeController.text.contains(':') &&
            _endTimeController.text.split(':').length == 2
        ? '${_endTimeController.text}:00'
        : _endTimeController.text;

    final error = await SupervisorWorkedHoursService.updateIndividual(
      token: token,
      hourId: widget.item.hourId,
      startTime: startTimeToSend,
      endTime: endTimeToSend,
      isDriving: _isDriving,
    );

    setState(() => _isLoading = false);

    if (error == null) {
      // Success
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => CustomAlertDialog(
            title: 'Success',
            message: 'Hour record updated successfully.',
            icon: Icons.check_circle_outline,
            iconColor: Colors.green,
            onOk: () {
              Navigator.pop(dialogContext); // Close alert
              Navigator.pop(context, true); // Close modal and refresh
            },
          ),
        );
      }
    } else {
      _showError(error);
    }
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: 'Error',
        message: message,
        icon: Icons.error_outline,
        iconColor: Colors.red,
        onOk: () => Navigator.pop(context),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Worked Hour',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.grey),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Working Date (Read Only)
          const Text(
            'Working Date',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade700),
              borderRadius: BorderRadius.circular(12),
              color: Colors.white10, // Disabled look
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, color: Colors.grey, size: 20),
                const SizedBox(width: 12),
                Text(
                  DateFormat('MM/dd/yyyy').format(widget.item.workingDate),
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Time Inputs Row
          Row(
            children: [
              Expanded(
                child: _buildTimeInput('Start time', _startTimeController),
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildTimeInput('End time', _endTimeController)),
            ],
          ),

          const SizedBox(height: 16),

          // Is Driving Checkbox
          Row(
            children: [
              SizedBox(
                height: 24,
                width: 24,
                child: Checkbox(
                  value: _isDriving,
                  activeColor: const Color(0xFFF47721),
                  checkColor: Colors.white,
                  side: const BorderSide(color: Colors.grey),
                  onChanged: (val) => setState(() => _isDriving = val ?? false),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Is Driving',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),

          const SizedBox(height: 32),

          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF47721),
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
                      'Save',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeInput(String label, TextEditingController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () => _selectTime(controller),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade600),
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF2C252F), // Dark input bg using in app
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    controller.text.isEmpty ? 'HH:mm' : controller.text,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
