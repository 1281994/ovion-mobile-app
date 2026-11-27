import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../../../../../providers/usuario_provider.dart';
import '../../../../../widgets/cards/documents_card.dart';
import '../../../../../widgets/custom_alert_dialog.dart';

const Map<String, int> kDocTypeMap = {
  'ATTACHMENTS': 3,
  'CERTIFICATES': 4,
  'LICENCES': 5,
  'FIT TEST': 6,
  'DRUG TEST': 7,
  'OTHERS TRAININGS': 8,
  'PHYSICAL EXAM': 9,
  'ID CARD': 10,
  'SOCIAL SECURITY CARD': 11,
  'WORK PERMIT': 12,
};

const int _maxFileBytes = 20 * 1024 * 1024;

class AttachmentsDocumentsScreen extends StatefulWidget {
  const AttachmentsDocumentsScreen({super.key});

  @override
  State<AttachmentsDocumentsScreen> createState() =>
      _AttachmentsDocumentsScreenState();
}

class _AttachmentsDocumentsScreenState
    extends State<AttachmentsDocumentsScreen> {
  // Helpers
  void _safeSetState(VoidCallback fn) {
    if (!mounted) return;
    setState(fn);
  }

  // Data
  List<Map<String, dynamic>> _documents = [];
  bool _loading = true;
  String? _error;

  // Picker / upload state
  final ImagePicker _imagePicker = ImagePicker();
  bool _isPicking = false;

  // UI selections
  final List<String> _docTypes = [
    'ATTACHMENTS',
    'CERTIFICATES',
    'LICENCES',
    'FIT TEST',
    'DRUG TEST',
    'OTHERS TRAININGS',
    'PHYSICAL EXAM',
    'ID CARD',
    'SOCIAL SECURITY CARD',
    'WORK PERMIT',
  ];
  String _selectedType = 'ATTACHMENTS';

  final List<String> _certificateTypes = ['Asbestos', 'Lead', 'Mold', 'Other'];
  String? _selectedCertificateType;

  final List<String> _trainingTypes = [
    'OSHA 10',
    'OSHA 30',
    'HAZWOPER',
    'Confined spaces',
    'Boom lift',
    'Scissor lift',
    'Forklift',
    'Cherry picker',
    'Other',
  ];
  String? _selectedTrainingType;

  // States (for LICENCES)
  List<String> _states = [];
  String? _selectedState;
  bool _loadingStates = false;
  final String _statesUrl =
      'https://ovion-rest.azurewebsites.net/api/Platform/GetStates';

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  Future<void> _fetchStates() async {
    if (_states.isNotEmpty) return;
    _safeSetState(() => _loadingStates = true);
    try {
      final usuarioProvider = Provider.of<UsuarioProvider>(
        context,
        listen: false,
      );
      final token = usuarioProvider.usuario?.token ?? '';
      final uri = Uri.parse(_statesUrl);
      final headers = <String, String>{'Content-Type': 'application/json'};
      if (token.trim().isNotEmpty) {
        headers['Authorization'] = 'Bearer ${token.trim()}';
      }

      final resp = await http
          .get(uri, headers: headers)
          .timeout(const Duration(seconds: 15));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final List<String> loaded = [];
        if (data is List) {
          for (final e in data) {
            if (e is String) {
              loaded.add(e);
            } else if (e is Map && (e['name'] != null || e['state'] != null)) {
              loaded.add((e['name'] ?? e['state']).toString());
            }
          }
        }
        _safeSetState(() => _states = loaded);
      } else {
        debugPrint(
          'fetchStates error status=${resp.statusCode} body=${resp.body}',
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading states: ${resp.statusCode}')),
          );
        }
      }
    } catch (e) {
      debugPrint('fetchStates exception: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Network error loading states')),
        );
      }
    } finally {
      _safeSetState(() => _loadingStates = false);
    }
  }

  Future<void> _fetchDocuments() async {
    _safeSetState(() {
      _loading = true;
      _error = null;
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
          if (token.trim().isNotEmpty) 'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final List docsRaw = json.decode(response.body);
        final docs = docsRaw
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
        _safeSetState(() {
          _documents = docs;
          _loading = false;
        });
      } else {
        _safeSetState(() {
          _error = 'Error loading documents: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      _safeSetState(() {
        _error = 'Error loading documents';
        _loading = false;
      });
    }
  }

  bool _isAttachmentDoc(Map<String, dynamic> doc) {
    final type = (doc['type'] ?? '').toString().toUpperCase();
    final name = (doc['name'] ?? '').toString().toLowerCase();
    if (type == 'W4' || type == 'W9' || type == 'CV') return false;
    if (name.endsWith('.png') ||
        name.endsWith('.jpg') ||
        name.endsWith('.jpeg')) {
      return false;
    }
    return true;
  }

  void _addLocalDocument(String name) {
    final newDoc = {
      'documentId': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name,
      'type': _selectedType,
      if (_selectedType == 'LICENCES' && _selectedState != null)
        'state': _selectedState,
      if (_selectedType == 'CERTIFICATES' && _selectedCertificateType != null)
        'certificateType': _selectedCertificateType,
      if (_selectedType == 'OTHERS TRAININGS' && _selectedTrainingType != null)
        'trainingType': _selectedTrainingType,
      'createAt': DateTime.now().toIso8601String(),
    };
    _safeSetState(() => _documents.insert(0, newDoc));
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Document added: $name')));
    }
  }

  Future<Map<String, dynamic>> _uploadAttachments(
    List<File> files, {
    required int docType,
    String? subType,
  }) async {
    try {
      final usuarioProvider = Provider.of<UsuarioProvider>(
        context,
        listen: false,
      );
      final userId = usuarioProvider.usuario?.id ?? '';
      final token = usuarioProvider.usuario?.token ?? '';

      final base =
          'https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users';
      Uri uri = Uri.parse('$base/$userId/register/attachments');
      final query = <String, String>{};
      if (docType != 0) query['docType'] = docType.toString();
      if (subType != null && subType.isNotEmpty) query['subType'] = subType;
      uri = uri.replace(queryParameters: query);

      if (userId.isEmpty || token.isEmpty) {
        return {'success': false, 'message': 'Usuario no autenticado'};
      }

      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer ${token.trim()}';
      request.headers['Content-Type'] = 'multipart/form-data';

      for (final file in files) {
        final ext = path.extension(file.path).toLowerCase();
        String filename = path.basename(file.path);
        if (filename.contains('image_cropper')) {
          final now = DateTime.now().millisecondsSinceEpoch;
          filename = 'attachment_$now$ext';
        }

        MediaType? contentType;
        if (ext == '.pdf') {
          contentType = MediaType('application', 'pdf');
        } else if (ext == '.docx') {
          contentType = MediaType(
            'application',
            'vnd.openxmlformats-officedocument.wordprocessingml.document',
          );
        } else if (ext == '.png') {
          contentType = MediaType('image', 'png');
        } else if (ext == '.jpg' || ext == '.jpeg') {
          contentType = MediaType('image', 'jpeg');
        }

        final bytes = await file.readAsBytes();

        if (bytes.length > _maxFileBytes) {
          final maxMb = (_maxFileBytes / (1024 * 1024)).toStringAsFixed(0);
          return {
            'success': false,
            'message': 'File too large. Max $maxMb MB.',
          };
        }

        request.files.add(
          await http.MultipartFile.fromPath(
            'files',
            file.path,
            contentType: contentType,
          ),
        );
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        await _fetchDocuments();
        return {'success': true, 'message': 'File(s) uploaded successfully.'};
      } else {
        String detail = 'Code ${response.statusCode}';
        try {
          final bodyJson = jsonDecode(response.body);
          detail =
              bodyJson['description'] ??
              bodyJson['message'] ??
              bodyJson['error'] ??
              response.body;
        } catch (_) {
          detail = response.body.isNotEmpty ? response.body : detail;
        }
        return {'success': false, 'message': 'Error uploading: $detail'};
      }
    } catch (e, st) {
      debugPrint('uploadAttachments exception: $e\n$st');
      final msg = e is SocketException
          ? 'Network error while uploading files'
          : 'Internal error while uploading files';
      return {'success': false, 'message': msg};
    }
  }

  Future<void> _pickFile() async {
    if (_isPicking) return;
    _isPicking = true;
    try {
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx'],
      );
      if (res == null) return;
      if (!mounted) return;
      final picked = res.files.single;
      if (picked.path == null) return;

      final file = File(picked.path!);
      final ext = path.extension(file.path).toLowerCase();
      if (!(ext == '.pdf' || ext == '.docx')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only PDF or DOCX files are allowed')),
        );
        return;
      }

      final docType = kDocTypeMap[_selectedType] ?? 3;
      String? subType;
      if (_selectedType == 'CERTIFICATES' && _selectedCertificateType != null) {
        subType = _selectedCertificateType!.toLowerCase();
      }
      if (_selectedType == 'OTHERS TRAININGS' &&
          _selectedTrainingType != null) {
        subType = _selectedTrainingType!.toLowerCase();
      }
      if (_selectedType == 'LICENCES' && _selectedState != null) {
        subType = _selectedState!.toLowerCase();
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      final result = await _uploadAttachments(
        [file],
        docType: docType,
        subType: subType,
      );
      if (mounted) Navigator.of(context).pop();

      final success = result['success'] as bool? ?? false;
      final message =
          result['message'] as String? ??
          (success ? 'Success' : 'Unknown error');

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => CustomAlertDialog(
          title: success ? 'Successful upload' : 'Error uploading',
          message: message,
          icon: success ? Icons.check_circle : Icons.error,
          iconColor: success ? Colors.green : Colors.red,
          showCancel: false,
          okText: 'Accept',
        ),
      );

      if (success && mounted) _addLocalDocument(path.basename(file.path));
    } catch (e) {
      debugPrint('pickFile error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error when selecting file')),
        );
      }
    } finally {
      _isPicking = false;
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking) return;
    _isPicking = true;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;

      final cropped = await ImageCropper().cropImage(
        sourcePath: picked.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop image',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
          ),
          IOSUiSettings(title: 'Crop image'),
        ],
        compressQuality: 90,
      );
      if (cropped == null) return;

      final bytes = await File(cropped.path).readAsBytes();
      String ext = path.extension(cropped.path).toLowerCase();
      if (ext == '.jpeg') ext = '.jpg';
      if (!(ext == '.jpg' || ext == '.png')) ext = '.jpg';

      final tmpDir = await getTemporaryDirectory();
      final fileName =
          'attachment_${DateTime.now().millisecondsSinceEpoch}$ext';
      final safeFile = File('${tmpDir.path}/$fileName');
      await safeFile.writeAsBytes(bytes, flush: true);

      if (!mounted) return;

      final docType = kDocTypeMap[_selectedType] ?? 3;
      String? subType;
      if (_selectedType == 'ATTACHMENTS') {
        subType = 'cv';
      } else if (_selectedType == 'CERTIFICATES' &&
          _selectedCertificateType != null) {
        subType = _selectedCertificateType!.toLowerCase();
      }

      if (bytes.length > _maxFileBytes) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image too large. Max 20 MB.')),
          );
        }
        return;
      }

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      final result = await _uploadAttachments(
        [safeFile],
        docType: docType,
        subType: subType,
      );
      if (mounted) Navigator.of(context).pop();

      final success = result['success'] as bool? ?? false;
      final message =
          result['message'] as String? ??
          (success ? 'Success' : 'Unknown error');

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => CustomAlertDialog(
          title: success ? 'Successful upload' : 'Error uploading',
          message: message,
          icon: success ? Icons.check_circle : Icons.error,
          iconColor: success ? Colors.green : Colors.red,
          showCancel: false,
          okText: 'Accept',
        ),
      );

      if (success && mounted) _addLocalDocument(fileName);
    } catch (e) {
      debugPrint('pickImage error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error when selecting image')),
        );
      }
    } finally {
      _isPicking = false;
    }
  }

  Future<void> _pickImageSource() async {
    if (_isPicking) return;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Select from gallery'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );
    final userId = usuarioProvider.usuario?.id ?? '';

    const bgColor = Color(0xFF2C252F);
    final borderColor = Colors.grey.shade700;
    final dropdownDecoration = InputDecoration(
      filled: true,
      fillColor: bgColor,
      labelStyle: const TextStyle(color: Colors.white),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: borderColor, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );

    final filteredDocs = _documents.where(_isAttachmentDoc).toList();

    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: DropdownButtonFormField<String>(
            key: ValueKey(_selectedType),
            initialValue: _selectedType,
            isExpanded: true,
            style: const TextStyle(color: Colors.white),
            dropdownColor: bgColor,
            iconEnabledColor: Colors.white,
            decoration: dropdownDecoration.copyWith(
              labelText: 'Select document type',
            ),
            items: _docTypes
                .map(
                  (t) => DropdownMenuItem(
                    value: t,
                    child: Text(t, style: const TextStyle(color: Colors.white)),
                  ),
                )
                .toList(),
            onChanged: (v) async {
              if (v == null) return;
              _safeSetState(() {
                _selectedType = v;
                _selectedCertificateType = null;
                _selectedState = null;
              });
              if (v == 'LICENCES') {
                await _fetchStates();
              }
            },
          ),
        ),
        const SizedBox(height: 8),
        if (_selectedType == 'LICENCES')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: _loadingStates
                ? const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : (_states.isEmpty
                      ? Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'No states loaded',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            TextButton(
                              onPressed: _fetchStates,
                              child: const Text('Retry'),
                            ),
                          ],
                        )
                      : DropdownButtonFormField<String>(
                          key: ValueKey(_selectedState),
                          initialValue: _selectedState,
                          isExpanded: true,
                          style: const TextStyle(color: Colors.white),
                          dropdownColor: bgColor,
                          iconEnabledColor: Colors.white,
                          decoration: dropdownDecoration.copyWith(
                            labelText: 'State',
                          ),
                          items: _states
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(
                                    s,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (v) =>
                              _safeSetState(() => _selectedState = v),
                        )),
          ),
        if (_selectedType == 'CERTIFICATES')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButtonFormField<String>(
              key: ValueKey(_selectedCertificateType),
              initialValue: _selectedCertificateType,
              isExpanded: true,
              style: const TextStyle(color: Colors.white),
              dropdownColor: bgColor,
              iconEnabledColor: Colors.white,
              decoration: dropdownDecoration.copyWith(
                labelText: 'Select a certificate type',
              ),
              items: _certificateTypes
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(
                        c,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) =>
                  _safeSetState(() => _selectedCertificateType = v),
            ),
          ),
        if (_selectedType == 'OTHERS TRAININGS')
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButtonFormField<String>(
              key: ValueKey(_selectedTrainingType),
              initialValue: _selectedTrainingType,
              isExpanded: true,
              style: const TextStyle(color: Colors.white),
              dropdownColor: bgColor,
              iconEnabledColor: Colors.white,
              decoration: dropdownDecoration.copyWith(
                labelText: 'Select training type',
              ),
              items: _trainingTypes
                  .map(
                    (t) => DropdownMenuItem(
                      value: t,
                      child: Text(
                        t,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => _safeSetState(() => _selectedTrainingType = v),
            ),
          ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload file'),
                  onPressed: _isPicking ? null : _pickFile,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Photo / Gallery'),
                  onPressed: _isPicking ? null : _pickImageSource,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                  child: Text(
                    _error!,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : filteredDocs.isEmpty
              ? const Center(
                  child: Text(
                    'No attachments available',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: DocumentsCard(
                        document: doc,
                        userId: userId,
                        token: usuarioProvider.usuario?.token ?? '',
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
