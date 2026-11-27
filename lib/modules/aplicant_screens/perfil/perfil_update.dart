import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
//import '../../../../widgets/login_panel_title.dart';
import '../../../../services/location_service.dart' as location_service;
import '../../../../services/location_service.dart' show StateModel;
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../../widgets/custom_main_button.dart';
import '../../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_text_field_phone_number.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/work_availability_service.dart';
import '../../../../services/job_category_service.dart';
import '../../../../services/physical_requirements_service.dart';

class PerfilUpdateScreen extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  const PerfilUpdateScreen({super.key, this.initialData});

  @override
  State<PerfilUpdateScreen> createState() => _PerfilUpdateScreenState();
}

class _PerfilUpdateScreenState extends State<PerfilUpdateScreen> {
  String? _selectedStateCode;
  String? _selectedStateName;
  String? _selectedCity;
  String? _selectedCityCode;
  List<StateModel> _states = [];
  List<Map<String, dynamic>> _cities = [];

  final _personalAddressController = TextEditingController();
  final _personalAddressOptionalController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _nameController = TextEditingController();

  String? _errorStates;
  String? _errorCities;
  bool _showErrorAddress = false;
  bool _showErrorPhone = false;
  bool _showErrorCity = false;
  bool _showErrorState = false;
  bool _showErrorZip = false;
  bool _showErrorName = false;

  List<int> _selectedWorkAvailabilityIndexes = [];
  List<int> _selectedJobTypeIndexes = [];
  int?
  _selectedPhysicalRequirementIndex; // Cambiado a nullable para manejar mejor la selección

  @override
  void initState() {
    super.initState();

    if (widget.initialData != null) {
      _nameController.text = widget.initialData!['userName'] ?? '';
      _personalAddressController.text = widget.initialData!['addressOne'] ?? '';
      _personalAddressOptionalController.text =
          widget.initialData!['addressTwo'] ?? '';
      _phoneNumberController.text = widget.initialData!['phoneNumber'] ?? '';
      _zipCodeController.text = widget.initialData!['zipCode'] ?? '';

      final stateValue = widget.initialData!['state'];
      final stateNameValue = widget.initialData!['stateName'];
      final cityValue = widget.initialData!['city'];
      final cityNameValue = widget.initialData!['cityName'];

      if (stateNameValue != null && stateNameValue.isNotEmpty) {
        _selectedStateName = stateNameValue;
      } else if (stateValue != null && stateValue.isNotEmpty) {
        _selectedStateName = stateValue;
      }

      _selectedStateCode = null;

      if (cityNameValue != null && cityNameValue.isNotEmpty) {
        _selectedCity = cityNameValue;
      } else if (cityValue != null && cityValue.isNotEmpty) {
        _selectedCity = cityValue;
      }

      _selectedCityCode = null;
    }

    _fetchStates();
  }

