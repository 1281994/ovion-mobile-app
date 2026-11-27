import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../widgets/custom_main_button.dart';
import '../../../widgets/progress_bar_steps.dart';
import '../../../services/work_availability_service.dart';
import '../../../services/job_category_service.dart';
import '../../../services/physical_requirements_service.dart';
import '../../../providers/candidate_provider.dart';

class CustomPhysicalRequirementsDropdown extends StatefulWidget {
  final String? value;
  final Function(String) onChanged;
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
  String? _selected;
  List<PhysicalRequirement> _physicalRequirements = [];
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
        _physicalRequirements = data;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Error loading physical requirements';
        _loading = false;
      });
    }
  }

  void _select(String value) {
    setState(() {
      _selected = value;
      _expanded = false;
    });
    widget.onChanged(value);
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
                  ? const Color.fromARGB(255, 218, 108, 33)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.black, width: 2),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selected ?? 'Physical Requirements (Optional)',
                  style: TextStyle(
                    color: _expanded ? Colors.white : Colors.black,
                    fontSize: 16,
                  ),
                ),
                AnimatedRotation(
                  turns: _expanded ? 0.25 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black,
                  ),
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
              boxShadow: const [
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
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : Column(
                    children: _physicalRequirements
                        .map(
                          (option) => Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CheckboxListTile(
                              title: Text(
                                option.description,
                                style: const TextStyle(color: Colors.black),
                              ),
                              value: _selected == option.description,
                              onChanged: (_) => _select(option.description),
                              controlAffinity: ListTileControlAffinity.leading,
                              activeColor: const Color.fromARGB(
                                255,
                                218,
                                108,
                                33,
                              ),
                              checkColor: Colors.white,
                            ),
                          ),
                        )
                        .toList(),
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
  List<JobCategory> _jobCategories = [];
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
        _jobCategories = data;
        _loading = false;
      });
    } catch (_) {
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
                  ? const Color.fromARGB(255, 218, 108, 33)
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
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black,
                  ),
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
              boxShadow: const [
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
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : Column(
                    children: _jobCategories.asMap().entries.map((entry) {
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
                            style: const TextStyle(color: Colors.black),
                          ),
                          value: widget.selectedIndexes.contains(idx),
                          onChanged: (_) => _toggleSelection(idx),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: const Color.fromARGB(255, 218, 108, 33),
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
  List<WorkAvailability> _workAvailabilities = [];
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
        _workAvailabilities = data;
        _loading = false;
      });
    } catch (_) {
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
                  ? const Color.fromARGB(255, 218, 108, 33)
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
                  duration: const Duration(milliseconds: 200),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.black,
                  ),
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
              boxShadow: const [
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
                    child: Text(
                      _error!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  )
                : Column(
                    children: _workAvailabilities.asMap().entries.map((entry) {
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
                            style: const TextStyle(color: Colors.black),
                          ),
                          value: widget.selectedIndexes.contains(idx),
                          onChanged: (_) => _toggleSelection(idx),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: const Color.fromARGB(255, 218, 108, 33),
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

class CandidatoPage3 extends StatefulWidget {
  const CandidatoPage3({super.key});

  @override
  State<CandidatoPage3> createState() => _CandidatoPage3State();
}

class _CandidatoPage3State extends State<CandidatoPage3> {
  List<int> _selectedWorkAvailabilityIndexes = [];

  List<int> _selectedJobTypeIndexes = [];
  String? _physicalRequirements;
  int _physicalRequirementsIndex = 1;

  bool _loadingWorkAvailabilities = true;
  bool _loadingJobCategories = true;
  bool _loadingPhysicalRequirements = true;
  String? _workAvailabilityError;

  List<PhysicalRequirement> _physicalRequirementsList = [];

  @override
  void initState() {
    super.initState();
    _fetchWorkAvailabilities();
    _fetchJobCategories();
    _fetchPhysicalRequirements();
  }

  Future<void> _fetchWorkAvailabilities() async {
    setState(() => _loadingWorkAvailabilities = true);
    try {
      await WorkAvailabilityService.fetchWorkAvailabilities();
      setState(() {
        _loadingWorkAvailabilities = false;
      });
      // keep work availabilities in the dropdown widget (fetched there as well)
    } catch (_) {
      setState(() => _loadingWorkAvailabilities = false);
    }
  }

  Future<void> _fetchJobCategories() async {
    setState(() => _loadingJobCategories = true);
    try {
      await JobCategoryService.fetchJobCategories();
      setState(() {
        _loadingJobCategories = false;
      });
    } catch (_) {
      setState(() => _loadingJobCategories = false);
    }
  }

  Future<void> _fetchPhysicalRequirements() async {
    setState(() => _loadingPhysicalRequirements = true);
    try {
      final data =
          await PhysicalRequirementsService.fetchPhysicalRequirements();
      setState(() {
        _physicalRequirementsList = data;
        _loadingPhysicalRequirements = false;
      });
    } catch (_) {
      setState(() => _loadingPhysicalRequirements = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/candidato-page2',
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
                  onTap: () => Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/candidato-page2',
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
              const SizedBox(height: 90),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 32, 30, 31),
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
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const ProgressBarSteps(currentStep: 3),
                        const SizedBox(height: 32.0),
                        const Center(
                          child: Text(
                            'Enter your work details',
                            style: TextStyle(
                              fontSize: 24.0,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24.0),
                        _loadingWorkAvailabilities
                            ? const Center(child: CircularProgressIndicator())
                            : CustomWorkAvailabilityDropdown(
                                selectedIndexes:
                                    _selectedWorkAvailabilityIndexes,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedWorkAvailabilityIndexes = value;
                                    _workAvailabilityError = null;
                                  });
                                },
                              ),
                        if (_workAvailabilityError != null)
                          const Padding(
                            padding: EdgeInsets.only(
                              left: 8.0,
                              top: 4.0,
                              bottom: 4.0,
                            ),
                            child: Text(
                              'This field is required',
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          ),
                        const SizedBox(height: 16.0),
                        _loadingJobCategories
                            ? const Center(child: CircularProgressIndicator())
                            : CustomJobTypeDropdown(
                                selectedIndexes: _selectedJobTypeIndexes,
                                onChanged: (value) {
                                  setState(
                                    () => _selectedJobTypeIndexes = value,
                                  );
                                },
                              ),
                        const SizedBox(height: 16.0),
                        _loadingPhysicalRequirements
                            ? const Center(child: CircularProgressIndicator())
                            : CustomPhysicalRequirementsDropdown(
                                value: _physicalRequirements,
                                onChanged: (value) {
                                  setState(() {
                                    _physicalRequirements = value;
                                    if (value.isNotEmpty) {
                                      final idx = _physicalRequirementsList
                                          .indexWhere(
                                            (e) => e.description == value,
                                          );
                                      _physicalRequirementsIndex = idx >= 0
                                          ? idx + 1
                                          : 1;
                                    } else {
                                      _physicalRequirementsIndex = 1;
                                    }
                                  });
                                },
                              ),
                        const SizedBox(height: 32.0),
                        CustomMainButton(
                          text: 'Next',
                          onPressed: () {
                            if (_selectedWorkAvailabilityIndexes.isEmpty) {
                              setState(() {
                                _workAvailabilityError =
                                    'This field is required';
                              });
                              return;
                            }

                            final candidateProvider =
                                Provider.of<CandidateProvider>(
                                  context,
                                  listen: false,
                                );
                            candidateProvider.update(
                              workAvailabilityIndexes:
                                  _selectedWorkAvailabilityIndexes,
                              jobTypeOfInterestIndexes: _selectedJobTypeIndexes,
                              physicalRequirementsIndex:
                                  _physicalRequirementsIndex,
                            );

                            Navigator.pushReplacementNamed(
                              context,
                              '/terms_conditions_candidato',
                              arguments: {
                                'workAvailabilityIndexes':
                                    _selectedWorkAvailabilityIndexes,
                                'jobTypeIndexes': _selectedJobTypeIndexes,
                                'physicalRequirementsIndex':
                                    _physicalRequirementsIndex,
                              },
                            );
                          },
                        ),
                        const SizedBox(height: 16.0),
                        const Center(
                          child: Text.rich(
                            TextSpan(
                              text: "Company ",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.0,
                              ),
                              children: [
                                TextSpan(
                                  text: "Information",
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
