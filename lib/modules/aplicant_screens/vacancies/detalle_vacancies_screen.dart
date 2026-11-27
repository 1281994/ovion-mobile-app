import 'package:flutter/material.dart';
import '../../../../widgets/cards/vacante_card.dart';
import '../../../../services/vacancy_detail_service.dart';
import '../../../../widgets/modals/modal_section_docuents_w9_apply.dart';
import '../../../../widgets/modals/modal_section_docuents_w4_apply.dart'; // Importa el modal
import 'package:share_plus/share_plus.dart';

class DetalleVacanciesScreen extends StatefulWidget {
  final String vacancyId;
  const DetalleVacanciesScreen({super.key, required this.vacancyId});

  @override
  State<DetalleVacanciesScreen> createState() => _DetalleVacanciesScreenState();
}

class _DetalleVacanciesScreenState extends State<DetalleVacanciesScreen> {
  VacancyDetail? vacancyDetail;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final detail = await VacancyDetailService.getVacancyDetail(
        widget.vacancyId,
      );
      setState(() {
        vacancyDetail = detail;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = 'Error loading vacancy details';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        Navigator.pop(context);
      },
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        body: Stack(
          children: [
            Positioned(
              top: 60,
              left: 20,
              right: 20,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14.0,
                    horizontal: 18.0,
                  ),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 43, 38, 45),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: const [
                      Positioned(
                        left: 0,
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      Center(
                        child: Text(
                          'Detail vacancies',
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
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 190,
                left: 20,
                right: 20,
              ), // más separación entre título y Apply
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : error != null
                  ? Center(
                      child: Text(
                        error!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  218,
                                  108,
                                  33,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                final availability =
                                    (vacancyDetail?.workAvailability ?? '')
                                        .toLowerCase()
                                        .replaceAll('-', ' ')
                                        .trim();

                                final requiresW9 =
                                    availability == 'freelance' ||
                                    availability == 'contract';

                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.white,
                                  shape: const RoundedRectangleBorder(
                                    borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(24),
                                    ),
                                  ),
                                  builder: (context) => requiresW9
                                      ? DocumentSelectionModalCVW9(
                                          vacancyId: widget.vacancyId,
                                        )
                                      : DocumentSelectionModalCVW4(
                                          vacancyId: widget.vacancyId,
                                        ),
                                );
                              },
                              icon: const Icon(Icons.send, color: Colors.white),
                              label: const Text(
                                'Apply',
                                style: TextStyle(
                                  color: Color.fromARGB(255, 255, 255, 255),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(
                                  255,
                                  31,
                                  150,
                                  1,
                                ),
                                side: const BorderSide(
                                  color: Color.fromARGB(255, 31, 150, 1),
                                  width: 2,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                // ignore: deprecated_member_use
                                Share.share('https://ovionworks.com/home');
                              },
                              icon: const Icon(
                                Icons.share,
                                color: Color.fromARGB(255, 242, 244, 242),
                              ),
                              label: const Text(
                                'Share',
                                style: TextStyle(
                                  color: Color.fromARGB(255, 254, 254, 254),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          VacanteCard(
                            titulo: vacancyDetail?.vacancyTitle ?? '',
                            subtitulo: vacancyDetail?.enterprise ?? '',
                            ubicacion:
                                (vacancyDetail?.state != null &&
                                    vacancyDetail!.state.isNotEmpty)
                                ? '${vacancyDetail!.state}, ${vacancyDetail!.city}'
                                : vacancyDetail?.location ?? '',
                            tiempo: vacancyDetail?.workAvailability ?? '',
                            fechaPublicacion: vacancyDetail?.approvedAt != null
                                ? DateTime.tryParse(vacancyDetail!.approvedAt!)
                                : null,
                            margin: const EdgeInsets.symmetric(
                              horizontal: 0,
                              vertical: 8,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color.fromARGB(255, 255, 255, 255),
                                width: 2,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Description',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  vacancyDetail?.description ?? '',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Required Positions',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      vacancyDetail?.requiredPositions
                                              ?.toString() ??
                                          '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Availability',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      vacancyDetail?.workAvailability ?? '',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Physical Requirements',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child:
                                          (vacancyDetail
                                                      ?.physicalRequirements !=
                                                  null &&
                                              vacancyDetail!
                                                  .physicalRequirements!
                                                  .isNotEmpty)
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: vacancyDetail!
                                                  .physicalRequirements!
                                                  .map(
                                                    (e) => Text(
                                                      '- $e',
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 15,
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                            )
                                          : const Text(
                                              '',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 15,
                                              ),
                                            ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Description',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        vacancyDetail?.description ?? '',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
