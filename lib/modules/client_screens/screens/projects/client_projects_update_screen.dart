import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../../widgets/custom_dropdown_field.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_project_service.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../models/client_project_model.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/modals/modal_desplegable.dart';

class ClientProjectsUpdateScreen extends StatefulWidget {
  final ClientProject project;
  const ClientProjectsUpdateScreen({super.key, required this.project});

  @override
  State<ClientProjectsUpdateScreen> createState() =>
      _ClientProjectsUpdateScreenState();
}

class _ClientProjectsUpdateScreenState
    extends State<ClientProjectsUpdateScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  List<ClientSupervisor> _allSupervisors = [];
  final List<String> _selectedSupervisorIds = [];

  String? _selectedStatus;
  final List<String> _statusOptions = ['Active', 'Inactive', 'Deleted'];

  bool _isLoading = false;
  bool _isFetchingSupervisors = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSupervisors();
    });
  }

  void _initializeData() {
    _nameController.text = widget.project.name;
    _descriptionController.text = widget.project.description;

    if (widget.project.startDate != null &&
        widget.project.startDate!.isNotEmpty) {
      try {
        final d = DateTime.parse(widget.project.startDate!);
        _startDateController.text = DateFormat('dd/MM/yyyy').format(d);
      } catch (_) {}
    }

    if (widget.project.endDate != null && widget.project.endDate!.isNotEmpty) {
      try {
        final d = DateTime.parse(widget.project.endDate!);
        _endDateController.text = DateFormat('dd/MM/yyyy').format(d);
      } catch (_) {}
    }

    // Pre-select supervisors
    for (var s in widget.project.supervisors) {
      _selectedSupervisorIds.add(s.supervisorId);
    }

    // Map status
    if (widget.project.status == 1) {
      _selectedStatus = 'Active';
    } else if (widget.project.status == 2) {
      _selectedStatus = 'Inactive';
    } else if (widget.project.status == 3) {
      _selectedStatus = 'Deleted';
    } else {
      _selectedStatus = 'Active';
    }
  }

  Future<void> _fetchSupervisors() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isFetchingSupervisors = false);
      return;
    }

    final response = await ClientSupervisorService.getSupervisors(
      token: token,
      pageNumber: 1,
      pageSize: 100,
    );

    if (mounted) {
      setState(() {
        _isFetchingSupervisors = false;
        if (response != null) {
          _allSupervisors = response.data.where((s) => s.status == 1).toList();

          // Re-sync selected IDs in case local IDs are different or we need full objects
          // The project.supervisors might have different structure than ClientSupervisor list
          // But assuming IDs match.
        }
      });
    }
  }

  Future<void> _handleUpdate() async {
    if (_nameController.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project Name is too short')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    // Parse Dates
    String? startDateIso;
    String? endDateIso;

    try {
      if (_startDateController.text.isNotEmpty) {
        final parts = _startDateController.text.split('/');
        if (parts.length == 3) {
          final d = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          startDateIso = d.toIso8601String();
        }
      }
      if (_endDateController.text.isNotEmpty) {
        final parts = _endDateController.text.split('/');
        if (parts.length == 3) {
          final d = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
          endDateIso = d.toIso8601String();
        }
      }
    } catch (e) {
      // Proceed best effort
    }

    int statusInt = 1;
    if (_selectedStatus == 'Active') {
      statusInt = 1;
    } else if (_selectedStatus == 'Inactive') {
      statusInt = 2;
    } else if (_selectedStatus == 'Deleted') {
      statusInt = 3;
    }

    // Filter selected supervisors to ensure they exist in the fetched list
    // This prevents sending invalid/deleted supervisor IDs that cause 400 errors
    if (_allSupervisors.isNotEmpty) {
      final validIds = _allSupervisors.map((s) => s.userId).toSet();
      final initialCount = _selectedSupervisorIds.length;
      _selectedSupervisorIds.removeWhere((id) => !validIds.contains(id));

      if (_selectedSupervisorIds.length < initialCount) {}
    }

    // Payload for General Update
    final payload = {
      "projectId": widget.project.projectId,
      "name": _nameController.text,
      "description": _descriptionController.text,
      "startDate": startDateIso,
      "endDate": endDateIso,
      "supervisorsId": _selectedSupervisorIds,
      "status": statusInt,
    };

    // 1. Call Update
    final updateError = await ClientProjectService.updateProject(
      token: token,
      body: payload,
    );

    if (updateError != null) {
      if (mounted) {
        setState(() => _isLoading = false);

        // Check for specific restriction regarding vacancies (passed through from API if it happens during update)
        if ((updateError.contains('HasAssociatedVacancies') ||
                updateError.contains('vacancies')) &&
            statusInt == 3) {
          await showDialog(
            context: context,
            builder: (ctx) => CustomAlertDialog(
              title: 'Action Denied',
              message:
                  'This project cannot be deleted because it has associated vacancies. Please reassign or remove the vacancies first.',
              icon: Icons.warning_amber_rounded,
              iconColor: Colors.orange,
              okText: 'Understood',
              onOk: () => Navigator.pop(ctx),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Update Error: $updateError'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
      return;
    }

    // Success
    if (mounted) {
      setState(() => _isLoading = false);
      await showDialog(
        context: context,
        builder: (ctx) => CustomAlertDialog(
          title: 'Project Updated',
          message: 'The project has been updated successfully.',
          icon: Icons.check,
          iconColor: Colors.green,
          okText: 'OK',
          onOk: () {
            Navigator.pop(ctx); // Close Dialog
          },
        ),
      );
      // After dialog closes, return true to close modal
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  void _showSupervisorSelectionDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFF2A2C2F),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Colors.orange, width: 1),
              ),
              title: const Text(
                'Select Supervisors',
                style: TextStyle(color: Colors.white),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: _allSupervisors.isEmpty
                    ? const Text(
                        'No supervisors found.',
                        style: TextStyle(color: Colors.white70),
                      )
                    : ListView.builder(
                        shrinkWrap: true,
                        itemCount: _allSupervisors.length,
                        itemBuilder: (context, index) {
                          final s = _allSupervisors[index];
                          final isSelected = _selectedSupervisorIds.contains(
                            s.userId,
                          );
                          return Theme(
                            data: ThemeData(
                              unselectedWidgetColor: Colors.white70,
                            ),
                            child: CheckboxListTile(
                              title: Text(
                                s.userName,
                                style: const TextStyle(color: Colors.white),
                              ),
                              value: isSelected,
                              activeColor: Colors.orange,
                              checkColor: Colors.white,
                              side: const BorderSide(
                                color: Colors.white60,
                                width: 1.5,
                              ),
                              onChanged: (bool? value) {
                                setDialogState(() {
                                  if (value == true) {
                                    _selectedSupervisorIds.add(s.userId);
                                  } else {
                                    _selectedSupervisorIds.remove(s.userId);
                                  }
                                });
                                setState(() {});
                              },
                            ),
                          );
                        },
                      ),
              ),
              actions: [
                TextButton(
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String supervisorsText = '';
    if (_selectedSupervisorIds.isEmpty) {
      supervisorsText = '';
    } else {
      final selectedNames = _allSupervisors
          .where((s) => _selectedSupervisorIds.contains(s.userId))
          .map((s) => s.userName)
          .toList();

      // If we haven't fetched 'allSupervisors' yet but we have IDs from the project, we might display IDs or wait.
      // But initially _allSupervisors is empty.
      // We could map from existing widget.project.supervisors if list is empty?
      if (_allSupervisors.isEmpty && widget.project.supervisors.isNotEmpty) {
        // Fallback to currently known names
        final names = widget.project.supervisors
            .map((s) => s.supervisorName)
            .toList();
        supervisorsText = names.join(', ');
      } else {
        supervisorsText = selectedNames.join(', ');
      }
    }

    return ModalDesplegable(
      title: 'Update Project',
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DarkCustomTextField(
              label: 'Project Name',
              controller: _nameController,
              hintText: 'Enter the Project Name',
            ),
            const SizedBox(height: 16),
            _DarkCustomTextField(
              label: 'Description',
              controller: _descriptionController,
              hintText: 'Enter the Project Description',
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            CustomDropdownField(
              label: 'Status',
              value: _selectedStatus,
              items: _statusOptions,
              showError: false,
              onChanged: (val) {
                setState(() {
                  _selectedStatus = val;
                });
              },
            ),
            const SizedBox(height: 16),
            _DarkCustomDatePicker(
              label: 'Start Date (Optional)',
              controller: _startDateController,
            ),
            const SizedBox(height: 16),
            _DarkCustomDatePicker(
              label: 'End Date (Optional)',
              controller: _endDateController,
            ),
            const SizedBox(height: 16),
            _DarkMultiSelectField(
              label: 'Assigned Supervisors (Optional)',
              displayText: supervisorsText,
              onTap: _showSupervisorSelectionDialog,
              hintText: 'Assigned Supervisors (Optional)',
              isLoading: _isFetchingSupervisors,
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF47721),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Update Project',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.edit, size: 24),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Local Widgets (Copied from Add Screen for consistency)
// ---------------------------------------------------------------------------

class _DarkCustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  const _DarkCustomTextField({
    required this.label,
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
            filled: true,
            fillColor: const Color(0xFF2C252F),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

class _DarkMultiSelectField extends StatelessWidget {
  final String label;
  final String displayText;
  final VoidCallback onTap;
  final String hintText;
  final bool isLoading;

  const _DarkMultiSelectField({
    required this.label,
    required this.displayText,
    required this.onTap,
    required this.hintText,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF2C252F),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayText.isEmpty ? hintText : displayText,
                    style: TextStyle(
                      color: displayText.isEmpty
                          ? Colors.white.withValues(alpha: 0.3)
                          : Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isLoading)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.orange,
                    ),
                  )
                else
                  const Icon(Icons.arrow_drop_down, color: Colors.white),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _DarkCustomDatePicker extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const _DarkCustomDatePicker({required this.label, required this.controller});

  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (controller.text.isNotEmpty) {
      try {
        final parts = controller.text.split('/');
        if (parts.length == 3) {
          initialDate = DateTime(
            int.parse(parts[2]),
            int.parse(parts[1]),
            int.parse(parts[0]),
          );
        }
      } catch (_) {}
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.orange,
              onPrimary: Colors.white,
              surface: Color(0xFF2C252F),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF161616),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      controller.text =
          "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: AbsorbPointer(
            child: TextField(
              controller: controller,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'dd/mm/aaaa',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                ),
                filled: true,
                fillColor: const Color(0xFF2C252F),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                suffixIcon: const Icon(
                  Icons.calendar_today,
                  color: Colors.white,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.orange, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Colors.orange,
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
