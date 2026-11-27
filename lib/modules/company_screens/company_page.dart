import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/company_provider.dart';
import '../../../widgets/progress_bar_steps.dart';

import '../../../widgets/custom_main_button.dart';
import '../../../services/job_category_service.dart';
import '../../../services/location_service.dart' as location_service;
import '../../../services/location_service.dart' show StateModel;
import '../../../widgets/custom_dropdown_field.dart';

class CompanyPage1 extends StatefulWidget {
  const CompanyPage1({super.key});

  @override
  State<CompanyPage1> createState() => _CompanyPage1State();
}

class _CompanyPage1State extends State<CompanyPage1> {
  final _nameController = TextEditingController();
  final _reasonController = TextEditingController();
  final _personalAddressOptionalController = TextEditingController();

  String? _selectedSector;
  String? _selectedSectorId;
  int? _selectedSectorIndex;
  String? _selectedNumber;
  int? _selectedNumberValue;
  String? _selectedStateName;
  String? _selectedStateCode;
  String? _selectedCity;
  String? _selectedCityCode;

  bool _errName = false;
  bool _errSector = false;
  bool _errNumber = false;
  bool _errState = false;
  bool _errCity = false;

  List<Map<String, dynamic>> _sectors = [];
  final List<String> _numbers = ['1-10', '11-20', '21-30', '31-50', '50-100+'];
  List<StateModel> _states = [];
  List<Map<String, dynamic>> _cities = [];
  bool _hasCities = true;

  @override
  void initState() {
    super.initState();
    _fetchSectors();
    _fetchStates();
  }

  Future<void> _fetchStates() async {
    try {
      final states = await location_service.LocationService.fetchStates();
      if (!mounted) return;
      setState(() {
        _states = states;
        _selectedStateName = null;
        _selectedStateCode = null;
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _hasCities = true;
      });
    } catch (e) {
      // error handling silent — no debug prints
    }
  }

