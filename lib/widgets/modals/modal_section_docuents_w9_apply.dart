import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/usuario_provider.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../custom_alert_dialog.dart'; // <-- usar tu alerta personalizada

class DocumentSelectionModalCVW9 extends StatefulWidget {
  final String vacancyId;
  const DocumentSelectionModalCVW9({super.key, required this.vacancyId});

  @override
  State<DocumentSelectionModalCVW9> createState() =>
      _DocumentSelectionModalCVW9State();
}

class _DocumentSelectionModalCVW9State
    extends State<DocumentSelectionModalCVW9> {
  int _currentSection = 0;
  List<Map<String, dynamic>> _documents = [];
  bool _loadingDocuments = true;
  String? _errorDocuments;

  String? _selectedCvId;
  String? _selectedW9Id; // <- ahora seleccionamos W9

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  // Helpers para extraer campos
  String _docId(Map<String, dynamic> doc) {
    return (doc['documentId'] ?? doc['id'] ?? doc['documentID'] ?? '')
        .toString();
  }

  String _formId(Map<String, dynamic> doc) {
    return (doc['formId'] ?? doc['formID'] ?? '').toString();
  }

  String _docType(Map<String, dynamic> doc) {
    return (doc['type'] ?? doc['documentType'] ?? doc['category'] ?? '')
        .toString();
  }

  Future<void> _fetchDocuments() async {
    setState(() {
      _loadingDocuments = true;
      _errorDocuments = null;
    });
    try {
      final usuarioProvider = Provider.of<UsuarioProvider>(
        context,
        listen: false,
      );
      final userId = usuarioProvider.usuario?.id ?? '';
      final token = usuarioProvider.usuario?.token ?? '';

      final url = Uri.parse(
        'https://ovion-rest.azurewebsites.net/service/documents/users/$userId/list',
      );
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List docsRaw = json.decode(response.body);
        final docs = docsRaw
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
        setState(() {
          _documents = docs;
          _loadingDocuments = false;
        });

        // Traza de tipos disponibles
        final types = <String>{};
        for (final d in docs) {
          types.add(_docType(d));
        }
        debugPrint('Tipos detectados en documentos: ${types.toList()}');
      } else {
        setState(() {
          _errorDocuments = 'Error uploading documents: ${response.statusCode}';
          _loadingDocuments = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorDocuments = 'Error uploading documents';
        _loadingDocuments = false;
      });
    }
  }

  Widget _buildSection({
    required String type, // 'CV' o 'W9'
    required String title,
    required String? selectedId,
    required Function(String) onSelect,
  }) {
    if (_loadingDocuments) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorDocuments != null) {
      return Center(
        child: Text(
          _errorDocuments!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    // Filtra por tipo exacto
    final filteredDocs = _documents
        .where((doc) => _docType(doc).toUpperCase() == type.toUpperCase())
        .toList();

    return SizedBox(
      height: 400,
      child: filteredDocs.isEmpty
          ? Center(child: Text('No documents $title available'))
          : ListView.builder(
              itemCount: filteredDocs.length,
              itemBuilder: (context, index) {
                final doc = filteredDocs[index];

                // Para CV usamos documentId; para W9 priorizamos formId, si no hay usamos documentId
                final candidateId = type.toUpperCase() == 'CV'
                    ? _docId(doc)
                    : (_formId(doc).isNotEmpty ? _formId(doc) : _docId(doc));

                final isSelected = selectedId == candidateId;

                return GestureDetector(
                  onTap: () {
                    debugPrint(
                      'Seleccionado $type -> id=$candidateId (docId=${_docId(doc)}, formId=${_formId(doc)})',
                    );
                    onSelect(candidateId);
                  },
                  child: Card(
                    color: isSelected ? Colors.orange[100] : Colors.white,
                    child: ListTile(
                      title: Text(doc['name']?.toString() ?? ''),
                      subtitle: Text(
                        'Type: ${_docType(doc)}\n'
                        'docId: ${_docId(doc)} • formId: ${_formId(doc)}\n'
                        'Uploaded: ${doc['createdAt'] ?? ''}',
                      ),
                      trailing: Checkbox(
                        value: isSelected,
                        onChanged: (val) =>
                            onSelect(val == true ? candidateId : ''),
                        activeColor: Colors.orange,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _applyVacancy() async {
    if (_selectedCvId == null || _selectedCvId!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a CV before continuing')),
      );
      return;
    }
    if (_selectedW9Id == null || _selectedW9Id!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a W9 before continuing')),
      );
      return;
    }

    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );
    final token = usuarioProvider.usuario?.token ?? '';

    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unauthorized. Please log in again.')),
      );
      return;
    }

    final body = {
      "vacancyId": widget.vacancyId,
      "cvId": _selectedCvId,
      "formId": _selectedW9Id,
    };

    final masked = token.length > 20
        ? '${token.substring(0, 10)}...${token.substring(token.length - 6)}'
        : token;
    final pretty = const JsonEncoder.withIndent('  ').convert(body);
    debugPrint('URL: https://ovion-rest.azurewebsites.net/api/Vacancies/Apply');
    debugPrint('Auth: Bearer ${token.isNotEmpty ? masked : '(vacío)'}');
    debugPrint(
      'Headers: {Content-Type: application/json-patch+json, Accept: */*}',
    );
    debugPrint('JSON a enviar:\n$pretty');

    final url = Uri.parse(
      'https://ovion-rest.azurewebsites.net/api/Vacancies/Apply',
    );
    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json-patch+json',
          'Accept': '*/*',
        },
        body: json.encode(body),
      );

      debugPrint('Status code: ${response.statusCode}');
      debugPrint('Respuesta: ${response.body}');
      if (!mounted) return;

      if (response.statusCode == 200 ||
          response.statusCode == 201 ||
          response.statusCode == 204) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => CustomAlertDialog(
            title: 'Successful application!',
            message: 'You have successfully applied for this position!',
            icon: Icons.check_circle,
            iconColor: Colors.green, // check verde
            buttonColor: const Color.fromARGB(255, 218, 108, 33),
            okText: 'Accept',
            showCancel: false,
            onOk: () {
              Navigator.pop(ctx); // cierra el diálogo
              Navigator.pop(context); // cierra el modal
            },
          ),
        );
      } else {
        // Mensaje de error genérico con tu alerta e ícono rojo con X
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => CustomAlertDialog(
            title: 'Error',
            message: ' I cannot apply for the vacancy.',
            icon: Icons.highlight_off, // círculo con X
            iconColor: Colors.red, // círculo e ícono en rojo
            buttonColor: const Color.fromARGB(255, 218, 108, 33),
            okText: 'Accept',
            showCancel: false,
            onOk: () => Navigator.pop(ctx),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      debugPrint('Connection error: $e');
      // También usa tu alerta en errores de conexión
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => CustomAlertDialog(
          title: 'Connection error',
          message: ' I cannot apply for the vacancy.',
          icon: Icons.highlight_off,
          iconColor: Colors.red,
          buttonColor: const Color.fromARGB(255, 218, 108, 33),
          okText: 'Accept',
          showCancel: false,
          onOk: () => Navigator.pop(ctx),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> sectionTitles = ['CV', 'W9']; // <- W9 en vez de W4
    final List<Widget> sectionContents = [
      _buildSection(
        type: 'CV',
        title: 'CV',
        selectedId: _selectedCvId,
        onSelect: (id) => setState(() => _selectedCvId = id),
      ),
      _buildSection(
        type: 'W9',
        title: 'W9',
        selectedId: _selectedW9Id,
        onSelect: (id) => setState(() => _selectedW9Id = id),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(16.0),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(sectionTitles.length, (index) {
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.insert_drive_file,
                  color: index == _currentSection ? Colors.orange : Colors.grey,
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Text(
            sectionTitles[_currentSection],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          sectionContents[_currentSection],
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: _currentSection == 0
                ? MainAxisAlignment.end
                : MainAxisAlignment.spaceBetween,
            children: [
              if (_currentSection > 0)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                  onPressed: () => setState(() => _currentSection--),
                  child: const Text('Former'),
                ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                onPressed: () {
                  if (_currentSection < sectionTitles.length - 1) {
                    setState(() => _currentSection++);
                  } else {
                    _applyVacancy();
                  }
                },
                child: Text(
                  _currentSection == sectionTitles.length - 1
                      ? 'Finalize'
                      : 'Next',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
