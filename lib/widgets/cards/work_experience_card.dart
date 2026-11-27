import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../../../../widgets/pdf_viewer_screen.dart';
import '../../../providers/usuario_provider.dart';
import '../../modules/aplicant_screens/work_experience/work_experience_worked_hours.dart';

class WorkerCard extends StatelessWidget {
  final String hireId;
  final String workerName;
  final String role;
  final String contractStart;
  final String contractEnd;
  final int duration;
  final String location;
  final String jobCategory;
  final String workAvailability;
  final Map<String, dynamic> enterprise;
  final Map<String, dynamic> project; // Agregar el objeto project
  final List<dynamic> supervisors;
  final List<dynamic> documents;

  const WorkerCard({
    super.key,
    required this.hireId,
    required this.workerName,
    required this.role,
    required this.contractStart,
    required this.contractEnd,
    required this.duration,
    required this.location,
    required this.jobCategory,
    required this.workAvailability,
    required this.enterprise,
    required this.project, // Requerir el objeto project
    required this.supervisors,
    required this.documents,
  });

  String _formatContractRange(String startIso, String endIso, int months) {
    String formatMonthYear(String iso) {
      if (iso.isEmpty) return '';
      try {
        final dt = DateTime.parse(iso);
        const monthsEs = [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        return '${monthsEs[dt.month - 1]} ${dt.year}';
      } catch (e) {
        return iso.split('T').first;
      }
    }

    final s = formatMonthYear(startIso);
    final e = formatMonthYear(endIso);
    final durLabel = months == 1 ? '1 Month' : '$months Months';

    if (s.isEmpty && e.isEmpty) return '';
    if (s.isEmpty) return '$e ($durLabel)';
    if (e.isEmpty) return '$s ($durLabel)';
    return '$s - $e ($durLabel)';
  }

  void _viewPdf(BuildContext context, String fileUrl, String fileName) {
    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );
    final token = usuarioProvider.usuario?.token ?? '';

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PdfViewerScreen(
          url: fileUrl,
          fileName: fileName,
          headers: {'Authorization': 'Bearer $token'},
        ),
      ),
    );
  }

  void _showDocumentViewer(BuildContext context, Map<String, dynamic> doc) {
    final fileUrl = (doc['url'] != null && doc['url'].toString().isNotEmpty)
        ? doc['url']
        : 'https://ovion-rest.azurewebsites.net/service/documents/users/${doc['userId']}/download/${doc['documentId']}';
    final fileName = doc['name'] ?? '';

    if (fileName.toLowerCase().endsWith('.pdf') || (doc['type'] == 2)) {
      _viewPdf(context, fileUrl, fileName);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only PDF files can be viewed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final contractInfo = _formatContractRange(
      contractStart,
      contractEnd,
      duration,
    );

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Timeline Line
        Positioned(
          left: 20,
          top: 0,
          bottom: -20, // Extend line for continuity
          child: Container(width: 1, color: Colors.white24),
        ),

        Container(
          margin: const EdgeInsets.fromLTRB(40, 0, 0, 24),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role.isNotEmpty ? role : 'No Role Info',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // User Name
              _buildIconRow(
                Icons.person_outline,
                workerName.isNotEmpty ? workerName : 'Unknown',
              ),
              const SizedBox(height: 8),

              // Date
              _buildIconRow(Icons.calendar_today_outlined, contractInfo),
              const SizedBox(height: 8),

              // Location & Category
              Row(
                children: [
                  Expanded(
                    child: _buildIconRow(Icons.location_on_outlined, location),
                  ),
                  const SizedBox(width: 8),
                  if (jobCategory.isNotEmpty) ...[
                    const Text('|', style: TextStyle(color: Colors.white24)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildIconRow(
                        Icons.local_offer_outlined,
                        jobCategory,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),

              // Availability Tag - Estilo naranja como la web
              if (workAvailability.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4E6), // Fondo naranja claro
                    borderRadius: BorderRadius.circular(20), // Más redondeado
                  ),
                  child: Text(
                    workAvailability,
                    style: const TextStyle(
                      color: Color(0xFFF47721), // Texto naranja
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

              const SizedBox(height: 16),

              // Company
              if (enterprise['name'] != null &&
                  enterprise['name'].toString().isNotEmpty)
                _buildIconRow(
                  Icons.business,
                  enterprise['name'],
                  isBold: true,
                  iconColor: Colors.white,
                ),

              const SizedBox(height: 8),

              // Supervisors
              Text(
                supervisors.isNotEmpty
                    ? 'Supervisors: ${supervisors[0]['supervisorName'] ?? ''}'
                    : 'Supervisors: No supervisors',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 8),
              Text(
                'Project: ${project['name'] ?? 'No Project'}', // Usar project.name
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),

              const SizedBox(height: 16),

              // Feedback Container
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF161616),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Feedback',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'No feedback available',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Worked Hours Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => WorkExperienceWorkedHoursScreen(
                          hireId: hireId,
                          workerName: workerName,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.access_time,
                    color: Colors.white,
                    size: 20,
                  ),
                  label: const Text(
                    'Worked Hours',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF47721),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                ),
              ),

              // Documents
              if (documents.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF2C252F,
                    ), // Muted purple/orange tint logic? Used 2C252F from old file
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFF47721).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: documents
                        .map(
                          (doc) => GestureDetector(
                            onTap: () => _showDocumentViewer(context, doc),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.description,
                                    size: 16,
                                    color: Color(0xFFF47721),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      doc['name'] ?? 'Document',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Timeline Node Icon
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFF47721),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(8),
            child: const Icon(
              Icons.work_outline,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIconRow(
    IconData icon,
    String text, {
    bool isBold = false,
    Color iconColor = Colors.white70,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: isBold ? Colors.white : Colors.white70,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}