  Future<void> _fetchCities(String? stateCode) async {
    if (stateCode == null || stateCode.isEmpty) {
      setState(() {
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _hasCities = false;
      });
      return;
    }
    try {
      final cities = await location_service.LocationService.fetchCitiesByState(
        stateCode,
      );
      if (!mounted) return;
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
        _hasCities = _cities.isNotEmpty;
      });
    } catch (e) {
      setState(() {
        _cities = [];
        _selectedCity = null;
        _selectedCityCode = null;
        _hasCities = false;
      });
    }
  }

  bool _loadingSectors = false;
  bool _errorSectors = false;

  Future<void> _fetchSectors() async {
    setState(() {
      _loadingSectors = true;
      _errorSectors = false;
    });
    try {
      final sectores = await JobCategoryService.fetchJobCategories();
      if (!mounted) return;
      setState(() {
        _sectors = sectores
            .map((e) => {'name': e.name, 'id': e.id.toString()})
            .toList();
        if (!_sectors.any((s) => s['name'] == _selectedSector)) {
          _selectedSector = null;
          _selectedSectorId = null;
        }
      });
    } catch (e) {
      setState(() {
        _errorSectors = true;
      });
    }
    setState(() {
      _loadingSectors = false;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reasonController.dispose();
    _personalAddressOptionalController.dispose();
    super.dispose();
  }

  void _next() {
    final name = _nameController.text.trim();
    final reason = _reasonController.text.trim();
    final personalAddressOptional = _personalAddressOptionalController.text
        .trim();
    setState(() {
      _errName = name.isEmpty || name.length < 8;
      _errSector = _selectedSector == null || _selectedSector!.isEmpty;
      _errNumber = _selectedNumber == null || _selectedNumber!.isEmpty;
      _errState =
          _selectedStateCode == null ||
          _selectedStateCode!.isEmpty ||
          _selectedStateName == null ||
          _selectedStateName!.isEmpty;
      _errCity =
          _hasCities &&
          (_selectedCityCode == null || _selectedCityCode!.isEmpty);
    });

    final hasError =
        _errName || _errSector || _errNumber || _errState || _errCity;

    if (hasError) {
      _showErrorDialog();
      return;
    }

    Provider.of<CompanyProvider>(context, listen: false).update(
      name: name,
      reason: reason.isNotEmpty ? reason : "reason not described",
      sector: _selectedSector,
      sectorId: _selectedSectorId,
      sectorIndex: (_selectedSectorIndex != null && _selectedSectorIndex! >= 1)
          ? _selectedSectorIndex
          : 1,
      numberOfEmployees: _selectedNumber,
      numberOfEmployeesValue: _selectedNumberValue ?? 10,
      addressOptional: personalAddressOptional,
      state: _selectedStateName,
      stateCode: _selectedStateCode,
      city: _selectedCity,
      cityCode: _selectedCityCode,
    );

    Navigator.pushNamed(context, '/company-page2');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Complete data.')));
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.red, width: 3),
              ),
              child: const Center(
                child: Icon(Icons.close, color: Colors.red, size: 40),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'WARNING',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            const Text(
              'Please complete all required fields correctly.',
              style: TextStyle(color: Colors.black87, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(c),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 255, 115, 0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('OK'),
              ),
            ),
          ],
        ),
      ),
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
          '/sign-up',
          (route) => false,
        );
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (_, _) {
              return Column(
                children: [
                  const SizedBox(height: 20),
                  GestureDetector(
                    onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      '/sign-up',
                      (route) => false,
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      height: 55,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2C252F),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          const Icon(Icons.arrow_back, color: Colors.white),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Center(
                              child: Text(
                                'Sign up company',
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
                          const SizedBox(width: 12),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 20,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161616),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                          topRight: Radius.circular(18),
                          bottomLeft: Radius.circular(15),
                          bottomRight: Radius.circular(15),
                        ),
                        border: const Border(
                          top: BorderSide(color: Colors.orange, width: 3),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const ProgressBarSteps(
                              currentStep: 1,
                              totalSteps: 3,
                            ),
                            const SizedBox(height: 20),
                            const Center(
                              child: Text(
                                "Let's start registering\nyour company",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  height: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            _buildTextField(
                              "Company Name",
                              controller: _nameController,
                              showError: _errName,
                              onChanged: (val) {
                                setState(() {
                                  // Solo actualizar el nombre
                                });
                              },
                            ),
                            const SizedBox(height: 15),
                            _buildTextField(
                              "Reason (Optional)",
                              controller: _reasonController,
                              showError: false,
                              onChanged: (val) {},
                            ),
                            const SizedBox(height: 15),
                            _loadingSectors
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.orange,
                                    ),
                                  )
                                : _errorSectors
                                ? Row(
                                    children: [
                                      const Icon(
                                        Icons.error,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        "Error al cargar sectores",
                                        style: TextStyle(color: Colors.red),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.refresh,
                                          color: Colors.orange,
                                        ),
                                        onPressed: _fetchSectors,
                                      ),
                                    ],
                                  )
                                : CustomDropdownField(
                                    label: "Sector",
                                    value: _selectedSector,
                                    items: _sectors
                                        .map((e) => e['name'] as String)
                                        .toList(),
                                    showError: _errSector,
                                    onChanged: (val) {
                                      setState(() {
                                        _selectedSector = val;
                                        final index = _sectors.indexWhere(
                                          (e) => e['name'] == val,
                                        );
                                        _selectedSectorIndex = index >= 0
                                            ? index + 1
                                            : null;
                                        _errSector = false;
                                      });
                                    },
                                  ),
                            const SizedBox(height: 15),
                            CustomDropdownField(
                              label: "Select number of employees",
                              value: _selectedNumber,
                              items: _numbers,
                              showError: _errNumber,
                              onChanged: (val) {
                                setState(() {
                                  _selectedNumber = val;
                                  final idx = _numbers.indexOf(val ?? '');
                                  final values = [10, 20, 30, 50, 100];
                                  _selectedNumber = val;
                                  _selectedNumberValue = idx >= 0
                                      ? values[idx]
                                      : 10;
                                  _errNumber = false;
                                });
                              },
                            ),
                            const SizedBox(height: 15),
                            Row(
                              children: [
                                Expanded(
                                  child: CustomDropdownField(
                                    label: "State",
                                    value: _selectedStateName,
                                    items: _states.map((e) => e.name).toList(),
                                    showError: _errState,
                                    onChanged: (val) async {
                                      final state = _states.firstWhere(
                                        (e) => e.name == val,
                                        orElse: () =>
                                            StateModel(code: '', name: ''),
                                      );
                                      setState(() {
                                        _selectedStateName = state.name;
                                        _selectedStateCode = state.code;
                                        _errState = false;
                                        _selectedCity = null;
                                        _selectedCityCode = null;
                                        _errCity = false;
                                      });
                                      await _fetchCities(state.code);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (_hasCities)
                                  Expanded(
                                    child: CustomDropdownField(
                                      label: "City",
                                      value: _selectedCity,
                                      items: _cities
                                          .map((c) => c['name'] as String)
                                          .toList(),
                                      showError: _errCity,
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
                                          _errCity = false;
                                        });
                                      },
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            CustomMainButton(
                              text: 'Next',
                              onPressed: _loadingSectors ? null : _next,
                            ),
                            const SizedBox(height: 20),
                            const Center(
                              child: Text.rich(
                                TextSpan(
                                  text: "Company ",
                                  style: TextStyle(color: Colors.white),
                                  children: [
                                    TextSpan(
                                      text: "Information",
                                      style: TextStyle(
                                        color: Color.fromARGB(
                                          255,
                                          218,
                                          108,
                                          33,
                                        ),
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
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label, {
    TextEditingController? controller,
    bool showError = false,
    TextInputType? keyboardType,
    void Function(String)? onChanged,
  }) {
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
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: label,
            hintStyle: const TextStyle(color: Colors.white54),
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: showError ? Colors.red : Colors.orange,
                width: showError ? 2 : 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: showError ? Colors.red : Colors.orange,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red, width: 2),
            ),
            errorText: showError && label == "Company Name"
                ? 'Minimum 8 characters'
                : (showError ? 'Required field' : null),
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
