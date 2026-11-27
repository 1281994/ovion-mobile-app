import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../services/client_project_service.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../services/work_availability_service.dart';
import '../../../../services/physical_requirements_service.dart';
import '../../../../services/job_category_service.dart';
import '../../../../services/location_service.dart';
import '../../../../models/client_project_model.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/modals/modal_desplegable.dart';

class ClientAddVacancyScreen extends StatefulWidget {
  final ClientProject? project;

  const ClientAddVacancyScreen({super.key, this.project});

  @override
  State<ClientAddVacancyScreen> createState() => _ClientAddVacancyScreenState();
}

class _ClientAddVacancyScreenState extends State<ClientAddVacancyScreen> {
  // Helper method for numeric stepper
  Widget _buildNumericStepper({
    required String label,
    required TextEditingController controller,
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
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2C252F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFF47721), width: 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 15,
                    ),
                    border: InputBorder.none,
                    hintText: 'Enter integer',
                    hintStyle: TextStyle(color: Colors.white54),
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: () {
                      int val = int.tryParse(controller.text) ?? 0;
                      controller.text = (val + 1).toString();
                    },
                    child: const Icon(
                      Icons.arrow_drop_up,
                      color: Color(0xFFF47721),
                      size: 24,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      int val = int.tryParse(controller.text) ?? 0;
                      if (val > 1) {
                        controller.text = (val - 1).toString();
                      }
                    },
                    child: const Icon(
                      Icons.arrow_drop_down,
                      color: Color(0xFFF47721),
                      size: 24,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ],
    );
  }

  final _titleController = TextEditingController();
  final _positionsController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();

  // Dropdown Data
  List<WorkAvailability> _workAvailabilities = [];
  List<JobCategory> _jobCategories = [];
  List<PhysicalRequirement> _physicalRequirementsList = [];
  List<ClientProject> _projectsList = [];
  List<ClientSupervisor> _supervisorsList = [];
  List<StateModel> _statesList = [];
  List<Map<String, dynamic>> _citiesList = [];

  // Selected Values
  WorkAvailability? _selectedWorkAvailability;
  JobCategory? _selectedJobCategory;
  ClientProject? _selectedProject;

  final List<PhysicalRequirement> _selectedPhysicalRequirements = [];
  final List<ClientSupervisor> _selectedSupervisors = [];

  String? _selectedStateName;
  String? _selectedCityName;

  DateTime? _startDate;
  DateTime? _endDate;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      _selectedProject = widget.project;
    }
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) return;

    try {
      final workAvail = await WorkAvailabilityService.fetchWorkAvailabilities();
      final jobCats = await JobCategoryService.fetchJobCategories();
      final physReqs =
          await PhysicalRequirementsService.fetchPhysicalRequirements();
      final states = await LocationService.fetchStates();

      // Fetch projects only if we need to select one
      List<ClientProject> projects = [];
      if (widget.project == null) {
        final projectResponse = await ClientProjectService.getProjects(
          token: token,
          pageNumber: 1,
          pageSize: 100,
        );
        projects = (projectResponse?.data ?? [])
            .where((p) => p.status == 1)
            .toList();
      } else {
        // If project is fixed, we might still want it in the list to displaying it nicely or just use widget.project
        projects = [widget.project!];
      }

      // Fetch supervisors
      final supervisorResponse = await ClientSupervisorService.getSupervisors(
        token: token,
        pageNumber: 1,
        pageSize: 100,
      );
      final supervisors = (supervisorResponse?.data ?? [])
          .where((s) => s.status == 1)
          .toList();

      if (mounted) {
        setState(() {
          _workAvailabilities = workAvail;
          _jobCategories = jobCats;
          _physicalRequirementsList = physReqs;
          _statesList = states;
          _projectsList = projects;
          _supervisorsList = supervisors;
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Error loading form data: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _fetchCities(String stateName) async {
    try {
      final stateObj = _statesList.firstWhere(
        (element) => element.name == stateName,
        orElse: () => StateModel(code: '', name: ''),
      );

      if (stateObj.code.isEmpty) return;

      final cities = await LocationService.fetchCitiesByState(stateObj.code);
      if (mounted) {
        setState(() {
          _citiesList = cities;
          _selectedCityName = null;
        });
      }
    } catch (e) {
      // Handle silently
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: 'Error',
        message: message,
        iconColor: Colors.red,
        onOk: () => Navigator.pop(context),
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => CustomAlertDialog(
        title: 'Success',
        message: 'Vacancy added successfully!',
        iconColor: Colors.green,
        onOk: () {
          Navigator.pop(context);
          Navigator.pop(context, true);
        },
      ),
    );
  }

  bool _validate() {
    List<String> missing = [];
    if (_titleController.text.trim().isEmpty) missing.add('Vacancy Title');
    if (_positionsController.text.trim().isEmpty) {
      missing.add('Required Positions');
    }
    if (_descriptionController.text.trim().isEmpty) missing.add('Description');
    if (_addressController.text.trim().isEmpty) missing.add('Address');
    if (_selectedStateName == null) missing.add('State');
    if (_selectedCityName == null) missing.add('City');
    if (_selectedWorkAvailability == null) missing.add('Work Availability');
    if (_selectedJobCategory == null) missing.add('Job Category');

    if (missing.isNotEmpty) {
      _showErrorDialog(
        'Please fill in the following fields: ${missing.join(', ')}',
      );
      return false;
    }

    if (int.tryParse(_positionsController.text) == null) {
      _showErrorDialog('Required Positions must be a valid integer.');
      return false;
    }

    if (_zipCodeController.text.isNotEmpty) {
      if (_zipCodeController.text.length != 5 ||
          int.tryParse(_zipCodeController.text) == null) {
        _showErrorDialog('Zip Code must be exactly 5 digits if provided.');
        return false;
      }
    }

    // Mutually exclusive check
    if (_selectedProject != null && _selectedSupervisors.isNotEmpty) {
      _showErrorDialog(
        'You cannot select both a Project and Supervisors. Please choose only one.',
      );
      return false;
    }

    // Date Validation: End Date must be after Start Date
    if (_startDate != null && _endDate != null) {
      if (!_endDate!.isAfter(_startDate!)) {
        _showErrorDialog('End Date must be after Start Date.');
        return false;
      }
    }

    return true;
  }

  Future<void> _handleSave() async {
    if (!_validate()) return;

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null || token.isEmpty) return;

    setState(() => _isLoading = true);

    String stateCode = '';
    try {
      final s = _statesList.firstWhere((e) => e.name == _selectedStateName);
      stateCode = s.code;
    } catch (_) {}

    dynamic cityId;
    try {
      final c = _citiesList.firstWhere((e) => e['name'] == _selectedCityName);
      cityId = c['id'];
      if (cityId is String) {
        final p = int.tryParse(cityId);
        if (p != null) cityId = p;
      }
    } catch (_) {}

    final Map<String, dynamic> payload = {
      "vacancyTitle": _titleController.text.trim(),
      "location": _addressController.text.trim(),
      "description": _descriptionController.text.trim(),
      "requiredPositions": int.parse(_positionsController.text),
      "state": stateCode,
      "city": cityId.toString(),
      "workAvailabilityId": _selectedWorkAvailability!.id,
      "jobCategoryId": _selectedJobCategory!.id,
    };

    if (_zipCodeController.text.isNotEmpty) {
      payload["zipCode"] = _zipCodeController.text;
    } else {
      payload["zipCode"] = "";
    }

    if (_startDate != null) {
      payload["startDate"] = _startDate!.toIso8601String();
    }
    if (_endDate != null) payload["endDate"] = _endDate!.toIso8601String();

    if (_selectedPhysicalRequirements.isNotEmpty) {
      payload["physicalRequirements"] = _selectedPhysicalRequirements
          .map((e) => e.id)
          .toList();
    } else {
      payload["physicalRequirements"] = [];
    }

    if (_selectedProject != null) {
      payload["projectId"] = _selectedProject!.projectId;
    } else {
      payload["projectId"] = null;
    }

    if (_selectedSupervisors.isNotEmpty) {
      payload["supervisorsId"] = _selectedSupervisors
          .map((e) => e.userId)
          .toList();
    } else {
      payload["supervisorsId"] = [];
    }

    final result = await ClientVacancyService.createVacancy(
      token: token,
      body: payload,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (result is String &&
          (result.startsWith('Error') || result.contains('Failed'))) {
        _showErrorDialog(result);
      } else {
        _showSuccessDialog();
      }
    }
  }

  void _showPhysicalReqSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2C252F),
              title: const Text(
                'Select Physical Requirements',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _physicalRequirementsList.length,
                  itemBuilder: (context, index) {
                    final req = _physicalRequirementsList[index];
                    final isSelected = _selectedPhysicalRequirements.any(
                      (e) => e.id == req.id,
                    );
                    return CheckboxListTile(
                      title: Text(
                        req.description,
                        style: const TextStyle(color: Colors.white),
                      ),
                      value: isSelected,
                      activeColor: Colors.orange,
                      checkColor: Colors.white,
                      onChanged: (val) {
                        setDialogState(() {
                          if (val == true) {
                            _selectedPhysicalRequirements.add(req);
                          } else {
                            _selectedPhysicalRequirements.removeWhere(
                              (e) => e.id == req.id,
                            );
                          }
                        });
                        setState(() {});
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Done',
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showSupervisorsSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2C252F),
              title: const Text(
                'Select Supervisors',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _supervisorsList.length,
                  itemBuilder: (context, index) {
                    final sup = _supervisorsList[index];
                    final isSelected = _selectedSupervisors.any(
                      (e) => e.userId == sup.userId,
                    );
                    return CheckboxListTile(
                      title: Text(
                        sup.userName,
                        style: const TextStyle(color: Colors.white),
                      ),
                      value: isSelected,
                      activeColor: Colors.orange,
                      checkColor: Colors.white,
                      onChanged: (val) {
                        setDialogState(() {
                          if (val == true) {
                            _selectedSupervisors.add(sup);
                          } else {
                            _selectedSupervisors.removeWhere(
                              (e) => e.userId == sup.userId,
                            );
                          }
                        });
                        setState(() {
                          if (_selectedSupervisors.isNotEmpty) {
                            _selectedProject = null;
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Done',
                    style: TextStyle(color: Colors.orange),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildPhysicalReqMultiSelect() {
    final count = _selectedPhysicalRequirements.length;
    final text = count > 0 ? '$count selected' : 'Select Requirements';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Physical Requirements",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: _showPhysicalReqSelectionDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF2C252F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(text, style: const TextStyle(color: Colors.white)),
                const Icon(Icons.arrow_drop_down, color: Colors.orange),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupervisorMultiSelect() {
    final count = _selectedSupervisors.length;
    final text = count > 0 ? '$count selected' : 'Select Supervisors';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Assigned Supervisors",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () {
            if (widget.project != null) {
              // If project is fixed/assigned, suppress or show warning
              // But user can only see this if we decide to show it.
              // Default logic: show dialog.
              _showSupervisorsSelectionDialog();
            } else {
              _showSupervisorsSelectionDialog();
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF2C252F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange, width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(color: Colors.white),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Colors.orange),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ModalDesplegable(
      title: 'Add Vacancy',
      child: _isLoading && _workAvailabilities.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CustomTextField(
                    label: 'Title',
                    controller: _titleController,
                    hintText: 'Enter the vacancy title',
                  ),
                  const SizedBox(height: 16),

                  _buildNumericStepper(
                    label: 'Required Positions',
                    controller: _positionsController,
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Description',
                    controller: _descriptionController,
                    maxLines: 4,
                    hintText: 'Enter the description',
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Address',
                    controller: _addressController,
                    hintText: 'Enter the vacancy Address',
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdownField(
                          label: 'State',
                          value: _selectedStateName,
                          items: _statesList
                              .map((e) => e.name)
                              .toSet()
                              .toList(),
                          showError: false,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedStateName = val;
                                _citiesList = [];
                                _selectedCityName = null;
                              });
                              _fetchCities(val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomDropdownField(
                          label: 'City',
                          value: _selectedCityName,
                          items: _citiesList
                              .map((e) => e['name'].toString())
                              .toSet()
                              .toList(),
                          showError: false,
                          onChanged: (val) =>
                              setState(() => _selectedCityName = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Zip Code',
                    controller: _zipCodeController,
                    keyboardType: TextInputType.number,
                    hintText: 'Enter zip code (optional)',
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.blue.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2.0),
                          child: Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "If you assign a project, you will not be able to assign supervisors. Project-based vacancies are managed as a group. If no project is assigned, you can select individual supervisors.",
                            style: TextStyle(
                              color: Colors.blue[100],
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    "You can choose only one option. Each option is optional.",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: Opacity(
                          opacity: widget.project != null ? 0.6 : 1.0,
                          child: CustomDropdownField(
                            label: 'Assign project',
                            value: _selectedProject?.name,
                            items: _projectsList
                                .map((e) => e.name)
                                .toSet()
                                .toList(),
                            showError: false,
                            // Disable dropdown if widget.project is set
                            enabled: widget.project == null,
                            onChanged: (val) {
                              if (val != null) {
                                setState(() {
                                  _selectedProject = _projectsList.firstWhere(
                                    (e) => e.name == val,
                                  );
                                  _selectedSupervisors.clear();
                                });
                              }
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: widget.project != null
                            ? Container() // Hide supervisors if project is forced
                            : _buildSupervisorMultiSelect(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: CustomDropdownField(
                          label: 'Work Availability',
                          value: _selectedWorkAvailability?.name,
                          items: _workAvailabilities
                              .map((e) => e.name)
                              .toSet()
                              .toList(),
                          showError: false,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedWorkAvailability = _workAvailabilities
                                    .firstWhere((e) => e.name == val);
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomDropdownField(
                          label: 'Job Category',
                          value: _selectedJobCategory?.name,
                          items: _jobCategories
                              .map((e) => e.name)
                              .toSet()
                              .toList(),
                          showError: false,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedJobCategory = _jobCategories
                                    .firstWhere((e) => e.name == val);
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _buildPhysicalReqMultiSelect(),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: CustomDatePickerField(
                          label: 'Start Date (optional)',
                          controller: _startDateController,
                          onDateSelected: (date) =>
                              setState(() => _startDate = date),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: CustomDatePickerField(
                          label: 'End Date (optional)',
                          controller: _endDateController,
                          onDateSelected: (date) =>
                              setState(() => _endDate = date),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Buttons Row
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              backgroundColor: const Color(0xFFE0E0E0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF47721),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: _isLoading ? null : _handleSave,
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Add Vacancy',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
    );
  }
}
