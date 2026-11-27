import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../models/client_project_model.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../models/client_vacancy_model.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_project_service.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../services/job_category_service.dart';
import '../../../../services/location_service.dart';
import '../../../../services/physical_requirements_service.dart';
import '../../../../services/work_availability_service.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/custom_date_picker_field.dart';
import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../widgets/custom_text_field.dart';
import '../../../../widgets/modals/modal_desplegable.dart';

class ClientVacanciesUpdateScreen extends StatefulWidget {
  final ClientVacancy vacancy;
  const ClientVacanciesUpdateScreen({super.key, required this.vacancy});

  @override
  State<ClientVacanciesUpdateScreen> createState() =>
      _ClientVacanciesUpdateScreenState();
}

class _ClientVacanciesUpdateScreenState
    extends State<ClientVacanciesUpdateScreen> {
  // ===================================
  // STATE VARIABLES
  // ===================================

  // Controllers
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

  // ===================================
  // LIFECYCLE
  // ===================================

  @override
  void initState() {
    super.initState();
    _initializeForm();
    _fetchData();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _positionsController.dispose();
    _descriptionController.dispose();
    _addressController.dispose();
    _zipCodeController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    super.dispose();
  }

  // ===================================
  // INITIALIZATION & DATA FETCHING
  // ===================================

  void _initializeForm() {
    final v = widget.vacancy;
    _titleController.text = v.vacancyTitle;
    _positionsController.text = v.requiredPositions.toString();
    _descriptionController.text = v.description;
    _addressController.text = v.location;
    _zipCodeController.text = v.zipCode;

    try {
      if (v.startDate.isNotEmpty) {
        _startDate = DateTime.parse(v.startDate);
        _startDateController.text = DateFormat(
          'yyyy-MM-dd',
        ).format(_startDate!);
      }
      if (v.endDate.isNotEmpty) {
        _endDate = DateTime.parse(v.endDate);
        _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
      }
    } catch (_) {}

    _selectedStateName = v.state.isNotEmpty ? v.state : null;
    _selectedCityName = v.city.isNotEmpty ? v.city : null;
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

      final projectResponse = await ClientProjectService.getProjects(
        token: token,
        pageNumber: 1,
        pageSize: 100,
      );
      // Filter active projects (Status 1)
      final projects = (projectResponse?.data ?? [])
          .where((p) => p.status == 1)
          .toList();

      final supervisorResponse = await ClientSupervisorService.getSupervisors(
        token: token,
        pageNumber: 1,
        pageSize: 100,
      );
      // Filter active supervisors (Status 1)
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

          // Set initial selections based on IDs/Names matching current vacancy
          if (widget.vacancy.workAvailability != null) {
            _selectedWorkAvailability = _workAvailabilities.firstWhere(
              (element) => element.id == widget.vacancy.workAvailability!.id,
              orElse: () => _workAvailabilities.first,
            );
          }
          if (widget.vacancy.jobCategory != null) {
            _selectedJobCategory = _jobCategories.firstWhere(
              (element) => element.id == widget.vacancy.jobCategory!.id,
              orElse: () => _jobCategories.first,
            );
          }
          if (widget.vacancy.project != null) {
            try {
              _selectedProject = _projectsList.firstWhere(
                (element) =>
                    element.projectId == widget.vacancy.project!.projectId,
              );
            } catch (_) {}
          }

          // Map supervisors
          _selectedSupervisors.clear();
          for (var s in widget.vacancy.supervisors) {
            try {
              // Try to find by ID
              final match = _supervisorsList.firstWhere(
                (sup) => sup.userId == s.supervisorId,
              );
              if (!_selectedSupervisors.contains(match)) {
                _selectedSupervisors.add(match);
              }
            } catch (_) {}
          }

          // Map Physical requirements
          for (var req in widget.vacancy.physicalRequirements) {
            try {
              final match = _physicalRequirementsList.firstWhere(
                (r) => r.id == req.id,
              );
              if (!_selectedPhysicalRequirements.contains(match)) {
                _selectedPhysicalRequirements.add(match);
              }
            } catch (_) {}
          }
        });

        // Fetch cities if state is selected
        if (_selectedStateName != null) {
          await _fetchCities(_selectedStateName!);
          // Ensure city is selected after fetch if it exists in list
          if (_citiesList.any((c) => c['name'] == widget.vacancy.city)) {
            setState(() => _selectedCityName = widget.vacancy.city);
          }
        }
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
          if (_selectedCityName != null &&
              !cities.any((c) => c['name'] == _selectedCityName)) {
            _selectedCityName = null;
          }
        });
      }
    } catch (e) {
      // Handle silently
    }
  }

  // ===================================
  // LOGIC & VALIDATION
  // ===================================

  bool _validate() {
    if (_titleController.text.isEmpty ||
        _positionsController.text.isEmpty ||
        _descriptionController.text.isEmpty ||
        _addressController.text.isEmpty ||
        _zipCodeController.text.isEmpty ||
        _selectedStateName == null ||
        _selectedCityName == null ||
        _selectedWorkAvailability == null ||
        _selectedJobCategory == null ||
        _startDate == null ||
        _endDate == null) {
      _showErrorDialog('Please fill all required fields.');
      return false;
    }

    if (_startDate != null && _endDate != null) {
      final start = DateTime(
        _startDate!.year,
        _startDate!.month,
        _startDate!.day,
      );
      final end = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);

      if (end.isBefore(start) || end.isAtSameMomentAs(start)) {
        _showErrorDialog('End Date must be strictly after Start Date.');
        return false;
      }
    }

    if (_selectedProject != null && _selectedSupervisors.isNotEmpty) {
      _showErrorDialog(
        'Please select ONLY a Project OR Supervisors, not both.',
      );
      return false;
    }

    return true;
  }

  Future<void> _handleSave() async {
    if (!_validate()) return;

    if (_selectedProject != null) {
      _selectedSupervisors.clear();
    }

    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token != null) {
      // Get State Code
      String stateCode = '';
      try {
        final s = _statesList.firstWhere((e) => e.name == _selectedStateName);
        stateCode = s.code;
      } catch (_) {}

      // Get City ID
      dynamic cityId;
      try {
        final c = _citiesList.firstWhere(
          (e) => e['name'].toString() == _selectedCityName,
        );
        cityId = c['id'];
        if (cityId is String) {
          final p = int.tryParse(cityId);
          if (p != null) cityId = p;
        }
      } catch (_) {}

      final Map<String, dynamic> payload = {
        "enterpriseId": "",
        "vacancyId": widget.vacancy.vacancyId,
        "vacancyTitle": _titleController.text.trim(),
        "location": _addressController.text.trim(),
        "description": _descriptionController.text.trim(),
        "requiredPositions": int.tryParse(_positionsController.text) ?? 0,
        "startDate": _startDate!.toIso8601String(),
        "endDate": _endDate!.toIso8601String(),
        "workAvailabilityId": _selectedWorkAvailability!.id,
        "jobCategoryId": _selectedJobCategory!.id,
        "state": stateCode,
        "city": cityId.toString(),
      };

      if (_zipCodeController.text.isNotEmpty) {
        payload["zipCode"] = _zipCodeController.text;
      } else {
        payload["zipCode"] = "";
      }

      if (_selectedPhysicalRequirements.isNotEmpty) {
        payload["physicalRequirements"] = _selectedPhysicalRequirements
            .map((e) => e.id)
            .toSet()
            .toList();
      } else {
        payload["physicalRequirements"] = [];
      }

      if (_selectedProject != null) {
        payload["projectId"] = _selectedProject!.projectId;
        payload["supervisorsId"] = null;
      } else {
        payload["projectId"] = null;
        if (_selectedSupervisors.isNotEmpty) {
          payload["supervisorsId"] = _selectedSupervisors
              .map((e) => e.userId)
              .toSet()
              .toList();
        } else {
          payload["supervisorsId"] = [];
        }
      }

      final error = await ClientVacancyService.updateVacancy(
        token: token,
        body: payload,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          showDialog(
            context: context,
            builder: (context) => CustomAlertDialog(
              title: 'Success',
              message: 'Vacancy updated successfully!',
              icon: Icons.check_circle_outline,
              iconColor: Colors.green,
              onOk: () {
                Navigator.pop(context);
                Navigator.pop(context, true);
              },
            ),
          );
        } else {
          _showErrorDialog(error);
        }
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ===================================
  // DIALOG HELPERS
  // ===================================

  void _showErrorDialog(String message) {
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

  void _showPhysicalReqSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2C252F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFF47721), width: 1),
              ),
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
                      activeColor: const Color(0xFFF47721),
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
                    style: TextStyle(color: Color(0xFFF47721)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showProjectSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2C252F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFF47721), width: 1),
              ),
              title: const Text(
                'Select Project',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _projectsList.length,
                  itemBuilder: (context, index) {
                    final proj = _projectsList[index];
                    final isSelected =
                        _selectedProject?.projectId == proj.projectId;
                    return ListTile(
                      title: Text(
                        proj.name,
                        style: const TextStyle(color: Colors.white),
                      ),
                      trailing: isSelected
                          ? const Icon(Icons.check, color: Color(0xFFF47721))
                          : null,
                      onTap: () {
                        setState(() {
                          _selectedProject = proj;
                          _selectedSupervisors.clear();
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedProject = null;
                    });
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: Color(0xFFF47721), width: 1),
              ),
              title: const Text(
                'Select Supervisors',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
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
                      activeColor: const Color(0xFFF47721),
                      checkColor: Colors.white,
                      onChanged: (val) {
                        // Logic in AddScreen allows standard selection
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
                    style: TextStyle(color: Color(0xFFF47721)),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ===================================
  // WIDGET HELPERS
  // ===================================

  Widget _buildNumericStepper() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Required Positions',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                  controller: _positionsController,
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
                      int val = int.tryParse(_positionsController.text) ?? 0;
                      _positionsController.text = (val + 1).toString();
                    },
                    child: const Icon(
                      Icons.arrow_drop_up,
                      color: Color(0xFFF47721),
                      size: 24,
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      int val = int.tryParse(_positionsController.text) ?? 0;
                      if (val > 1) {
                        _positionsController.text = (val - 1).toString();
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, top: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProjectSelect() {
    // Rule: Enable ONLY if originally had a project. Disable if it was Supervisor-only.
    final bool hasOriginalProject =
        widget.vacancy.project != null &&
        widget.vacancy.project!.projectId.isNotEmpty;
    final bool canAssignProject = hasOriginalProject;

    final text =
        _selectedProject?.name ??
        (canAssignProject ? 'Select Project' : 'Not allowed (Supervisor mode)');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              "Assign Project",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (!canAssignProject)
              const Padding(
                padding: EdgeInsets.only(left: 8),
                child: Text(
                  '(Cannot change)',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        IgnorePointer(
          ignoring: !canAssignProject,
          child: GestureDetector(
            onTap: _showProjectSelectionDialog,
            child: Opacity(
              opacity: canAssignProject ? 1.0 : 0.5,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C252F), // Keep dark background
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: canAssignProject
                        ? const Color(0xFFF47721)
                        : Colors.grey,
                    width: 1,
                  ),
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
                    if (canAssignProject)
                      const Icon(
                        Icons.arrow_drop_down,
                        color: Color(0xFFF47721),
                      )
                    else
                      const Icon(Icons.lock_outline, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSupervisorMultiSelect() {
    final count = _selectedSupervisors.length;
    final text = count > 0 ? '$count selected' : 'Select supervisors...';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Assigned Supervisors',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: _showSupervisorsSelectionDialog,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              color: const Color(0xFF2C252F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF47721), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: count > 0 ? Colors.white : Colors.white54,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFFF47721)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhysicalReqMultiSelect() {
    final count = _selectedPhysicalRequirements.length;
    final text = count > 0
        ? '$count selected'
        : 'Select physical requirements...';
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
              border: Border.all(color: const Color(0xFFF47721), width: 1),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      color: count > 0 ? Colors.white : Colors.white54,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Icon(Icons.arrow_drop_down, color: Color(0xFFF47721)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===================================
  // MAIN BUILD
  // ===================================

  @override
  Widget build(BuildContext context) {
    return ModalDesplegable(
      title: 'Update Vacancy',
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'Title',
              controller: _titleController,
              hintText: 'Enter vacancy title',
            ),
            const SizedBox(height: 16),

            _buildNumericStepper(),

            const SizedBox(height: 16),
            CustomTextField(
              label: 'Description',
              controller: _descriptionController,
              hintText: 'Enter description',
              maxLines: 4,
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Address',
              controller: _addressController,
              hintText: 'Enter address',
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: CustomDropdownField(
                    label: 'State',
                    value: _statesList.any((e) => e.name == _selectedStateName)
                        ? _selectedStateName
                        : null,
                    items: _statesList.map((e) => e.name).toSet().toList(),
                    showError: false,
                    onChanged: (val) {
                      setState(() {
                        _selectedStateName = val;
                        if (val != null) _fetchCities(val);
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomDropdownField(
                    label: 'City',
                    value:
                        _citiesList.any(
                          (e) => e['name'].toString() == _selectedCityName,
                        )
                        ? _selectedCityName
                        : null,
                    items: _citiesList
                        .map((e) => e['name'].toString())
                        .toSet()
                        .toList(),
                    showError: false,
                    onChanged: (val) {
                      setState(() => _selectedCityName = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            CustomTextField(
              label: 'Zip Code',
              controller: _zipCodeController,
              hintText: 'Enter zip code',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),

            _buildSectionTitle('Options (Choose one)'),

            _buildProjectSelect(),
            const SizedBox(height: 16),

            _buildSupervisorMultiSelect(),

            _buildSectionTitle('Additional Info'),

            Row(
              children: [
                Expanded(
                  child: CustomDropdownField(
                    label: 'Work Availability',
                    value:
                        _workAvailabilities.any(
                          (e) => e.name == _selectedWorkAvailability?.name,
                        )
                        ? _selectedWorkAvailability?.name
                        : null,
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
                const SizedBox(width: 12),
                Expanded(
                  child: CustomDropdownField(
                    label: 'Job Category',
                    value:
                        _jobCategories.any(
                          (e) => e.name == _selectedJobCategory?.name,
                        )
                        ? _selectedJobCategory?.name
                        : null,
                    items: _jobCategories.map((e) => e.name).toSet().toList(),
                    showError: false,
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedJobCategory = _jobCategories.firstWhere(
                            (e) => e.name == val,
                          );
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
                    onDateSelected: (date) {
                      setState(() {
                        _startDate = date;
                        if (_endDate != null &&
                            _endDate!.isBefore(_startDate!)) {
                          _endDate = null;
                          _endDateController.clear();
                        }
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomDatePickerField(
                    label: 'End Date (optional)',
                    controller: _endDateController,
                    onDateSelected: (date) {
                      setState(() {
                        _endDate = date;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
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
                          borderRadius: BorderRadius.circular(25),
                        ),
                      ),
                      onPressed: _isLoading ? null : _handleSave,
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
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
