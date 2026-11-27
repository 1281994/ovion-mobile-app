import 'package:flutter/material.dart';
import '../../../services/location_service.dart' as location_service;
import '../../../services/location_service.dart' show StateModel;
import '../../../models/candidate_data.dart';
import '../../../widgets/progress_bar_steps.dart';
import '../../../widgets/custom_text_field.dart';
import '../../../widgets/custom_text_field_phone_number.dart';
import '../../../widgets/custom_alert_dialog.dart';
import '../../../widgets/custom_main_button.dart';
import '../../../widgets/custom_dropdown_field.dart';

class CandidatoPage2 extends StatefulWidget {
  const CandidatoPage2({super.key});

  @override
  State<CandidatoPage2> createState() => _CandidatoPage2State();
}

class _CandidatoPage2State extends State<CandidatoPage2> {
  String? _selectedStateName;
  String? _selectedCity;
  String? _selectedCityCode;
  List<StateModel> _states = [];
  List<Map<String, dynamic>> _cities = [];

  final _personalAddressController = TextEditingController();
  final _personalAddressOptionalController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _zipCodeController = TextEditingController();

  String? _errorStates;
  String? _errorCities;
  bool _showErrorAddress = false;

  bool _showErrorPhone = false;
  bool _showErrorCity = false;
  bool _showErrorState = false;
  bool _showErrorZip = false;

  @override
  void initState() {
    super.initState();
    _fetchStates();
  }

  @override
  void dispose() {
    _personalAddressController.dispose();
    _personalAddressOptionalController.dispose();
    _phoneNumberController.dispose();
    _zipCodeController.dispose();
    super.dispose();
  }

  Future<void> _fetchStates() async {
    try {
      final states = await location_service.LocationService.fetchStates();
      setState(() {
        _states = states;
        _selectedStateName = null;
        _cities = [];
        _selectedCity = null;
        _errorStates = states.isEmpty ? 'No states found.' : null;
      });
    } catch (_) {
      setState(() {
        _errorStates = 'Error loading states';
      });
    }
  }

  Future<void> _fetchCities(String? stateCode) async {
    if (stateCode == null || stateCode.isEmpty) {
      setState(() {
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _errorCities = null;
      });
      return;
    }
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
        _selectedCity = null;
        _selectedCityCode = null;
        _errorCities = _cities.isEmpty ? 'No cities found.' : null;
      });
    } catch (_) {
      setState(() {
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _errorCities = 'Error loading cities';
      });
    }
  }

  void _next() {
    final address = _personalAddressController.text.trim();
    final addressOptionalRaw = _personalAddressOptionalController.text.trim();
    final addressOptional = addressOptionalRaw.isNotEmpty
        ? addressOptionalRaw
        : "not entered";
    final phone = _phoneNumberController.text.trim();
    final city = _selectedCity ?? '';
    final cityCode = _selectedCityCode ?? '';
    final state = _selectedStateName ?? '';
    final stateCode = _states
        .firstWhere(
          (e) => e.name == state,
          orElse: () => StateModel(code: '', name: ''),
        )
        .code;
    final zip = _zipCodeController.text.trim();
    final isZipValid = RegExp(r'^\d{5}$').hasMatch(zip);

    final candidate = CandidateData();
    candidate.personalAddress = address;
    candidate.personalAddressOptional = addressOptional;
    candidate.phoneNumber = phone;
    candidate.city = city;
    candidate.cityCode = cityCode;
    candidate.state = state;
    candidate.stateCode = stateCode;
    candidate.zipCode = zip;

    setState(() {
      _showErrorAddress = address.isEmpty || address.length < 8;

      _showErrorPhone = phone.isEmpty;
      _showErrorCity = city.isEmpty;
      _showErrorState = state.isEmpty;
      _showErrorZip = zip.isEmpty || !isZipValid;
    });

    if (_showErrorAddress ||
        _showErrorPhone ||
        _showErrorCity ||
        _showErrorState ||
        _showErrorZip) {
      String errorMsg = 'Please complete all required fields.';
      if (_showErrorAddress) {
        errorMsg = 'Personal Address must be at least 8 characters.';
      } else if (!_showErrorZip && !isZipValid) {
        errorMsg = 'Zip Code must be exactly 5 digits.';
      }
      showDialog(
        context: context,
        builder: (context) =>
            CustomAlertDialog(title: 'WARNING', message: errorMsg),
      );
      return;
    }

    final prevData =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ??
        {};
    final data = {
      ...prevData,
      'personalAddress': address,
      'personalAddressOptional': addressOptional,
      'phoneNumber': phone,
      'city': city,
      'state': state,
      'zipCode': zip,
    };

    Navigator.pushReplacementNamed(
      context,
      '/candidato-page3',
      arguments: data,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/candidato-page1',
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/candidato-page1',
                      (route) => false,
                    );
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
                              'Sign up candidate',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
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
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF161616),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      topRight: Radius.circular(18),
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                    border: const Border(
                      top: BorderSide(
                        color: Color.fromARGB(255, 218, 108, 33),
                        width: 3,
                      ),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 28,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const ProgressBarSteps(currentStep: 2),
                        const SizedBox(height: 8.0),
                        const Center(
                          child: Text(
                            'Enter your personal details',
                            style: TextStyle(
                              fontSize: 22.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12.0),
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
                          label: 'User’s Phone number',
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
                              _showErrorState = false;
                            });
                            if (state.code.isNotEmpty) {
                              await _fetchCities(state.code);
                            } else {
                              setState(() {
                                _cities = [];
                                _selectedCity = null;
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
                                    _zipCodeController.text = val.substring(
                                      0,
                                      5,
                                    );
                                    _zipCodeController.selection =
                                        const TextSelection.collapsed(
                                          offset: 5,
                                        );
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32.0),
                        CustomMainButton(text: 'Next', onPressed: _next),
                        const SizedBox(height: 16.0),
                        const Center(
                          child: Text.rich(
                            TextSpan(
                              text: 'Company ',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.0,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Information',
                                  style: TextStyle(
                                    color: Color.fromARGB(255, 218, 108, 33),
                                    fontSize: 16.0,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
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
        ),
      ),
    );
  }
}
