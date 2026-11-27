import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:provider/provider.dart';
import '../../providers/usuario_provider.dart';
import '../custom_alert_dialog.dart';

class DocumentSelectionModal extends StatefulWidget {
  final String userId;
  final String resourceId; // ID que va después de available-documents/

  const DocumentSelectionModal({
    super.key,
    required this.userId,
    required this.resourceId,
  });

  @override
  State<DocumentSelectionModal> createState() => _DocumentSelectionModalState();
}

class _DocumentSelectionModalState extends State<DocumentSelectionModal> {
  static const _baseEndpoint =
      'https://ovion-rest.azurewebsites.net/service/documents/users';

  late Future<Map<String, dynamic>> _documents;
  int _currentStep = 0;
  final List<String> _sections = [
    'cvs',
    'w4',
    'w9',
    'idSocial',
    'workPermit',
    'attachments',
    'certificates',
    'licences',
    'fitTests',
    'drugTests',
    'physicalExams',
    'otherTrainings',
  ];
  final Map<String, List<Map<String, dynamic>>> _selectedDocuments = {};

  @override
  void initState() {
    super.initState();
    _documents = fetchDocuments();
    for (final section in _sections) {
      _selectedDocuments[section] = [];
    }
  }

  Future<Map<String, dynamic>> fetchDocuments() async {
    final uri = Uri.parse(
      '$_baseEndpoint/${widget.userId}/available-documents/${widget.resourceId}',
    );
    final token =
        Provider.of<UsuarioProvider>(context, listen: false).usuario?.token ??
        '';
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${token.trim()}';
    }
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return {};
  }

  void _toggleSelection(String section, Map<String, dynamic> document) {
    setState(() {
      if (_selectedDocuments[section]!.any(
        (d) => d['documentId'] == document['documentId'],
      )) {
        _selectedDocuments[section]!.removeWhere(
          (d) => d['documentId'] == document['documentId'],
        );
      } else {
        _selectedDocuments[section]!.add(document);
      }
    });
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day} de ${['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'][date.month - 1]} de ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  void _continue() {
    if (_currentStep < _sections.length - 1) {
      setState(() {
        _currentStep += 1;
      });
    }
  }

  void _cancel() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
      });
    }
  }

  void _finish() {
    // Antiguo: devolver directamente la selección.
    // Nuevo: enviar selección al endpoint AddDocuments antes de cerrar.
    _submitSelectedDocuments();
  }

  Future<void> _submitSelectedDocuments() async {
    // Recolectar IDs únicos seleccionados
    final selectedIds = <String>{};
    _selectedDocuments.forEach((section, list) {
      for (final d in list) {
        final id = (d['documentId'] ?? d['documentId']?.toString())?.toString();
        if (id != null && id.isNotEmpty) selectedIds.add(id);
      }
    });

    if (selectedIds.isEmpty) {
      await showDialog(
        context: context,
        builder: (_) => const CustomAlertDialog(
          title: 'Attention',
          message: 'Select at least one document',
          icon: Icons.warning,
          iconColor: Colors.orange,
          okText: 'Accept',
        ),
      );
      if (mounted) {
        Navigator.pop(context, false); // cerrar modal
      }
      return;
    }

    final payload = {
      'jobApplicationId': widget.resourceId,
      'documents': selectedIds.toList(),
    };
    final uri = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Applicants/AddDocuments',
    );
    final token =
        Provider.of<UsuarioProvider>(context, listen: false).usuario?.token ??
        '';
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (token.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${token.trim()}';
    }

    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final response = await http
          .post(uri, headers: headers, body: jsonEncode(payload))
          .timeout(const Duration(seconds: 15));
      if (!mounted) return;
      Navigator.pop(context); // cerrar loading

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (!mounted) return;
        await showDialog<bool>(
          context: context,
          builder: (_) => const CustomAlertDialog(
            title: 'Documents sent',
            message: 'Documents sent correctly',
            icon: Icons.check_circle,
            iconColor: Colors.green,
            okText: 'Accept',
          ),
        );
        if (mounted) {
          Navigator.pop(context, true); // cerrar modal devolviendo éxito
        }
      } else {
        final detail = (response.body.isNotEmpty)
            ? response.body
            : 'Código ${response.statusCode}';
        debugPrint(
          'AddDocuments error: status=${response.statusCode} body=${response.body}',
        );
        if (!mounted) return;
        await showDialog<bool>(
          context: context,
          builder: (_) => CustomAlertDialog(
            title: 'Error sending',
            message: 'Could not send documents: $detail',
            icon: Icons.error,
            iconColor: Colors.red,
            okText: 'Accept',
          ),
        );
        if (mounted) {
          Navigator.pop(context, false); // cerrar modal devolviendo fallo
        }
      }
    } catch (e, st) {
      if (mounted) Navigator.pop(context); // cerrar loading
      debugPrint('AddDocuments exception: $e\n$st');
      if (!mounted) return;
      await showDialog<bool>(
        context: context,
        builder: (_) => CustomAlertDialog(
          title: 'Network error',
          message: 'Network error: $e',
          icon: Icons.wifi_off,
          iconColor: Colors.red,
          okText: 'Accept',
        ),
      );
      if (mounted) Navigator.pop(context, false); // cerrar modal
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        padding: const EdgeInsets.all(16.0),
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Select documents',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<Map<String, dynamic>>(
              future: _documents,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError ||
                    !snapshot.hasData ||
                    snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text('Documents could not be uploaded'),
                  );
                }

                final data = snapshot.data!;
                final section = _sections[_currentStep];
                final documents = data[section] ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section
                          .toUpperCase(), // Capitalize section name for display
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...documents.map((doc) {
                      final isSelected = _selectedDocuments[section]!.any(
                        (d) => d['documentId'] == doc['documentId'],
                      );
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Checkbox(
                              value: isSelected,
                              onChanged: (_) => _toggleSelection(section, doc),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doc['name'] ?? '',
                                    style: const TextStyle(fontSize: 14),
                                    maxLines: 2, // permite hasta 2 líneas
                                    overflow:
                                        TextOverflow.ellipsis, // agrega "..."
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Uploaded: ${_formatDate(doc['createAt'])}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              IconButton(
                                icon: const Icon(
                                  Icons.download,
                                  color: Colors.orange,
                                ),
                                onPressed: () {
                                  // Handle download action
                                },
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                    const SizedBox(height: 16),
                    if (_currentStep == _sections.length - 1)
                      TextField(
                        decoration: InputDecoration(
                          labelText: 'Upload document ($section)',
                          suffixIcon: const Icon(Icons.upload_file),
                          border: OutlineInputBorder(
                            borderSide: const BorderSide(color: Colors.orange),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (_currentStep > 0)
                  ElevatedButton(
                    onPressed: _cancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    child: const Text('Previous'),
                  ),
                const SizedBox(width: 8),
                if (_currentStep < _sections.length - 1)
                  ElevatedButton(
                    onPressed: _continue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: const Text('Next'),
                  ),
                if (_currentStep == _sections.length - 1)
                  ElevatedButton(
                    onPressed: _finish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                    ),
                    child: const Text('Finalize'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Example usage
void showDocumentModal(BuildContext context, String userId, String resourceId) {
  showDialog(
    context: context,
    builder: (context) =>
        DocumentSelectionModal(userId: userId, resourceId: resourceId),
  ).then((selectedDocs) {
    if (selectedDocs != null) {
      // print(selectedDocs);
    }
  });
}
