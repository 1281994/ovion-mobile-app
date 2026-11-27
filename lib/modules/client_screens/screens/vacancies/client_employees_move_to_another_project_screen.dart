import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../models/client_vacancy_employee_model.dart';

import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';

import '../../../../widgets/custom_top_button.dart';
import 'client_profile_vacancies_screen.dart';

class ClientEmployeesMoveToAnotherProjectScreen extends StatefulWidget {
  final String vacancyId;

  const ClientEmployeesMoveToAnotherProjectScreen({
    super.key,
    required this.vacancyId,
  });

  @override
  State<ClientEmployeesMoveToAnotherProjectScreen> createState() =>
      _ClientEmployeesMoveToAnotherProjectScreenState();
}

class _ClientEmployeesMoveToAnotherProjectScreenState
    extends State<ClientEmployeesMoveToAnotherProjectScreen> {
  bool _isLoading = true;
  List<ClientVacancyEmployee> _employees = [];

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
      final employees = await ClientVacancyService.getEmployeesGroup(
        token: token,
        vacancyId: widget.vacancyId,
      );

      if (mounted) {
        setState(() {
          _employees = employees;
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

                              // Status
                              _buildInfoField(
                                'Status',
                                '',
                                isStatus: true,
                                statusCode: employee.status,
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