  @override
  void dispose() {
    _personalAddressController.dispose();
    _personalAddressOptionalController.dispose();
    _phoneNumberController.dispose();
    _zipCodeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _fetchStates() async {
    try {
      final states = await location_service.LocationService.fetchStates();
      setState(() {
        _states = states;
        _errorStates = states.isEmpty ? 'No states found.' : null;

        // Buscar el estado por NOMBRE (ya que no tenemos el código)
        if (_selectedStateName != null && _selectedStateName!.isNotEmpty) {
          final matchedState = states.firstWhere(
            (state) => state.name == _selectedStateName,
            orElse: () => StateModel(code: '', name: ''),
          );

          if (matchedState.code.isNotEmpty) {
            _selectedStateCode = matchedState.code;
            _selectedStateName = matchedState.name;

            // Cargar ciudades para este estado
            _fetchCitiesByStateName(matchedState.code);
          }
        }
      });
    } catch (e) {
      setState(() {
        _errorStates = 'Error loading states';
      });
    }
  }

  Future<void> _fetchCitiesByStateName(String stateCode) async {
    if (stateCode.isEmpty) return;

    try {
      final cities = await location_service.LocationService.fetchCitiesByState(
        stateCode,
      );

      setState(() {
        _cities = cities.map((c) {
          final name = (c['name']?.toString() ?? '').trim();
          final code = c['code']?.toString() ?? '';
          final id = c['id']?.toString() ?? '';
          return {
            'id': id,
            'code': code,
            'name': name.isNotEmpty ? name : (code.isNotEmpty ? code : id),
          };
        }).toList();

        _errorCities = _cities.isEmpty
            ? 'No cities found for this state.'
            : null;

        if (_selectedCity != null &&
            _selectedCity!.isNotEmpty &&
            _cities.isNotEmpty) {
          final matchedCity = _cities.firstWhere(
            (city) => city['name'] == _selectedCity,
            orElse: () {
              return <String, String>{'id': '', 'code': '', 'name': ''};
            },
          );

          if (matchedCity['name'].toString().isNotEmpty) {
            setState(() {
              _selectedCity = matchedCity['name'];
              _selectedCityCode = matchedCity['id'];
            });
          } else {
            if (_cities.isNotEmpty) {
              setState(() {
                _selectedCity = _cities.first['name'];
                _selectedCityCode = _cities.first['id'];
              });
            }
          }
        }
      });
    } catch (e) {
      setState(() {
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _errorCities = 'Error loading cities';
      });
    }
  }

  // Valida y devuelve la lista de campos que requieren atención
  List<String> _collectValidationErrors() {
    final errors = <String>[];

    final userName = _nameController.text.trim();
    if (userName.isEmpty) errors.add('Name');

    final addressOne = _personalAddressController.text.trim();
    if (addressOne.isEmpty || addressOne.length < 8) {
      errors.add('Personal address (min. 8 characters)');
    }

    final phoneNumber = _phoneNumberController.text.trim();
    final phoneValid = phoneNumber.isNotEmpty && isValidUSPhone(phoneNumber);
    if (!phoneValid) {
      errors.add('Phone number must be in the format +1 (XXX) XXX-XXXX');
    }

    if ((_selectedStateName ?? '').isEmpty) errors.add('State');
    if ((_selectedCity ?? '').isEmpty) errors.add('City');

    // NUEVAS VALIDACIONES DE DROPDOWNS
    if (_selectedWorkAvailabilityIndexes.isEmpty) {
      errors.add('Work availability'); // Work Availability
    }
    if (_selectedJobTypeIndexes.isEmpty) {
      errors.add('Job type of interest'); // Job Type of Interest
    }
    if (_selectedPhysicalRequirementIndex == null ||
        _selectedPhysicalRequirementIndex == 0) {
      errors.add('Physical requirements'); // Physical Requirements
    }

    final zipCode = _zipCodeController.text.trim();
    if (!RegExp(r'^\d{5}$').hasMatch(zipCode)) {
      errors.add('Zip code (5 digits)');
    }

    // Job interests are now required (see validations above).
    return errors;
  }

  String _mapStatusToMessage(int status) {
    switch (status) {
      case 400:
      case 422:
        return 'Invalid data. Please update theaddress field.';
      case 401:
        return 'Session expired. Please log in again.';
      case 403:
        return 'Unauthorized to update profile.';
      case 404:
        return 'Resource not found.';
      case 500:
        return 'Server error. Please try again later.';
      default:
        return 'Could not update profile. Code $status';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: SafeArea(
        child: Column(
          children: [
            // Header con flecha y título clicable (igual a candidato_page1)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: GestureDetector(
                onTap: () {
                  // Acción que hacía el botón circular (regresar)
                  Navigator.pop(context);
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 30),
                  height: 55,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2C252F),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: const [
                      SizedBox(width: 12),
                      Icon(Icons.arrow_back, color: Colors.white),
                      SizedBox(width: 12),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Perfil Update',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.zero,
                child: Container(
                  width: double.infinity, // panel a ancho completo
                  margin: const EdgeInsets.only(
                    top: 16,
                  ), // separación desde arriba
                  // color: const Color(0xFF231F20), // color del panel (#231F20)
                  decoration: const BoxDecoration(
                    color: Color(0xFF231F20), // color del panel (#231F20)
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 28,
                  ), // padding interno del panel
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Avatar dentro del panel
                      Center(
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: const Icon(
                            Icons.person,
                            size: 56,
                            color: Color.fromARGB(255, 218, 108, 33),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24.0),
                      CustomTextField(
                        label: 'Name',
                        controller: _nameController,
                        showErrorBorder: _showErrorName,
                        onChanged: (_) {
                          if (_showErrorName) {
                            setState(() => _showErrorName = false);
                          }
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        label: 'Personal Address',
                        controller: _personalAddressController,
                        showErrorBorder: _showErrorAddress,
                        onChanged: (_) {
                          if (_showErrorAddress) {
                            setState(() => _showErrorAddress = false);
                          }
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomTextField(
                        label: 'Personal Address (Optional)',
                        controller: _personalAddressOptionalController,
                        hintText: 'Min. 8 characters if provided',
                      ),
                      const SizedBox(height: 16.0),
                      CustomPhoneTextField(
                        controller: _phoneNumberController,
                        label: 'User’s Phone number: +1 (area code) xxx-xxxx',
                        hintText: '+1 (555) 223-4567',
                        showErrorBorder: _showErrorPhone,
                        onChanged: (_) {
                          if (_showErrorPhone) {
                            setState(() => _showErrorPhone = false);
                          }
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomDropdownField(
                        label: 'State',
                        value: _selectedStateName,
                        items: _states.map((e) => e.name).toList(),
                        showError: _showErrorState,
                        onChanged: (val) async {
                          final state = _states.firstWhere(
                            (e) => e.name == val,
                            orElse: () => StateModel(code: '', name: ''),
                          );
                          setState(() {
                            _selectedStateName = state.name;
                            _selectedStateCode = state.code;
                            _showErrorState = false;
                          });
                          if (state.code.isNotEmpty) {
                            await _fetchCitiesByStateName(state.code);
                          } else {
                            setState(() {
                              _cities = [];
                              _selectedCity = null;
                              _selectedCityCode = null;
                            });
                          }
                        },
                      ),
                      if (_errorStates != null)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: 8.0,
                            top: 4.0,
                            bottom: 4.0,
                          ),
                          child: Text(
                            _errorStates!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16.0),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                CustomDropdownField(
                                  label: 'City',
                                  value: _selectedCity,
                                  items: _cities
                                      .map((c) => c['name'] as String)
                                      .toList(),
                                  showError: _showErrorCity,
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedCity = val;
                                      final cityObj = _cities.firstWhere(
                                        (c) =>
                                            c['name'] == val ||
                                            c['code'] == val,
                                        orElse: () => <String, String>{
                                          'id': '',
                                          'code': '',
                                          'name': '',
                                        },
                                      );
                                      _selectedCityCode = cityObj['id'];
                                      _showErrorCity = false;
                                    });
                                  },
                                ),
                                if (_errorCities != null)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 8.0,
                                      top: 4.0,
                                      bottom: 4.0,
                                    ),
                                    child: Text(
                                      _errorCities!,
                                      style: const TextStyle(
                                        color: Colors.red,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16.0),
                          Expanded(
                            child: CustomTextField(
                              label: 'Zip Code',
                              controller: _zipCodeController,
                              showErrorBorder: _showErrorZip,
                              keyboardType: TextInputType.number,
                              onChanged: (val) {
                                if (_showErrorZip) {
                                  setState(() => _showErrorZip = false);
                                }
                                if (val.length > 5) {
                                  _zipCodeController.text = val.substring(0, 5);
                                  _zipCodeController.selection =
                                      TextSelection.fromPosition(
                                        TextPosition(offset: 5),
                                      );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      CustomWorkAvailabilityDropdown(
                        selectedIndexes: _selectedWorkAvailabilityIndexes,
                        onChanged: (value) {
                          setState(() {
                            _selectedWorkAvailabilityIndexes = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomJobTypeDropdown(
                        selectedIndexes: _selectedJobTypeIndexes,
                        onChanged: (value) {
                          setState(() {
                            _selectedJobTypeIndexes = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16.0),
                      CustomPhysicalRequirementsDropdown(
                        value: _selectedPhysicalRequirementIndex,
                        onChanged: (value) {
                          setState(() {
                            _selectedPhysicalRequirementIndex = value;
                          });
                        },
                      ),
                      const SizedBox(height: 32.0),
                      CustomMainButton(
                        text: 'Update',
                        onPressed: () async {
                          final usuarioProvider = Provider.of<UsuarioProvider>(
                            context,
                            listen: false,
                          );
                          final token = usuarioProvider.usuario?.token ?? '';

                          if (token.isEmpty) {
                            if (!mounted) return;
                            showDialog(
                              context: context,
                              builder: (c) => const CustomAlertDialog(
                                title: 'Authentication required',
                                message: 'Please log in again to continue.',
                                icon: Icons.highlight_off,
                                iconColor: Colors.red,
                                okText: 'Accept',
                              ),
                            );
                            return;
                          }

                          // Validación agregada
                          final errors = _collectValidationErrors();
                          if (errors.isNotEmpty) {
                            if (!mounted) return;
                            final msg =
                                'Please complete/correct:\n• ${errors.join('\n• ')}';
                            showDialog(
                              context: context,
                              builder: (c) => CustomAlertDialog(
                                title: 'Required fields',
                                message: msg,
                                icon: Icons.highlight_off,
                                iconColor: Colors.red,
                                okText: 'Understood',
                              ),
                            );
                            return;
                          }

                          // Construcción de payload
                          final body = {
                            "userName": _nameController.text.trim(),
                            "addressOne": _personalAddressController.text
                                .trim(),
                            "addressTwo": _personalAddressOptionalController
                                .text
                                .trim(),
                            "phoneNumber": _phoneNumberController.text.trim(),
                            "city": _selectedCityCode ?? '',
                            "state": _selectedStateCode ?? '',
                            "zipCode": _zipCodeController.text.trim(),
                            "isOver18": true,
                            "isCitizen": true,
                            "employmentInterests": {
                              "typesWork": _selectedJobTypeIndexes.isEmpty
                                  ? [0]
                                  : _selectedJobTypeIndexes,
                              "availability":
                                  _selectedWorkAvailabilityIndexes.isEmpty
                                  ? [0]
                                  : _selectedWorkAvailabilityIndexes,
                              "physicalCapabilities":
                                  _selectedPhysicalRequirementIndex != null
                                  ? [_selectedPhysicalRequirementIndex]
                                  : [0],
                            },
                          };

                          final url = Uri.parse(
                            'https://ovion-rest.azurewebsites.net/api/Applicants/UpdateProfile',
                          );
                          final headers = {
                            'accept': '*/*',
                            'Content-Type': 'application/json',
                            'Authorization': 'Bearer $token',
                          };

                          try {
                            final response = await http.put(
                              url,
                              headers: headers,
                              body: jsonEncode(body),
                            );
                            if (!context.mounted) return;

                            if (response.statusCode == 200) {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (c) => CustomAlertDialog(
                                  title: 'Update successful!',
                                  message:
                                      'Your profile has been updated successfully.',
                                  icon: Icons.check_circle,
                                  iconColor: Colors.green,
                                  okText: 'Accept',
                                  onOk: () {
                                    Navigator.of(c).pop();
                                    Navigator.pop(context, true);
                                  },
                                ),
                              );
                            } else {
                              // Mensaje amigable + detalles del backend si existen
                              String msg = _mapStatusToMessage(
                                response.statusCode,
                              );
                              try {
                                if (response.body.isNotEmpty) {
                                  final data = jsonDecode(response.body);
                                  // ModelState: { "errors": { "Field": ["msg1","msg2"], ... } }
                                  if (data is Map && data['errors'] is Map) {
                                    final errs = <String>[];
                                    (data['errors'] as Map).forEach((k, v) {
                                      if (v is List && v.isNotEmpty) {
                                        errs.addAll(v.map((e) => e.toString()));
                                      } else if (v != null) {
                                        errs.add(v.toString());
                                      }
                                    });
                                    if (errs.isNotEmpty) {
                                      msg = '$msg\n\n• ${errs.join('\n• ')}';
                                    }
                                  } else if (data is Map &&
                                      (data['message'] != null ||
                                          data['error'] != null)) {
                                    final m = (data['message'] ?? data['error'])
                                        .toString();
                                    if (m.isNotEmpty) msg = '$msg\n\n$m';
                                  }
                                }
                              } catch (_) {}
                              showDialog(
                                context: context,
                                builder: (c) => CustomAlertDialog(
                                  title: 'Update failed',
                                  message: msg,
                                  icon: Icons.highlight_off,
                                  iconColor: Colors.red,
                                  okText: 'Accept',
                                ),
                              );
                            }
                          } catch (e) {
                            if (!context.mounted) return;
                            showDialog(
                              context: context,
                              builder: (c) => const CustomAlertDialog(
                                title: 'Connection error',
                                message:
                                    'Could not connect to the server. Please try again.',
                                icon: Icons.highlight_off,
                                iconColor: Colors.red,
                                okText: 'Accept',
                              ),
                            );
                          }
                        },
                      ),
                    ],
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

class CustomWorkAvailabilityDropdown extends StatefulWidget {
  final List<int> selectedIndexes;
  final Function(List<int>) onChanged;
  const CustomWorkAvailabilityDropdown({
    super.key,
    required this.selectedIndexes,
    required this.onChanged,
  });

  @override
  State<CustomWorkAvailabilityDropdown> createState() =>
      _CustomWorkAvailabilityDropdownState();
}

class _CustomWorkAvailabilityDropdownState
    extends State<CustomWorkAvailabilityDropdown> {
  bool _expanded = false;
  List<WorkAvailability> _options = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchWorkAvailabilities();
  }

  Future<void> _fetchWorkAvailabilities() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await WorkAvailabilityService.fetchWorkAvailabilities();
      setState(() {
        _options = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading options';
        _loading = false;
      });
    }
  }

  void _toggleSelection(int idx) {
    setState(() {
      if (widget.selectedIndexes.contains(idx)) {
        widget.selectedIndexes.remove(idx);
      } else {
        widget.selectedIndexes.add(idx);
      }
      widget.onChanged(widget.selectedIndexes);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            decoration: BoxDecoration(
              color: _expanded
                  ? Color.fromARGB(255, 218, 108, 33)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Work Availability',
                  style: TextStyle(
                    color: _expanded ? Colors.white : Colors.black,
                    fontSize: 16,
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0.0,
                  duration: Duration(milliseconds: 200),
                  child: Icon(Icons.arrow_forward_ios, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Text(_error!, style: TextStyle(color: Colors.red)),
                  )
                : Column(
                    children: _options.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final option = entry.value;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CheckboxListTile(
                          title: Text(
                            option.name,
                            style: TextStyle(color: Colors.black),
                          ),
                          value: widget.selectedIndexes.contains(idx),
                          onChanged: (_) => _toggleSelection(idx),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Color.fromARGB(255, 218, 108, 33),
                          checkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
          ),
      ],
    );
  }
}

class CustomJobTypeDropdown extends StatefulWidget {
  final List<int> selectedIndexes;
  final Function(List<int>) onChanged;
  const CustomJobTypeDropdown({
    super.key,
    required this.selectedIndexes,
    required this.onChanged,
  });

  @override
  State<CustomJobTypeDropdown> createState() => _CustomJobTypeDropdownState();
}

class _CustomJobTypeDropdownState extends State<CustomJobTypeDropdown> {
  bool _expanded = false;
  List<JobCategory> _options = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchJobCategories();
  }

  Future<void> _fetchJobCategories() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await JobCategoryService.fetchJobCategories();
      setState(() {
        _options = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading job categories';
        _loading = false;
      });
    }
  }

  void _toggleSelection(int idx) {
    setState(() {
      if (widget.selectedIndexes.contains(idx)) {
        widget.selectedIndexes.remove(idx);
      } else {
        widget.selectedIndexes.add(idx);
      }
      widget.onChanged(widget.selectedIndexes);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            decoration: BoxDecoration(
              color: _expanded
                  ? Color.fromARGB(255, 218, 108, 33)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Job Type of Interest (Optional)',
                  style: TextStyle(
                    color: _expanded ? Colors.white : Colors.black,
                    fontSize: 16,
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0.0,
                  duration: Duration(milliseconds: 200),
                  child: Icon(Icons.arrow_forward_ios, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF201E1F),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Text(_error!, style: TextStyle(color: Colors.red)),
                  )
                : Column(
                    children: _options.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final option = entry.value;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CheckboxListTile(
                          title: Text(
                            option.name,
                            style: TextStyle(color: Colors.black),
                          ),
                          value: widget.selectedIndexes.contains(idx),
                          onChanged: (_) => _toggleSelection(idx),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Color.fromARGB(255, 218, 108, 33),
                          checkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
          ),
      ],
    );
  }
}

class CustomPhysicalRequirementsDropdown extends StatefulWidget {
  final int? value; // Cambiado a nullable
  final Function(int?) onChanged; // Cambiado a nullable
  const CustomPhysicalRequirementsDropdown({
    super.key,
    this.value,
    required this.onChanged,
  });

  @override
  State<CustomPhysicalRequirementsDropdown> createState() =>
      _CustomPhysicalRequirementsDropdownState();
}

class _CustomPhysicalRequirementsDropdownState
    extends State<CustomPhysicalRequirementsDropdown> {
  bool _expanded = false;
  List<PhysicalRequirement> _options = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPhysicalRequirements();
  }

  Future<void> _fetchPhysicalRequirements() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data =
          await PhysicalRequirementsService.fetchPhysicalRequirements();
      setState(() {
        _options = data;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Error loading physical requirements';
        _loading = false;
      });
    }
  }

  void _select(int? idx) {
    setState(() {
      _expanded = false;
    });
    widget.onChanged(idx);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => setState(() => _expanded = !_expanded),
          child: Container(
            decoration: BoxDecoration(
              color: _expanded
                  ? Color.fromARGB(255, 218, 108, 33)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.value != null && widget.value! > 0
                      ? _options
                            .firstWhere(
                              (pr) => _options.indexOf(pr) + 1 == widget.value,
                            )
                            .description
                      : 'Physical Requirements (Optional)',
                  style: TextStyle(
                    color: _expanded ? Colors.white : Colors.black,
                    fontSize: 16,
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0.0,
                  duration: Duration(milliseconds: 200),
                  child: Icon(Icons.arrow_forward_ios, color: Colors.black),
                ),
              ],
            ),
          ),
        ),
        if (_expanded)
          Container(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                ? Center(
                    child: Text(_error!, style: TextStyle(color: Colors.red)),
                  )
                : Column(
                    children: _options.asMap().entries.map((entry) {
                      final idx = entry.key + 1;
                      final option = entry.value;
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: CheckboxListTile(
                          title: Text(
                            option.description,
                            style: TextStyle(color: Colors.black),
                          ),
                          value: widget.value == idx,
                          onChanged: (_) => _select(idx),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: Color.fromARGB(255, 218, 108, 33),
                          checkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
          ),
      ],
    );
  }
}
