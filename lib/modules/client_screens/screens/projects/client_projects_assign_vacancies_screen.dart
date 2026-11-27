import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../providers/usuario_provider.dart';
import '../../../../services/client_vacancy_service.dart';
import '../../../../models/client_vacancy_model.dart';
import '../../../../widgets/modals/modal_desplegable.dart';
import '../../../../widgets/cards/folder_card.dart';
import '../../../../widgets/custom_alert_dialog.dart';
import 'package:marquee/marquee.dart';
class ClientAssignVacanciesScreen extends StatefulWidget {
  final String projectId;
  const ClientAssignVacanciesScreen({super.key, required this.projectId});

  @override
  State<ClientAssignVacanciesScreen> createState() => _ClientAssignVacanciesScreenState();
}

class _ClientAssignVacanciesScreenState extends State<ClientAssignVacanciesScreen> {
  List<ClientVacancy> _vacancies = [];
  final List<String> _selectedVacancyIds = [];
  bool _isLoading = true;
  bool _isAssigning = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchVacancies();
    });
  }

  Future<void> _fetchVacancies() async {
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) {
      setState(() => _isLoading = false);
      return;
    }

    final result = await ClientVacancyService.getVacanciesArray(token);
    
    if (mounted) {
      setState(() {
        _vacancies = result;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleAssign() async {
    if (_selectedVacancyIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select at least one vacancy')));
        return;
    }

    setState(() => _isAssigning = true);
    final userProvider = Provider.of<UsuarioProvider>(context, listen: false);
    final token = userProvider.usuario?.token;

    if (token == null) return;

    final error = await ClientVacancyService.assignVacancies(
        token: token, 
        projectId: widget.projectId, 
        vacancyIds: _selectedVacancyIds
    );

    if (mounted) {
        setState(() => _isAssigning = false);
        if (error == null) {
             await showDialog(
               context: context,
               builder: (ctx) => const CustomAlertDialog(
                 title: 'Success',
                 message: 'Vacancies assigned successfully!',
                 icon: Icons.check_circle,
                 iconColor: Colors.green,
                 okText: 'OK',
               )
             );
             if (mounted) Navigator.pop(context);
        } else {
            showDialog(
               context: context,
               builder: (ctx) => CustomAlertDialog(
                 title: 'Error',
                 message: error,
                 icon: Icons.error,
                 iconColor: Colors.red,
                 okText: 'OK',
               )
             );
        }
    }
  }

  String _formatDate(String dateStr) {
    if (dateStr.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd/MM/yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalDesplegable(
      title: 'Assign Vacancies',
      child: Column(
        children: [
            Expanded(
                child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                  : _vacancies.isEmpty
                      ? const Center(
                          child: Text(
                            'No vacancies found',
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _vacancies.length,
                          itemBuilder: (context, index) {
                            final vacancy = _vacancies[index];
                            final isSelected = _selectedVacancyIds.contains(vacancy.vacancyId);
                            
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12.0),
                              child: GestureDetector(
                                onTap: () {
                                    setState(() {
                                        if (isSelected) {
                                            _selectedVacancyIds.remove(vacancy.vacancyId);
                                        } else {
                                            _selectedVacancyIds.add(vacancy.vacancyId);
                                        }
                                    });
                                },
                                child: Stack(
                                  children: [
                                     FolderCard(
                                        height: 180, 
                                        width: double.infinity,
                                        content: Padding(
                                            padding: const EdgeInsets.fromLTRB(16, 0, 50, 16), // Reduced top padding to 0
                                            child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                    SizedBox(
                                                        height: 24, 
                                                        child: Marquee(
                                                            text: vacancy.vacancyTitle,
                                                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                                            scrollAxis: Axis.horizontal,
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            blankSpace: 20.0,
                                                            velocity: 30.0,
                                                            pauseAfterRound: const Duration(seconds: 2),
                                                            startPadding: 0.0,
                                                            accelerationDuration: const Duration(seconds: 1),
                                                            accelerationCurve: Curves.linear,
                                                            decelerationDuration: const Duration(milliseconds: 500),
                                                            decelerationCurve: Curves.easeOut,
                                                        ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                        children: [
                                                          const Icon(Icons.location_on, size: 16, color: Colors.orange),
                                                          const SizedBox(width: 8),
                                                          Expanded(
                                                            child: SizedBox(
                                                                 height: 20, 
                                                                 child: Marquee(
                                                                    text: '${vacancy.location}, ${vacancy.state}',
                                                                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                                                                    scrollAxis: Axis.horizontal,
                                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                                    blankSpace: 20.0,
                                                                    velocity: 30.0,
                                                                    pauseAfterRound: const Duration(seconds: 2),
                                                                    startPadding: 0.0,
                                                                    accelerationDuration: const Duration(seconds: 1),
                                                                    accelerationCurve: Curves.linear,
                                                                    decelerationDuration: const Duration(milliseconds: 500),
                                                                    decelerationCurve: Curves.easeOut,
                                                                 ),
                                                            ),
                                                          ),
                                                        ],
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                        children: [
                                                          const Icon(Icons.calendar_today, size: 16, color: Colors.orange),
                                                          const SizedBox(width: 8),
                                                          Expanded(
                                                              child: Text(
                                                                '${_formatDate(vacancy.startDate)} - ${_formatDate(vacancy.endDate)}',
                                                                style: const TextStyle(color: Colors.white70, fontSize: 13),
                                                              ),
                                                          ),
                                                        ],
                                                    ),
                                                ],
                                            ),
                                        ),
                                        onTap: () {
                                            setState(() {
                                                if (isSelected) {
                                                    _selectedVacancyIds.remove(vacancy.vacancyId);
                                                } else {
                                                    _selectedVacancyIds.add(vacancy.vacancyId);
                                                }
                                            });
                                        },
                                     ),
                                     // Checkbox Positioned
                                     Positioned(
                                         top: 25,
                                         right: 20,
                                         child: Transform.scale(
                                             scale: 1.2,
                                             child: Checkbox(
                                                 value: isSelected,
                                                 activeColor: const Color(0xFFF47721),
                                                 side: const BorderSide(color: Colors.white, width: 2),
                                                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                                 onChanged: (val) {
                                                     setState(() {
                                                         if (val == true) {
                                                             _selectedVacancyIds.add(vacancy.vacancyId);
                                                         } else {
                                                             _selectedVacancyIds.remove(vacancy.vacancyId);
                                                         }
                                                     });
                                                 },
                                             ),
                                         ),
                                     ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
            // Bottom Action Button
            Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 16),
                child: SizedBox(
                   width: double.infinity,
                   height: 50,
                   child: ElevatedButton(
                       onPressed: _isAssigning ? null : _handleAssign,
                       style: ElevatedButton.styleFrom(
                           backgroundColor: const Color(0xFFF47721),
                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                       ),
                       child: _isAssigning 
                         ? const CircularProgressIndicator(color: Colors.white)
                         : const Text('Assign', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                   ),
                ),
            ),
        ],
      ),
    );
  }
}
