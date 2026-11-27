import 'package:flutter/material.dart';
import '../../../../services/job_alert_service.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/location_service.dart' as location_service;
import '../../../../services/work_availability_service.dart' as wa_service;
import '../../../../services/job_category_service.dart' as jc_service;
import '../../../../services/work_availability_service.dart'
    show WorkAvailability;
import '../../../../services/job_category_service.dart' show JobCategory;
import '../../../../widgets/custom_alert_dialog.dart';

class JobAlertsHome extends StatefulWidget {
  const JobAlertsHome({super.key});

  @override
  State<JobAlertsHome> createState() => _JobAlertsHomeState();
}

class _JobAlertsHomeState extends State<JobAlertsHome> {
  // Datos de los dropdowns
  final List<String> _frequencies = ['Monthly', 'Weekly', 'Daily'];
  final List<String> _statuses = ['Active', 'Inactive'];
  List<location_service.StateModel> _states = [];
  List<WorkAvailability> _workAvailabilities = [];
  List<JobCategory> _jobCategories = [];

  // Selecciones
  String _selectedFrequency = 'Monthly';
  String _selectedStatus = 'Active';
  String _selectedStateName = 'All';
  int? _selectedWorkAvailabilityId; // null = All
  int? _selectedCategoryId; // null = All

