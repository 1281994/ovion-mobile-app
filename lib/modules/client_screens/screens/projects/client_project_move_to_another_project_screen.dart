import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/client_vacancy_employee_model.dart';
import '../../../../models/client_project_model.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../services/client_project_service.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import '../../../../widgets/custom_top_button.dart';
import '../vacancies/client_profile_vacancies_screen.dart';

class ClientProjectMoveToAnotherProjectScreen extends StatefulWidget {
  final String? vacancyId;
  final List<ClientVacancyEmployee>? employees;

  const ClientProjectMoveToAnotherProjectScreen({
    super.key,
    this.vacancyId,
    this.employees,
  });

  @override
  State<ClientProjectMoveToAnotherProjectScreen> createState() =>
      _ClientProjectMoveToAnotherProjectScreenState();
}

class _ClientProjectMoveToAnotherProjectScreenState
    extends State<ClientProjectMoveToAnotherProjectScreen> {
  bool _isLoading = true;
  List<ClientVacancyEmployee> _employees = [];
  List<ClientProject> _projects = [];

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;
    if (token == null) return;

    setState(() => _isLoading = true);

    try {
      final List<ClientVacancyEmployee> employees;
      if (widget.employees != null) {
        employees = widget.employees!;
      } else if (widget.vacancyId != null) {
        employees = await ClientVacancyService.getEmployeesGroup(
          token: token,
          vacancyId: widget.vacancyId!,
        );
      } else {
        employees = [];
      }

      final projectsResponse = await ClientProjectService.getProjects(
        token: token,
        pageNumber: 1,
        pageSize: 100,
      );

      if (mounted) {
        setState(() {
          _employees = employees;
          _projects = (projectsResponse?.data ?? [])
              .where((p) => p.status == 1)
              .toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }

  void _showMoveModal(ClientVacancyEmployee employee) {
    String? selectedProjectId;
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Dialog(
              backgroundColor: const Color(0xFF2C2C2C),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header: Title
                      const Text(
                        'Move to another project',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),

                      // Worker Name in Orange
                      Text(
                        '( ${employee.workerName} )',
                        style: const TextStyle(
                          color: Color(0xFFF47721),
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Reason Label & Field
                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Reason',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF47721)),
                        ),
                        child: TextField(
                          controller: reasonController,
                          maxLines: 4,
                          style: const TextStyle(color: Colors.white),
                          decoration: const InputDecoration(
                            hintText: 'Write a reason',
                            hintStyle: TextStyle(color: Colors.white38),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.all(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Project Label & Dropdown
                      Align(
                        alignment: Alignment.centerLeft,
                        child: const Text(
                          'Project',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFF47721)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedProjectId,
                            isExpanded: true,
                            dropdownColor: const Color(0xFF2C2C2C),
                            borderRadius: BorderRadius.circular(8),
                            menuMaxHeight:
                                300, // Limit height to avoid full screen
                            hint: const Text(
                              'Select a project',
                              style: TextStyle(color: Colors.white38),
                            ),
                            icon: const Icon(
                              Icons.keyboard_arrow_down,
                              color: Color(0xFFF47721),
                            ),
                            items: _projects.map((p) {
                              return DropdownMenuItem(
                                value: p.projectId,
                                child: Text(
                                  p.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              setModalState(() => selectedProjectId = val);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // Confirm Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF47721),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onPressed: () async {
                            if (selectedProjectId == null ||
                                reasonController.text.isEmpty) {
                              return;
                            }
                            Navigator.pop(dialogContext); // Close modal
                            await _handleMove(
                              employee,
                              selectedProjectId!,
                              reasonController.text,
                            );
                          },
                          child: const Text(
                            'Confirm',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Cancel Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[700],
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _handleMove(
    ClientVacancyEmployee employee,
    String newProjectId,
    String reason,
  ) async {
    setState(() => _isLoading = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token != null) {
      final error = await ClientProjectService.moveWorker(
        token: token,
        projectMemberId: employee.projectMemberId,
        newProjectId: newProjectId,
        changeReason: reason,
      );

      if (mounted) {
        setState(() => _isLoading = false);
        if (error == null) {
          await showDialog(
            context: context,
            builder: (ctx) => CustomAlertDialog(
              title: 'Success',
              message: 'Worker moved successfully.',
              icon: Icons.check_circle,
              iconColor: Colors.green,
              onOk: () {
                Navigator.pop(ctx); // Close alert
              },
            ),
          );
          // Refresh list
          _fetchData();
        } else {
          showDialog(
            context: context,
            builder: (ctx) => CustomAlertDialog(
              title: 'Error',
              message: error,
              icon: Icons.error,
              iconColor: Colors.red,
              onOk: () => Navigator.pop(ctx),
            ),
          );
        }
      }
    }
  }

  Widget _buildStarRating(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          Icons.star,
          color: index < rating
              ? const Color(0xFFFFC107)
              : Colors.grey, // Amber vs Grey
          size: 20,
        );
      }),
    );
  }

  Widget _buildInfoField(
    String label,
    String value, {
    bool isStatus = false,
    int statusCode = 0,
  }) {
    if (isStatus) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusCode == 1
                    ? const Color(0xFF2E7D32).withValues(alpha: 0.2)
                    : Colors.grey.withValues(alpha: 0.2), // Green tint vs Grey
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                statusCode == 1 ? 'Active' : 'Inactive',
                style: TextStyle(
                  color: statusCode == 1
                      ? const Color(0xFF2E7D32)
                      : Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            CustomTopButton(
              text: 'Employees in Vacancy',
              onTap: () => Navigator.pop(context),
              icon: Icons.arrow_back,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF47721),
                      ),
                    )
                  : _employees.isEmpty
                  ? const Center(
                      child: Text(
                        'No employees found.',
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _employees.length,
                      separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final employee = _employees[index];

                        final contractPeriod =
                            '${_formatDate(employee.contractStart)} - ${_formatDate(employee.contractEnd)}';

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Header: Name + View Button
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      employee.workerName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: employee.status == 1
                                          ? const Color(
                                              0xFF2E7D32,
                                            ).withValues(alpha: 0.2)
                                          : Colors.grey.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      employee.status == 1
                                          ? 'Active'
                                          : 'Inactive',
                                      style: TextStyle(
                                        color: employee.status == 1
                                            ? const Color(0xFF2E7D32)
                                            : Colors.grey,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const Divider(color: Colors.white24, height: 24),

                              // Content Fields
                              _buildInfoField('Role', employee.role),

                              // Contract Period
                              _buildInfoField(
                                'Contract Period',
                                contractPeriod,
                              ),

                              // Worked Hours
                              _buildInfoField(
                                'Worked Hours',
                                '${employee.workedHours.toStringAsFixed(2)} hrs',
                              ),

                              // Rating
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Rating',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 14,
                                      ),
                                    ),
                                    _buildStarRating(
                                      employee.feedback?.rating ?? 0,
                                    ),
                                  ],
                                ),
                              ),

                              // Review
                              _buildInfoField(
                                'Review',
                                employee.feedback?.comment ?? 'N/A',
                              ),

                              // Change Reason
                              _buildInfoField(
                                'Change reason',
                                employee.changeReason ?? 'N/A',
                              ),

                              const SizedBox(height: 16),

                              // Action Button
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF47721),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () => _showMoveModal(employee),
                                  child: const Text(
                                    'Move to another project',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDA6C21),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ClientProfileVacanciesScreen(
                                              userId: employee.userId,
                                              applicationId:
                                                  employee.applicationId,
                                              hireId: employee.hireId,
                                            ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'View',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
