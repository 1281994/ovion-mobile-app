import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../services/location_service.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_text_field_phone_number.dart';
import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/modals/modal_desplegable.dart';

class ClientSupervisorUpdateScreen extends StatefulWidget {
  final ClientSupervisor?
  supervisor; // If null, it's Add Mode (but this screen implies Update... keeping optional for compatibility or forced required?)
  // Actually, if it's Update Screen, supervisor should be required.
  // But to keep it robust, I'll allow nullable but it should be passed.

  const ClientSupervisorUpdateScreen({super.key, this.supervisor});

  @override
  State<ClientSupervisorUpdateScreen> createState() =>
      _ClientSupervisorUpdateScreenState();
}

class _ClientSupervisorUpdateScreenState
    extends State<ClientSupervisorUpdateScreen> {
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

  bool _isOver18 = true;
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
  bool _showErrorOver18 = false;

  @override
  void initState() {
    super.initState();
    _fetchStates();

    if (widget.supervisor != null) {
      final s = widget.supervisor!;
      _usernameController.text = s.userName;
      _emailController.text = s.email;
      _phoneController.text = s.phoneNumber;
      _address1Controller.text = s.addressOne;
      _address2Controller.text = s.addressTwo;
      _zipCodeController.text = s.zipCode;

      _selectedStateName = s.state;
      _selectedCityName = s.city;

      _selectedIsCitizen = s.isCitizen ? 'Yes' : 'No';
      _isOver18 = true; // Always true as requested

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
        // Deferred city fetch handled in fetchStates or manually
      }
    } else {
      // Defaults for Add Mode (if used incorrectly as Add)
      _selectedStatus = 'Active';
      _selectedIsCitizen = 'No';
    }
  }

  Future<void> _fetchStates() async {
    try {
      final states = await LocationService.fetchStates();
      if (mounted) {
        setState(() {
          _statesList = states;
        });
        if (widget.supervisor != null) {
          final preSelected = _selectedStateName;
          if (preSelected != null) {
            // Try to match by Name or Code, as the API might have returned one or the other.
            final stateObj = states.firstWhere(
              (s) => s.name == preSelected || s.code == preSelected,
              orElse: () => StateModel(code: '', name: ''),
            );

            if (stateObj.code.isNotEmpty) {
              // If we matched, ensure we use the correct display name in the dropdown variable
              if (_selectedStateName != stateObj.name) {
                _selectedStateName = stateObj.name;
              }
              _fetchCities(stateObj.code);
            }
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

        // Ensure selected city is valid in the new list
        if (_selectedCityName != null && widget.supervisor != null) {
          // Try to find the city in the list by name, failing that by ID if possible (though we store name currently)
          final exists = cities.any(
            (c) => c['name'].toString() == _selectedCityName,
          );
          if (!exists) {
            // Try to match by ID if 'city' field in supervisor was an ID?
            // Or maybe the name format is slightly different.
            // For now, if exact name not found, we might want to clear it or keep it as custom?
            // Let's check if there is a match by code if we were storing code?
            final matchByCode = cities.firstWhere(
              (c) =>
                  c['name'] == _selectedCityName ||
                  c['id'].toString() == _selectedCityName,
              orElse: () => {},
            );

            if (matchByCode.isNotEmpty) {
              setState(() {
                _selectedCityName = matchByCode['name'];
              });
            }
          }
        }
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
      _showErrorUsername =
          username.isEmpty ||
          username.length < 7 ||
          RegExp(r'[0-9]').hasMatch(username);
      _showErrorEmail = email.isEmpty || !isValidEmail(email);
      _showErrorPassword = !isEdit && (password.isEmpty || password.length < 6);
      _showErrorPhone = !isValidUSPhone(phone);
      _showErrorAddress1 = address1.isEmpty;
      _showErrorZip = zip.isEmpty || !RegExp(r'^\d{5}$').hasMatch(zip);
      _showErrorState = state == null || state.isEmpty;
      _showErrorCity = city == null || city.isEmpty;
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

  Future<void> _saveData() async {
    if (!_validateFields()) return;

    setState(() => _isLoading = true);
    final userProv = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProv.usuario?.token ?? '';
    final isEdit = widget.supervisor != null; // Should always be true here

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

    bool isCitizenPayload = (_selectedIsCitizen == 'Yes');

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

    String finalState = _selectedStateName ?? "";
    try {
      final s = _statesList.firstWhere(
        (e) => e.name == _selectedStateName,
        orElse: () => StateModel(code: '', name: ''),
      );
      if (s.code.isNotEmpty) finalState = s.code;
    } catch (_) {}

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
        "tag": widget.supervisor!.tag,
        "email": _emailController.text.trim(),
        "emailConfirmed": widget.supervisor!.emailConfirmed,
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
        "createdAt": widget.supervisor!.createdAt,
      };
    } else {
      // Fallback if somehow used as Add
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
        "status": statusInt,
        "isCitizen": isCitizenPayload,
      };
    }

    // if (kDebugMode) {
    //   print('Request Body from Update Screen: $body');
    // }

    String? error;
    if (isEdit) {
      error = await ClientSupervisorService.updateSupervisor(
        token: token,
        body: body,
      );

      // Handle separate status update if changed
      if (error == null && statusInt != widget.supervisor!.status) {
        final statusError = await ClientSupervisorService.toggleStatus(
          token: token,
          userId: widget.supervisor!.userId,
          status: statusInt,
        );
        if (statusError != null) {
          error = "${error ?? ""}\nStatus update failed: $statusError";
        }
      }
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
              // Close Alert
              Navigator.pop(ctx);
              // Close Update Screen and return true to refresh details
              Navigator.pop(context, true);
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
      title: isEdit ? 'Update Supervisor' : 'Add Supervisor',
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24), // Add logic padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CustomTopButton removed as ModalDesplegable has header
            // const SizedBox(height: 32), removed for cleaner layout in modal

            // Username (Full Width)
            CustomTextField(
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
            const SizedBox(height: 16),

            // Email (Full Width)
            CustomTextField(
              label: 'Email',
              controller: _emailController,
              hintText: 'Enter email',
              showErrorBorder: _showErrorEmail,
              onChanged: (v) {
                if (_showErrorEmail) setState(() => _showErrorEmail = false);
              },
            ),
            const SizedBox(height: 16),

            // Phone Number (Full Width)
            CustomPhoneTextField(
              label: 'Phone Number',
              controller: _phoneController,
              hintText: '+1 (555) 223-4567',
              showErrorBorder: _showErrorPhone,
              onChanged: (v) {
                if (_showErrorPhone) setState(() => _showErrorPhone = false);
              },
            ),
            const SizedBox(height: 16),

            if (!isEdit) ...[
              CustomTextField(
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
              const SizedBox(height: 16),
            ],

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
                        _selectedCityName = null;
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
                      if (_showErrorZip) setState(() => _showErrorZip = false);
                      if (v.length > 5) {
                        _zipCodeController.text = v.substring(0, 5);
                        _zipCodeController.selection =
                            const TextSelection.collapsed(offset: 5);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: SizedBox(),
                ), // Project field removed as requested
              ],
            ),
            const SizedBox(height: 16),

            // Row 6: Is Citizen & Status
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: CustomDropdownField(
                    label: 'Is citizen',
                    value: _selectedIsCitizen,
                    items: const ['Yes', 'No'],
                    showError: false,
                    onChanged: (val) =>
                        setState(() => _selectedIsCitizen = val),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomDropdownField(
                    label: 'Status',
                    value: _selectedStatus,
                    items: const ['Active', 'Inactive', 'Deleted'],
                    showError: false,
                    onChanged: (val) => setState(() => _selectedStatus = val),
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
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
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
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isEdit ? 'Update' : 'Save',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (isEdit) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.edit, size: 18),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