  final TextEditingController _keywordCtrl = TextEditingController();
  String? _waError;
  String? _jcError;
  String? _notificationId;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await _fetchStates(); // wait for states
    await Future.wait([_fetchJobCategories(), _fetchWorkAvailabilities()]);
    if (mounted) {
      // populate form
      _loadCurrentSettings();
    }
  }

  @override
  void dispose() {
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchStates() async {
    try {
      final data = await location_service
          .LocationService.fetchStates(); // devuelve List<String>
      if (!mounted) return;
      setState(() {
        _states = data;
        if (!_states.any((s) => s.name == _selectedStateName)) {
          _selectedStateName = 'All';
        }
      });
    } catch (_) {
      // Silencioso: solo cargamos states
    }
  }

  Future<void> _fetchJobCategories() async {
    try {
      final data = await jc_service.JobCategoryService.fetchJobCategories();
      if (!mounted) return;
      setState(() {
        _jobCategories = data;
        _jcError = data.isEmpty ? 'No job categories found.' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _jcError = 'Error loading job categories');
    }
  }

  Future<void> _fetchWorkAvailabilities() async {
    try {
      final data =
          await wa_service.WorkAvailabilityService.fetchWorkAvailabilities();
      if (!mounted) return;
      setState(() {
        _workAvailabilities = data;
        // deja seleccionado "All" (null) por defecto
        _waError = data.isEmpty ? 'No work availabilities found.' : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _waError = 'Error loading work availabilities');
    }
  }

  Future<void> _loadCurrentSettings() async {
    final usuarioProv = context.read<UsuarioProvider>();
    final userId = usuarioProv.usuario?.id;
    final token = usuarioProv.usuario?.token;

    if (userId == null || token == null) return;

    try {
      final data = await JobAlertService.getNotification(
        token: token,
        userId: userId,
      );
      if (data != null && mounted) {
        setState(() {
          _notificationId = data['id'];
          _keywordCtrl.text = data['keyWord'] ?? '';

          // Map frequency int to String
          final freqCode = data['frequency'];
          if (freqCode == 1) {
            _selectedFrequency = 'Monthly';
          } else if (freqCode == 2) {
            _selectedFrequency = 'Weekly';
          } else if (freqCode == 3) {
            _selectedFrequency = 'Daily';
          }

          // Map status int to String
          final statusCode = data['status'];
          if (statusCode == 1) {
            _selectedStatus = 'Active';
          } else if (statusCode == 2) {
            _selectedStatus = 'Inactive';
          }

          // IDs directly
          // Assuming 0 or null means 'All' (null in our dropdown logic)
          final waId = data['workAvailability'];
          _selectedWorkAvailabilityId = (waId != null && waId != 0)
              ? waId
              : null;

          final jcId = data['jobCategory'];
          _selectedCategoryId = (jcId != null && jcId != 0) ? jcId : null;

          // Only map state code if we loaded states?
          // Ideally we match code to name. But here we store Name in dropdown.
          // We need to find the name from the code.
          final stCode = data['state'];
          if (stCode != null && stCode.isNotEmpty) {
            final match = _states.firstWhere(
              (s) => s.code == stCode,
              orElse: () => location_service.StateModel(code: '', name: ''),
            );
            if (match.name.isNotEmpty) _selectedStateName = match.name;
          }
        });
      }
    } catch (e) {
      // print('Error loading settings: $e');
    }
  }

  // Mapea Frequency a código (Monthly=1, Weekly=2, Daily=3)
  int _frequencyCode(String freq) {
    switch (freq) {
      case 'Monthly':
        return 1;
      case 'Weekly':
        return 2;
      case 'Daily':
        return 3;
      default:
        return 1;
    }
  }

  // Mapea Status a código (Active=1, Inactive=2)
  int _statusCode(String status) {
    switch (status) {
      case 'Active':
        return 1;
      case 'Inactive':
        return 2;
      default:
        return 1;
    }
  }

  Future<void> _saveNotification() async {
    final usuarioProv = context.read<UsuarioProvider>();
    final userId = usuarioProv.usuario?.id ?? '';
    final token = usuarioProv.usuario?.token ?? '';

    // code de State (o "" si All)
    final stateCode = (() {
      if (_selectedStateName == 'All') return '';
      final match = _states.firstWhere(
        (s) => s.name == _selectedStateName,
        orElse: () => location_service.StateModel(code: '', name: ''),
      );
      return match.code;
    })();

    try {
      if (_notificationId == null) {
        // Create new notification
        await JobAlertService.createNotification(
          token: token,
          applicantId: userId,
          keyWord: _keywordCtrl.text.trim(),
          location: '',
          workAvailability: _selectedWorkAvailabilityId ?? 0,
          jobCategory: _selectedCategoryId ?? 0,
          state: stateCode,
          frequency: _frequencyCode(_selectedFrequency),
          status: _statusCode(_selectedStatus),
        );

        if (!mounted) return;

        // Reload to get the new ID
        await _loadCurrentSettings();

        if (!mounted) return;

        await showDialog<bool>(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: 'Success',
            message: 'Job alert created successfully',
            iconColor: Colors.green,
            icon: Icons.check,
            buttonColor: const Color(0xFFDA6C21),
            onOk: () => Navigator.of(ctx).pop(true),
          ),
        );
      } else {
        // Update existing
        await JobAlertService.updateNotification(
          token: token,
          id: _notificationId!,
          keyWord: _keywordCtrl.text.trim(),
          location: '',
          workAvailability: _selectedWorkAvailabilityId ?? 0,
          jobCategory: _selectedCategoryId ?? 0,
          state: stateCode,
          frequency: _frequencyCode(_selectedFrequency),
          status: _statusCode(_selectedStatus),
        );

        if (!mounted) return;

        await showDialog<bool>(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: 'Success',
            message: 'Job alert updated successfully',
            iconColor: Colors.green,
            icon: Icons.check,
            buttonColor: const Color(0xFFDA6C21),
            onOk: () => Navigator.of(ctx).pop(true),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Show detailed error in a dialog
      showDialog(
        context: context,
        builder: (ctx) => CustomAlertDialog(
          title: 'Error',
          message: e.toString().replaceAll('Exception: ', ''),
          iconColor: Colors.red,
          icon: Icons.error_outline,
          buttonColor: const Color(0xFFDA6C21),
          onOk: () => Navigator.of(ctx).pop(),
        ),
      );
    }
  }

  // Misma decoración de campo que "State/City" pero sin label interno
  InputDecoration _dropdownDecoration() {
    const borderColor = Color(0xFFDA6C21);
    return InputDecoration(
      filled: true,
      fillColor: const Color(0xFF2C252F),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: borderColor, width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: borderColor, width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: borderColor, width: 2.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Fila 1: Frequency, Status (label arriba + drop abajo)
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Frequency',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: ValueKey(_selectedFrequency),
                          initialValue: _selectedFrequency,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF2C252F),
                          icon: const Icon(
                            Icons.expand_more,
                            color: Colors.white,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: _dropdownDecoration(),
                          items: _frequencies
                              .map(
                                (s) => DropdownMenuItem<String>(
                                  value: s,
                                  child: Text(
                                    s,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(
                            () => _selectedFrequency = v ?? _selectedFrequency,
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
                          'Status',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          key: ValueKey(_selectedStatus),
                          initialValue: _selectedStatus,
                          isExpanded: true,
                          dropdownColor: const Color(0xFF2C252F),
                          icon: const Icon(
                            Icons.expand_more,
                            color: Colors.white,
                          ),
                          style: const TextStyle(color: Colors.white),
                          decoration: _dropdownDecoration(),
                          items: _statuses
                              .map(
                                (s) => DropdownMenuItem<String>(
                                  value: s,
                                  child: Text(
                                    s,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) => setState(
                            () => _selectedStatus = v ?? _selectedStatus,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Keyword (título arriba + input abajo)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Keyword',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _keywordCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: _dropdownDecoration(),
                    textInputAction: TextInputAction.search,
                    onFieldSubmitted: (_) {},
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // State (label arriba + drop abajo) — cargado desde API
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('State', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    key: ValueKey(_selectedStateName),
                    initialValue: _selectedStateName,
                    isExpanded: true,
                    dropdownColor: const Color(0xFF2C252F),
                    icon: const Icon(Icons.expand_more, color: Colors.white),
                    style: const TextStyle(color: Colors.white),
                    decoration: _dropdownDecoration(),
                    items: (['All', ..._states.map((s) => s.name)]).map((name) {
                      return DropdownMenuItem<String>(
                        value: name,
                        child: Text(
                          name,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => setState(
                      () => _selectedStateName = v ?? _selectedStateName,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Work Availability (label arriba + drop abajo) — desde API
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Work Availability',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    key: ValueKey(_selectedWorkAvailabilityId),
                    initialValue: _selectedWorkAvailabilityId, // null = All
                    isExpanded: true,
                    dropdownColor: const Color(0xFF2C252F),
                    icon: const Icon(Icons.expand_more, color: Colors.white),
                    style: const TextStyle(color: Colors.white),
                    decoration: _dropdownDecoration(),
                    items: <DropdownMenuItem<int?>>[
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          'All',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ..._workAvailabilities.map(
                        (wa) => DropdownMenuItem<int?>(
                          value: wa.id,
                          child: Text(
                            wa.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) =>
                        setState(() => _selectedWorkAvailabilityId = v),
                  ),
                  if (_waError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                      child: Text(
                        _waError!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Job Category (label arriba + drop abajo) — desde API
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Job Category',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int?>(
                    key: ValueKey(_selectedCategoryId),
                    initialValue: _selectedCategoryId, // null = All
                    isExpanded: true,
                    dropdownColor: const Color(0xFF2C252F),
                    icon: const Icon(Icons.expand_more, color: Colors.white),
                    style: const TextStyle(color: Colors.white),
                    decoration: _dropdownDecoration(),
                    items: <DropdownMenuItem<int?>>[
                      const DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          'All',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                      ..._jobCategories.map(
                        (c) => DropdownMenuItem<int?>(
                          value: c.id,
                          child: Text(
                            c.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() => _selectedCategoryId = v),
                  ),
                  if (_jcError != null)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                      child: Text(
                        _jcError!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 20),

              // Botón Save (llama API con parámetros)
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saveNotification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDA6C21),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
