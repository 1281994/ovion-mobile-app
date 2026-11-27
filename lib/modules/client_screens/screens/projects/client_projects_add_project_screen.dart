import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:provider/provider.dart';

import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_project_service.dart';
import '../../../../services/client_supervisor_service.dart';
import '../../../../models/client_supervisor_model.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/modals/modal_desplegable.dart';

class ClientProjectsAddProjectScreen extends StatefulWidget {
  const ClientProjectsAddProjectScreen({super.key});

  @override
  State<ClientProjectsAddProjectScreen> createState() =>
      _ClientProjectsAddProjectScreenState();
}

class _ClientProjectsAddProjectScreenState
    extends State<ClientProjectsAddProjectScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  List<ClientSupervisor> _allSupervisors = [];
  final List<String> _selectedSupervisorIds = [];

  bool _isLoading = false;
  bool _isFetchingSupervisors = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchSupervisors();
    });
  }

  Future<void> _fetchSupervisors() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isFetchingSupervisors = false);
      return;
    }

    // Fetch all supervisors (page 1, large size)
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
        }
      });
    }
  }

  Future<void> _handleSave() async {
    if (_nameController.text.trim().length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project Name must be at least 10 characters'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;
    final enterpriseId = userProvider.usuario?.id;

    if (token == null || enterpriseId == null) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Authentication error')));
      return;
    }

    // Parse Dates
    String? startDateIso;
    String? endDateIso;

    try {
      // Input format dd/MM/yyyy -> ISO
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

    final payload = {
      // "enterpriseId": enterpriseId, // Removing as per user request to test API
      "name": _nameController.text,
      "description": _descriptionController.text,
      "startDate": startDateIso,
      "endDate": endDateIso,
      "supervisorsId": _selectedSupervisorIds,
    };

    final error = await ClientProjectService.createProject(
      token: token,
      body: payload,
    );

    if (mounted) {
      setState(() => _isLoading = false);
      if (error == null) {
        // Show success dialog
        await showDialog(
          context: context,
          builder: (ctx) => const CustomAlertDialog(
            title: 'Project Created',
            message: 'The project has been created successfully.',
            icon: Icons.check, // Using check icon
            iconColor: Colors.green,
            okText: 'OK',
          ),
        );
        if (mounted) {
          Navigator.pop(context, true); // Return true to refresh list
        }
      } else {
        String errorMessage = error;
        try {
          // Attempt to parse known error format
          final decoded = jsonDecode(error);
          if (decoded['error'] != null &&
              decoded['error']['description'] != null) {
            errorMessage = decoded['error']['description'];
          }
        } catch (_) {
          // If parsing fails, use the raw error or a default message
          if (error.contains('400')) {
            errorMessage = 'Bad Request. Please check your inputs.';
          } else if (error.contains('401') || error.contains('403')) {
            errorMessage = 'Permission Denied.';
          }
        }

        showDialog(
          context: context,
          builder: (ctx) => CustomAlertDialog(
            title: 'Error',
            message: errorMessage,
            icon: Icons.error_outline,
            iconColor: Colors.red,
            okText: 'OK',
          ),
        );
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
              backgroundColor: const Color(0xFF2A2C2F), // Requested dark color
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
                            ), // For unselected checkbox border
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
                                // Update parent state too to reflect in the input field text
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
    // Generate display text for supervisors
    String supervisorsText = '';
    if (_selectedSupervisorIds.isEmpty) {
      supervisorsText = ''; // Show hint
    } else {
      final selectedNames = _allSupervisors
          .where((s) => _selectedSupervisorIds.contains(s.userId))
          .map((s) => s.userName)
          .toList();
      supervisorsText = selectedNames.join(', ');
    }

    // Use SizedBox to control height or constrain formatted to bottom sheet
    // We can use DraggableScrollableSheet or just a Container with fixed height or wrap
    return ModalDesplegable(
      title: 'Create Project',
      child: Column(
        children: [
          // Scrollable Content
          Expanded(
            child: SingleChildScrollView(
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
                ],
              ),
            ),
          ),

          // Save Button Fixed at Bottom
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _handleSave,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF57C00), // Orange
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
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
                  : const Text(
                      'Save Project',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          // Add keyboard padding if needed
          SizedBox(
            height: MediaQuery.of(context).viewInsets.bottom > 0 ? 0 : 16,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DARK THEME HELPERS matching the IO design (Orange Border, Dark Fill)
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
            fillColor: const Color(
              0xFF2C252F,
            ), // Dark fill from typical inputs in this app or keep transparent as per image check
            // Image shows dark fill similar to background or slightly lighter. 0xFF2C252F is good.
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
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
