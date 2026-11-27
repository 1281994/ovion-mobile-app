import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../../widgets/modals/modal_desplegable.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/supervisor_hours_service.dart';

class SupervisorRegisterWorkedHoursScreen extends StatefulWidget {
  final List<String> hiresId;
  final DateTime? minDate;
  final DateTime? maxDate;

  const SupervisorRegisterWorkedHoursScreen({
    super.key,
    required this.hiresId,
    this.minDate,
    this.maxDate,
  });

  @override
  State<SupervisorRegisterWorkedHoursScreen> createState() =>
      _SupervisorRegisterWorkedHoursScreenState();
}

class _SupervisorRegisterWorkedHoursScreenState
    extends State<SupervisorRegisterWorkedHoursScreen> {
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  @override
  void dispose() {
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  List<_WorkedHourRow> _workedHoursList = [];

  void _handleLoadDates() {
    if (_startDate == null || _endDate == null) {
      _showError('Please select both Start Date and End Date.');
      return;
    }

    if (_startDate!.isAfter(_endDate!)) {
      _showError('Start date cannot be after End date.');
      return;
    }

    List<_WorkedHourRow> newRows = [];
    DateTime currentDate = _startDate!;
    while (!currentDate.isAfter(_endDate!)) {
      newRows.add(_WorkedHourRow(date: currentDate));
      currentDate = currentDate.add(const Duration(days: 1));
    }

    setState(() {
      _workedHoursList = newRows;
    });
  }

  void _removeRow(int index) {
    setState(() {
      _workedHoursList.removeAt(index);
    });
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

  void _showSuccess() {
    // Capture screen context to ensure we can pop the screen later
    final screenContext = context;
    showDialog(
      context: screenContext,
      barrierDismissible: false,
      builder: (dialogContext) => CustomAlertDialog(
        title: 'Success',
        message: 'Worked hours registered successfully.',
        icon: Icons.check_circle_outline,
        iconColor: Colors.green,
        onOk: () {
          Navigator.pop(dialogContext); // Close dialog
          Navigator.pop(screenContext, true); // Close screen
        },
      ),
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    _WorkedHourRow row,
    bool isStart,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFF47721),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF47721),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          row.startTime = picked;
        } else {
          row.endTime = picked;
        }
      });
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return '--:-- ----';
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  String _formatTimeForApi(TimeOfDay time) {
    // Return HH:mm:ss for System.TimeOnly
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('HH:mm:ss').format(dt);
  }

  Future<void> _saveHours() async {
    if (_workedHoursList.isEmpty) return;

    // Validation
    for (var row in _workedHoursList) {
      if (row.startTime == null || row.endTime == null) {
        _showError(
          'Please select Start Time and End Time for all dates: ${_formatDate(row.date)}',
        );
        return;
      }

      // Check if End Time is after Start Time
      final startMinutes = row.startTime!.hour * 60 + row.startTime!.minute;
      final endMinutes = row.endTime!.hour * 60 + row.endTime!.minute;
      if (endMinutes <= startMinutes) {
        _showError(
          'End time must be later than Start time for date: ${_formatDate(row.date)}',
        );
        return;
      }
    }

    final token = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    ).usuario?.token;
    if (token == null) {
      _showError('Authentication error. Please login again.');
      return;
    }

    setState(() => _isLoading = true);

    String? errorMessage;
    bool allSuccess = true;

    // Iterate and save
    try {
      for (var row in _workedHoursList) {
        final error = await SupervisorHoursService.addGroupDay(
          token: token,
          hiresId: widget.hiresId,
          workingDate: row.date,
          startTime: _formatTimeForApi(row.startTime!),
          endTime: _formatTimeForApi(row.endTime!),
          isDriving: row.isDriving,
        );

        if (error != null) {
          allSuccess = false;
          errorMessage = error;
          break;
        }
      }
    } catch (e) {
      allSuccess = false;
      errorMessage = e.toString();
    }

    setState(() => _isLoading = false);

    if (allSuccess) {
      _showSuccess();
    } else {
      _showError(
        errorMessage ?? 'Failed to save some records. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalDesplegable(
      title: 'Register worked hours',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Start Date
            CustomDatePickerField(
              label: 'Start Date',
              controller: _startDateController,
              minDate: widget.minDate,
              maxDate: widget.maxDate,
              onDateSelected: (date) {
                setState(() {
                  _startDate = date;
                });
              },
            ),
            const SizedBox(height: 16),

            // End Date
            CustomDatePickerField(
              label: 'End Date',
              controller: _endDateController,
              minDate: widget.minDate,
              maxDate: widget.maxDate,
              onDateSelected: (date) {
                setState(() {
                  _endDate = date;
                });
              },
            ),
            const SizedBox(height: 24),

            // Load Dates Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF47721),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: _isLoading ? null : _handleLoadDates,
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : const Text(
                        'Load dates',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
            if (_workedHoursList.isNotEmpty)
              const Divider(color: Colors.white24),
            const SizedBox(height: 10),

            // Generated ExpansionTiles
            ..._workedHoursList.asMap().entries.map((entry) {
              int index = entry.key;
              _WorkedHourRow row = entry.value;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFF47721).withValues(alpha: 0.5),
                    ),
                  ),
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      key: ValueKey(row.date),
                      title: Text(
                        _formatDate(row.date),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            onPressed: () => _removeRow(index),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFFF47721),
                          ),
                        ],
                      ),
                      childrenPadding: const EdgeInsets.all(16),
                      children: [
                        // Working Date Field
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Working Date',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              height: 48,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C252F),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFF47721),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDate(row.date),
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  const Icon(
                                    Icons.calendar_today,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Times Row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Start time',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  GestureDetector(
                                    onTap: () =>
                                        _selectTime(context, row, true),
                                    child: Container(
                                      height: 48,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2C252F),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFF47721),
                                        ),
                                      ),
                                      child: Text(
                                        _formatTime(row.startTime),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'End time',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  GestureDetector(
                                    onTap: () =>
                                        _selectTime(context, row, false),
                                    child: Container(
                                      height: 48,
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF2C252F),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: const Color(0xFFF47721),
                                        ),
                                      ),
                                      child: Text(
                                        _formatTime(row.endTime),
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Checkbox
                        Row(
                          children: [
                            SizedBox(
                              height: 24,
                              width: 24,
                              child: Checkbox(
                                value: row.isDriving,
                                onChanged: (val) {
                                  setState(() {
                                    row.isDriving = val ?? false;
                                  });
                                },
                                activeColor: const Color(0xFFF47721),
                                side: const BorderSide(color: Colors.white),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Is Driving',
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 20),

            if (_workedHoursList.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF47721),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isLoading ? null : _saveHours,
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WorkedHourRow {
  final DateTime date;
  TimeOfDay? startTime;
  TimeOfDay? endTime;
  bool isDriving = false;

  _WorkedHourRow({required this.date});
}
