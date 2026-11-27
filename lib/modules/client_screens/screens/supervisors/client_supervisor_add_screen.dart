import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../services/client_team_service.dart';
import '../../../../services/location_service.dart';
import '../../../../models/client_project_model.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_text_field_phone_number.dart';
import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';

import '../../../../widgets/modals/modal_desplegable.dart';

class ClientSupervisorAddScreen extends StatefulWidget {
  final ClientSupervisor?
  supervisor; // If null, it's Add Mode. If not null, Edit Mode.

  const ClientSupervisorAddScreen({super.key, this.supervisor});

  @override
  State<ClientSupervisorAddScreen> createState() =>
      _ClientSupervisorAddScreenState();
}

class _ClientSupervisorAddScreenState extends State<ClientSupervisorAddScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _zipCodeController = TextEditingController();

  // Location Data
  List<StateModel> _statesList = [];
  List<Map<String, dynamic>> _citiesList = [];
  String? _selectedStateName;
  String? _selectedCityName;

  List<String> _selectedProjectIds = []; // IDs of selected projects
  String? _selectedIsCitizen; // 'Yes', 'No'
  String? _selectedStatus; // 'Active', 'Inactive', etc.

  bool _isOver18 = false;
  bool _isLoading = false;

  // Validation Flags
  bool _showErrorUsername = false;
  bool _showErrorEmail = false;
  bool _showErrorPassword = false;
  bool _showErrorPhone = false;
  bool _showErrorAddress1 = false;
  bool _showErrorZip = false;
  bool _showErrorState = false;
  bool _showErrorCity = false;
  bool _showErrorProject = false;
  bool _showErrorOver18 = false;

  // Data
  List<ClientProject> _projectsList = [];
  // Status/Citizen variables removed as they are no longer in UI

  @override
  void initState() {
    super.initState();
    _fetchProjects();
    _fetchStates();

    if (widget.supervisor != null) {
      final s = widget.supervisor!;
      _usernameController.text = s.userName;
      _emailController.text = s.email;
      _phoneController.text = s.phoneNumber;
      _address1Controller.text = s.addressOne;
      _address2Controller.text = s.addressTwo;
      _zipCodeController.text = s.zipCode;

      // Initial State/City set (will be validated against fetched lists on user interaction or save, but displayed as is)
      _selectedStateName = s.state;
      _selectedCityName = s.city;

      _selectedIsCitizen = s.isCitizen ? 'Yes' : 'No';
      _isOver18 = s.isOver18;

      if (s.assignedProjects.isNotEmpty) {
        _selectedProjectIds = s.assignedProjects
            .map((p) => p.projectId)
            .toList();
      }

      switch (s.status) {
        case 1:
          _selectedStatus = 'Active';
          break;
        case 2:
          _selectedStatus = 'Inactive';
          break;
        case 3:
          _selectedStatus = 'Deleted';
          break;
        case 4:
          _selectedStatus = 'Archived';
          break;
        default:
          _selectedStatus = 'Active';
      }
      // If editing, trigger city fetch for the existing state so dropdown works
      if (_selectedStateName != null && _selectedStateName!.isNotEmpty) {
        // We need to wait for states to load to get the code, but we can't await in initState easily.
        // _fetchCities will be handled when state is re-selected or we can try to find code after fetchStates.
      }
    } else {
      // Defaults for Add Mode
      _selectedStatus = 'Active';
      _selectedIsCitizen = 'No';
    }
  }

  Future<void> _fetchProjects() async {
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';
    if (token.isNotEmpty) {
      // Use getProjectsArray as requested
      final projects = await ClientTeamService.getProjectsArray(token);
      if (mounted) {
        setState(() {
          _projectsList = projects.where((p) => p.status == 1).toList();
        });
      }
    }
  }

  Future<void> _fetchStates() async {
    try {
      final states = await LocationService.fetchStates();
      if (mounted) {
        setState(() {
          _statesList = states;
        });
        // If editing and has state, try to fetch cities
        if (widget.supervisor != null && _selectedStateName != null) {
          final stateObj = states.firstWhere(
            (s) => s.name == _selectedStateName,
            orElse: () => StateModel(code: '', name: ''),
          );
          if (stateObj.code.isNotEmpty) {
            _fetchCities(stateObj.code);
          }
        }
      }
    } catch (_) {
      // Handle error cleanly or retry
    }
  }

  Future<void> _fetchCities(String stateCode) async {
    try {
      final cities = await LocationService.fetchCitiesByState(stateCode);
      if (mounted) {
        setState(() {
          _citiesList = cities;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _citiesList = []);
    }
  }

  bool _validateFields() {
    final username = _usernameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final phone = _phoneController.text.trim();
    final address1 = _address1Controller.text.trim();
    final zip = _zipCodeController.text.trim();
    final state = _selectedStateName;
    final city = _selectedCityName;

    final isEdit = widget.supervisor != null;

    bool isValidEmail(String ignored) {
      return RegExp(
        r"^[a-zA-Z0-9.!#\$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*",
      ).hasMatch(email);
    }

    setState(() {
      // Username: min 7 chars, no digits (spaces allowed)
      _showErrorUsername =
          username.isEmpty ||
          username.length < 7 ||
          RegExp(r'[0-9]').hasMatch(username);
      _showErrorEmail = email.isEmpty || !isValidEmail(email);
      // Password required only on create, or if user wants to change (but logic here assumes required if field present)
      _showErrorPassword = !isEdit && (password.isEmpty || password.length < 6);
      _showErrorPhone = !isValidUSPhone(phone);
      _showErrorAddress1 = address1.isEmpty;
      _showErrorZip = zip.isEmpty || !RegExp(r'^\d{5}$').hasMatch(zip);
      _showErrorState = state == null || state.isEmpty;
      _showErrorCity = city == null || city.isEmpty;
      // Projects NOT required
      _showErrorProject = false;
      _showErrorOver18 = !_isOver18;
    });

    final hasError =
        _showErrorUsername ||
        _showErrorEmail ||
        _showErrorPassword ||
        _showErrorPhone ||
        _showErrorAddress1 ||
        _showErrorZip ||
        _showErrorState ||
        _showErrorCity ||
        _showErrorOver18;

    if (hasError) {
      String msg = 'Please fill in all required fields correctly.';
      if (_showErrorOver18) msg = 'You must be over 18.';
      if (_showErrorPhone) {
        msg = 'Invalid phone number. Format: +1 (2-9xx) 2-9xx-xxxx';
      }
      if (_showErrorEmail) msg = 'Invalid email format.';
      if (_showErrorUsername) {
        msg = 'Username must be at least 7 characters and contain no digits.';
      }

      showDialog(
        context: context,
        builder: (ctx) => CustomAlertDialog(
          title: 'Form Error',
          message: msg,
          iconColor: Colors.red,
          onOk: () => Navigator.pop(ctx),
        ),
      );
      return false;
    }
    return true;
  }

  void _openProjectSelection() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1E1E1E),
              title: const Text(
                'Select Projects',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: _projectsList.isEmpty
                    ? const Text(
                        'No projects available',
                        style: TextStyle(color: Colors.white70),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _projectsList.length,
                        itemBuilder: (ctx, index) {
                          final p = _projectsList[index];
                          final isSelected = _selectedProjectIds.contains(
                            p.projectId,
                          );
                          return CheckboxListTile(
                            title: Text(
                              p.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            value: isSelected,
                            activeColor: const Color(0xFFDA6C21),
                            checkColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            onChanged: (val) {
                              setStateModal(() {
                                if (val == true) {
                                  _selectedProjectIds.add(p.projectId);
                                } else {
                                  _selectedProjectIds.remove(p.projectId);
                                }
                              });
                              // Update main state as well to reflect immediately if needed or waiting for 'OK'
                              // For this UX, we update local list in modal, but here we are using the main class's list reference directly.
                              // To properly trigger main UI update, we call main setState on close.
                            },
                          );
                        },
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    // Trigger main UI update
                    setState(() {
                      if (_selectedProjectIds.isNotEmpty) {
                        _showErrorProject = false;
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Done',
                    style: TextStyle(color: Color(0xFFDA6C21)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _saveData() async {
    if (!_validateFields()) return;

    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';
    final isEdit = widget.supervisor != null;

    // Resolve Status: Map string to int
    int statusInt = 1;
    switch (_selectedStatus) {
      case 'Active':
        statusInt = 1;
        break;
      case 'Inactive':
        statusInt = 2;
        break;
      case 'Deleted':
        statusInt = 3;
        break;
      default:
        statusInt = 1;
    }

    // Resolve Citizen: Send true or false as requested
    bool isCitizenPayload = (_selectedIsCitizen == 'Yes');

    // Check for Status Constraints
    // If status is NOT Active (1) and projects are selected, warn user to unassign them manually.
    if (statusInt != 1 && _selectedProjectIds.isNotEmpty) {
      setState(() => _isLoading = false);
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: 'Action Required',
            message:
                'You cannot assign projects to an Deactivated supervisor. Please uncheck all assigned projects before saving.',
            iconColor: Colors.orange,
            onOk: () => Navigator.pop(ctx),
          ),
        );
      }
      return;
    }

    // Resolve Project ID
    List<String> projectsIds = List.from(_selectedProjectIds);

    String? roleId;
    if (!isEdit) {
      roleId = await ClientSupervisorService.getSupervisorRoleId(token);
      if (roleId == null) {
        setState(() => _isLoading = false);
        if (mounted) {
          showDialog(
            context: context,
            builder: (ctx) => CustomAlertDialog(
              title: 'Configuration Error',
              message:
                  'Could not retrieve Supervisor Role ID. Please contact support.',
              iconColor: Colors.red,
              onOk: () => Navigator.pop(ctx),
            ),
          );
        }
        return;
      }
    }

    // Prepare State Code
    String finalState = _selectedStateName ?? "";
    try {
      final s = _statesList.firstWhere(
        (e) => e.name == _selectedStateName,
        orElse: () => StateModel(code: '', name: ''),
      );
      if (s.code.isNotEmpty) finalState = s.code;
    } catch (_) {}

    // Prepare City ID
    dynamic finalCity = _selectedCityName ?? "";
    try {
      final c = _citiesList.firstWhere(
        (e) => e['name'] == _selectedCityName,
        orElse: () => {},
      );
      if (c.isNotEmpty && c['id'] != null) {
        final idStr = c['id'].toString();
        final idInt = int.tryParse(idStr);
        finalCity = idInt ?? idStr;
      }
    } catch (_) {}

    Map<String, dynamic> body;

    if (isEdit) {
      body = {
        "userId": widget.supervisor!.userId,
        "userName": _usernameController.text.trim(),
        "addressOne": _address1Controller.text.trim(),
        "addressTwo": _address2Controller.text.trim(),
        "phoneNumber": _phoneController.text.trim(),
        "city": finalCity,
        "state": finalState,
        "zipCode": _zipCodeController.text.trim(),
        "isOver18": _isOver18,
        "isCitizen": isCitizenPayload,
        "projectsId": projectsIds,
        "status": statusInt,
      };
    } else {
      body = {
        "userName": _usernameController.text.trim(),
        "email": _emailController.text.trim(),
        "password": _passwordController.text.trim(),
        "addressOne": _address1Controller.text.trim(),
        "addressTwo": _address2Controller.text.trim(),
        "phoneNumber": _phoneController.text.trim(),
        "city": finalCity,
        "state": finalState,
        "zipCode": _zipCodeController.text.trim(),
        "isOver18": _isOver18,
        "role": roleId,
        "projectsId": projectsIds,
        // Assuming status and isCitizen should also be sent on creation if the fields are available
        "status": statusInt,
        "isCitizen": isCitizenPayload,
      };
    }
    // ... (rest of method remains same)

    if (kDebugMode) {
      print('Request Body from Screen: $body');
    }

    String? error;
    if (isEdit) {
      error = await ClientSupervisorService.updateSupervisor(
        token: token,
        body: body,
      );
    } else {
      error = await ClientSupervisorService.createSupervisor(
        token: token,
        body: body,
      );
    }

    setState(() => _isLoading = false);

    if (error == null) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: isEdit ? 'Update Successful' : 'Creation Successful',
            message: isEdit
                ? 'Supervisor has been updated successfully.'
                : 'Supervisor has been created successfully.',
            iconColor: Colors.green,
            icon: Icons.check,
            buttonColor: const Color(0xFFDA6C21),
            okText: 'OK',
            onOk: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
          ),
        );
      }
    } else {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: 'Error',
            message: error ?? 'An unknown error occurred.',
            iconColor: Colors.red,
            buttonColor: const Color(0xFFDA6C21),
            okText: 'OK',
            onOk: () => Navigator.pop(ctx),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.supervisor != null;

    return ModalDesplegable(
      title: isEdit ? 'Edit Supervisor' : 'Add Supervisor',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Removed CustomTopButton because ModalDesplegable has a header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Username',
                    controller: _usernameController,
                    hintText: 'Min 7 chars, no digits',
                    showErrorBorder: _showErrorUsername,
                    onChanged: (v) {
                      if (_showErrorUsername) {
                        setState(() => _showErrorUsername = false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Email',
                    controller: _emailController,
                    hintText: 'Enter email',
                    showErrorBorder: _showErrorEmail,
                    onChanged: (v) {
                      if (_showErrorEmail) {
                        setState(() => _showErrorEmail = false);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Row 2: Password & Phone Number
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isEdit) ...[
                  Expanded(
                    child: CustomTextField(
                      label: 'Password',
                      controller: _passwordController,
                      hintText: 'Enter password',
                      isPassword: true,
                      showErrorBorder: _showErrorPassword,
                      onChanged: (v) {
                        if (_showErrorPassword) {
                          setState(() => _showErrorPassword = false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: CustomPhoneTextField(
                    label: 'Phone Number',
                    controller: _phoneController,
                    hintText: 'Enter phone number',
                    showErrorBorder: _showErrorPhone,
                    onChanged: (v) {
                      if (_showErrorPhone) {
                        setState(() => _showErrorPhone = false);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Row 3: Address 1 & Address 2
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Address 1',
                    controller: _address1Controller,
                    hintText: 'Main address',
                    showErrorBorder: _showErrorAddress1,
                    onChanged: (v) {
                      if (_showErrorAddress1) {
                        setState(() => _showErrorAddress1 = false);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Address 2',
                    controller: _address2Controller,
                    hintText: 'Optional address',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Row 4: State & City
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomDropdownField(
                    label: 'State',
                    value:
                        _statesList
                            .map((e) => e.name)
                            .contains(_selectedStateName)
                        ? _selectedStateName
                        : null,
                    items: _statesList.map((e) => e.name).toList(),
                    showError: _showErrorState,
                    onChanged: (val) {
                      setState(() {
                        _selectedStateName = val;
                        _showErrorState = false;
                        _citiesList = [];
                        _selectedCityName = null; // Reset city on state change
                      });
                      if (val != null) {
                        final s = _statesList.firstWhere(
                          (e) => e.name == val,
                          orElse: () => StateModel(code: '', name: ''),
                        );
                        if (s.code.isNotEmpty) _fetchCities(s.code);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomDropdownField(
                    label: 'City',
                    value:
                        _citiesList
                            .map((c) => c['name'].toString())
                            .toSet()
                            .contains(_selectedCityName)
                        ? _selectedCityName
                        : null,
                    items: _citiesList
                        .map((c) => c['name'].toString())
                        .toSet()
                        .toList(),
                    showError: _showErrorCity,
                    onChanged: (val) => setState(() {
                      _selectedCityName = val;
                      _showErrorCity = false;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Row 5: Zip & Project
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Zip Code',
                    controller: _zipCodeController,
                    hintText: 'Zip Code',
                    showErrorBorder: _showErrorZip,
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      if (_showErrorZip) {
                        setState(() => _showErrorZip = false);
                      }
                      if (v.length > 5) {
                        _zipCodeController.text = v.substring(0, 5);
                        _zipCodeController.selection =
                            const TextSelection.collapsed(offset: 5);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Projects',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      InkWell(
                        onTap: _openProjectSelection,
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2C252F),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _showErrorProject
                                  ? Colors.red
                                  : Colors.orange,
                              width: _showErrorProject ? 2 : 1,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.centerLeft,
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedProjectIds.isEmpty
                                      ? 'Select Projects'
                                      : '${_selectedProjectIds.length} Project(s) Selected',
                                  style: TextStyle(
                                    color: _selectedProjectIds.isEmpty
                                        ? Colors.white54
                                        : Colors.white,
                                    fontSize: 16,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const SizedBox(height: 16),

            // Row 6: Is Citizen & Status removed to match screenshot
            // The values will default to 'No' and 'Active' as set in initState.
            const SizedBox(height: 16),
            const SizedBox(height: 16),

            // Checkbox: Over 18
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Theme(
                      data: ThemeData(
                        unselectedWidgetColor: _showErrorOver18
                            ? Colors.red
                            : Colors.white,
                      ),
                      child: Checkbox(
                        value: _isOver18,
                        activeColor: const Color(0xFFDA6C21),
                        checkColor: Colors.white,
                        onChanged: (val) => setState(() {
                          _isOver18 = val ?? false;
                          if (_isOver18) _showErrorOver18 = false;
                        }),
                      ),
                    ),
                    const Text(
                      'Are you over 18?',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
                if (_showErrorOver18)
                  const Padding(
                    padding: EdgeInsets.only(left: 12.0),
                    child: Text(
                      'Required',
                      style: TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 32),

            // Save Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDA6C21),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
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
                    : Text(
                        isEdit ? 'Update' : 'Save',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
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
