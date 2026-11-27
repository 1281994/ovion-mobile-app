import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_main_button.dart';
import '../../../../widgets/custom_number_stepper.dart';
import '../../../../widgets/custom_alert_dialog.dart'; // Import CustomAlertDialog
import '../../../../models/enterprise_settings_model.dart';
import '../../../../services/client_settings_service.dart';
import '../../../../providers/usuario_provider.dart';

class ClientSettingsScreen extends StatefulWidget {
  const ClientSettingsScreen({super.key});

  @override
  State<ClientSettingsScreen> createState() => _ClientSettingsScreenState();
}

class _ClientSettingsScreenState extends State<ClientSettingsScreen> {
  // State for the fields
  String? _workweekStart = 'Monday';
  String? _workweekEnd = 'Saturday';

  // Numeric values
  double _restDayPay = 80;
  double _overtimePay = 40;
  double _lunchDeduction = 0;

  bool _isLoading = false;

  // Dropdown options
  final List<String> _daysOfWeek = [
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSettings();
    });
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    if (token.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    final settings = await ClientSettingsService.getSettings(token);
    if (settings != null) {
      setState(() {
        _workweekStart = _intToDay(settings.startOfWeek);
        _workweekEnd = _intToDay(settings.endOfWeek);
        _restDayPay = settings.restDayPayPercentage;
        _overtimePay = settings.overtimePayPercentage;
        _lunchDeduction = settings.lunchTime;
      });
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveSettings() async {
    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';

    if (token.isEmpty) {
      _showAlertDialog(
        title: 'Error',
        message: 'No authentication token found.',
        isSuccess: false,
      );
      setState(() => _isLoading = false);
      return;
    }

    final settings = EnterpriseSettings(
      startOfWeek: _dayToInt(_workweekStart),
      endOfWeek: _dayToInt(_workweekEnd),
      restDayPayPercentage: _restDayPay,
      overtimePayPercentage: _overtimePay,
      lunchTime: _lunchDeduction,
    );

    // Try Update first
    bool success = await ClientSettingsService.updateSettings(token, settings);

    if (success) {
      if (mounted) {
        _showAlertDialog(
          title: 'Success',
          message: 'Settings saved successfully!',
          isSuccess: true,
        );
      }
    } else {
      // Fallback: Try Create if Update failed
      // print('Update failed, trying Create...');
      success = await ClientSettingsService.createSettings(token, settings);
      if (success) {
        if (mounted) {
          _showAlertDialog(
            title: 'Success',
            message: 'Settings created successfully!',
            isSuccess: true,
          );
        }
      } else {
        if (mounted) {
          _showAlertDialog(
            title: 'Error',
            message: 'Failed to save settings.',
            isSuccess: false,
          );
        }
      }
    }
    setState(() => _isLoading = false);
  }

  void _showAlertDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: title,
        message: message,
        icon: isSuccess ? Icons.check : Icons.close,
        iconColor: isSuccess ? Colors.green : Colors.red,
        buttonColor: const Color(0xFFDA6C21),
        okText: 'OK',
        onOk: () => Navigator.pop(context),
      ),
    );
  }

  // Helpers for mapping
  // 0=Sunday, 1=Monday ... 6=Saturday
  int _dayToInt(String? day) {
    if (day == null) return 1;
    return _daysOfWeek.indexOf(day);
  }

  String _intToDay(int index) {
    if (index < 0 || index >= _daysOfWeek.length) return 'Monday';
    return _daysOfWeek[index];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Enterprise Settings',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Manage your company work schedule and payroll settings.',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 32),

          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Color(0xFFDA6C21)),
            )
          else ...[
            // Workweek Start
            CustomDropdownField(
              label: 'Workweek Start',
              value: _workweekStart,
              items: _daysOfWeek,
              showError: false,
              onChanged: (newValue) {
                setState(() {
                  _workweekStart = newValue;
                });
              },
            ),
            const SizedBox(height: 20),

            // Workweek End
            CustomDropdownField(
              label: 'Workweek End',
              value: _workweekEnd,
              items: _daysOfWeek,
              showError: false,
              onChanged: (newValue) {
                setState(() {
                  _workweekEnd = newValue;
                });
              },
            ),
            const SizedBox(height: 20),

            // Rest Day Pay Percentage
            CustomNumberStepper(
              label: 'Rest Day Pay Percentage',
              value: _restDayPay,
              min: 0,
              max: 100,
              suffix: '%',
              onChanged: (val) {
                setState(() => _restDayPay = val);
              },
            ),
            const SizedBox(height: 20),

            // Overtime Pay Percentage
            CustomNumberStepper(
              label: 'Overtime Pay Percentage',
              value: _overtimePay,
              min: 0,
              max: 100,
              suffix: '%',
              onChanged: (val) {
                setState(() => _overtimePay = val);
              },
            ),
            const SizedBox(height: 20),

            // Minutes deducted for lunch break
            CustomNumberStepper(
              label: 'Minutes deducted for lunch break',
              value: _lunchDeduction,
              min: 0,
              max: 240,
              step: 1,
              suffix: ' min',
              onChanged: (val) {
                setState(() => _lunchDeduction = val);
              },
            ),
            const SizedBox(height: 40),

            // Save Button
            CustomMainButton(text: 'Save Changes', onPressed: _saveSettings),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
