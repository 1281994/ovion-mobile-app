import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../widgets/cards/documents_card.dart';
import '../../../../../providers/usuario_provider.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:image_cropper/image_cropper.dart';
import '../../../../../widgets/custom_alert_dialog.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';

class ResumesDocumentsScreen extends StatefulWidget {
  const ResumesDocumentsScreen({super.key});

  @override
  State<ResumesDocumentsScreen> createState() => _ResumesDocumentsScreenState();
}

class _ResumesDocumentsScreenState extends State<ResumesDocumentsScreen> {
  final ImagePicker _imagePicker = ImagePicker();
  bool _isUploading = false;
  List<Map<String, dynamic>> _documents = [];
  bool _loading = true;
  String? _error;

  Future<bool> _uploadFilesToServer(
    List<File> files, {
    Map<String, String>? extraFields,
    String endpointSuffix = '/register/attachments',
    String fileField = 'files', // default fallback
    Map<String, String>?
    forceMime, // mapa file.path -> mime type e.g. 'image/jpeg'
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
      final uri = Uri.parse('$base/$userId$endpointSuffix');

      final request = http.MultipartRequest('POST', uri);
      if (token.trim().isNotEmpty) {
        request.headers['Authorization'] = 'Bearer ${token.trim()}';
      }

      if (extraFields != null) {
        request.fields.addAll(extraFields);
      }

      for (final f in files) {
        // Nombre base y extensión segura
        final originalName = path.basename(f.path);
        var ext = path.extension(f.path).toLowerCase(); // e.g. .jpg, .png, .pdf
        String finalExt = ext;
        if (finalExt == '.jpeg') finalExt = '.jpg'; // normalize
        if (finalExt.isEmpty || originalName.contains('image_cropper')) {
          // si no hay extensión válida, forzar jpg
          finalExt = '.jpg';
        }
        String finalName =
            '${path.basenameWithoutExtension(originalName)}$finalExt';

        // Determinar contentType (prioridad a forceMime)
        MediaType? contentType;
        if (forceMime != null && forceMime.containsKey(f.path)) {
          final m = forceMime[f.path]!;
          final parts = m.split('/');
          if (parts.length == 2) {
            var subtype = parts[1];
            if (subtype == 'jpeg') subtype = 'jpg';
            contentType = MediaType(
              parts[0],
              subtype == 'jpg' ? 'jpeg' : subtype,
            );
            // ajustar extensión si es necesario
            if (!finalName.toLowerCase().endsWith(
              '.${subtype == 'jpg' ? 'jpg' : subtype}',
            )) {
              finalName =
                  '${path.basenameWithoutExtension(finalName)}.${subtype == 'jpg' ? 'jpg' : subtype}';
            }
          }
        } else {
          if (finalExt == '.pdf') {
            contentType = MediaType('application', 'pdf');
          } else if (finalExt == '.docx') {
            contentType = MediaType(
              'application',
              'vnd.openxmlformats-officedocument.wordprocessingml.document',
            );
          } else if (finalExt == '.png') {
            contentType = MediaType('image', 'png');
          } else if (finalExt == '.jpg') {
            contentType = MediaType('image', 'jpeg');
          }
        }

        // Leer bytes y adjuntar usando fromBytes para forzar filename + contentType
        final bytes = await File(f.path).readAsBytes();
        // debug: imprimir metadatos del archivo que vamos a enviar
        debugPrint(
          'Attaching file -> path: ${f.path} filename: $finalName size: ${bytes.length} contentType: ${contentType?.type}/${contentType?.subtype}',
        );
        if (contentType != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              fileField,
              bytes,
              filename: finalName,
              contentType: contentType,
            ),
          );
        } else {
          request.files.add(
            http.MultipartFile.fromBytes(fileField, bytes, filename: finalName),
          );
        }
      }

      // debug: headers y metadata del request
      debugPrint('MultipartRequest headers: ${request.headers}');
      debugPrint('MultipartRequest fields: ${request.fields}');
      debugPrint('MultipartRequest files count: ${request.files.length}');
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      debugPrint(
        'Upload response: status=${response.statusCode} body=${response.body}',
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // esperar un momento y recargar desde servidor para asegurar indexación
        await Future.delayed(const Duration(seconds: 1));
        if (!mounted) return true;
        await _fetchDocuments();
        return true;
      } else {
        if (!mounted) return false;
        final detail = response.body.isNotEmpty
            ? response.body
            : 'Código ${response.statusCode}';
        await showDialog(
          context: context,
          builder: (_) => CustomAlertDialog(
            title: 'Error uploading',
            message: 'The files could not be uploaded: $detail',
            icon: Icons.error,
            iconColor: Colors.red,
            okText: 'Accept',
          ),
        );
        return false;
      }
    } catch (e, st) {
      debugPrint('uploadFiles exception: $e\n$st');
      if (mounted) {
        await showDialog(
          context: context,
          builder: (_) => CustomAlertDialog(
            title: 'Network error',
            message: 'Network error while uploading files: $e',
            icon: Icons.wifi_off,
            iconColor: Colors.red,
            okText: 'Accept',
          ),
        );
      }
      return false;
    }
  }

  Future<void> _pickFile() async {
    if (_isUploading) return;
    try {
      // Sólo permitir PDF y DOCX
      final res = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx'],
      );
      if (res == null) return;
      if (!mounted) return;
      final filePath = res.files.single.path;
      if (filePath == null) return;

      final ext = path.extension(filePath).toLowerCase();
      if (!(ext == '.pdf' || ext == '.docx')) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only PDF or DOCX files are allowed')),
        );
        return;
      }

      setState(() => _isUploading = true);
      // mostrar loading modal
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      final file = File(filePath);
      // para CV (esta pantalla) usar endpoint /register/cv y campo 'file'
      final success = await _uploadFilesToServer(
        [file],
        endpointSuffix: '/register/cv',
        fileField: 'file',
        extraFields: {'type': 'CV'},
      );
      if (mounted) Navigator.of(context).pop(); // cerrar loading
      if (success) {
        if (!mounted) return;
        await showDialog(
          context: context,
          builder: (_) => const CustomAlertDialog(
            title: 'Documents sent',
            message: 'Documents sent successfully',
            icon: Icons.check_circle,
            iconColor: Colors.green,
            okText: 'Aceptar',
          ),
        );
      }
    } catch (e) {
      debugPrint('pickFile error: $e');
      if (mounted) {
        Navigator.of(context).pop(); // cerrar loading si quedó abierto
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error loading file')));
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _pickImageSource() async {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.of(ctx).pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Select from gallerys'),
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

  Future<void> _pickImage(ImageSource source) async {
    if (_isUploading) return;
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null) return;

      // Recortar la imagen antes de subir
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

      // Leer bytes y determinar extensión válida de imagen
      final bytes = await File(cropped.path).readAsBytes();
      String origExt = path.extension(cropped.path).toLowerCase();
      // Normalizar .jpeg -> .jpg y forzar si no es imagen
      if (origExt == '.jpeg') origExt = '.jpg';
      final allowed = ['.png', '.jpg'];
      if (!allowed.contains(origExt)) {
        origExt = '.jpg';
      }

      // Guardar archivo temporal con extensión de imagen clara (evitar nombres 'image_cropper' y evitar .pdf)
      final tmpDir = await getTemporaryDirectory();
      final fileName =
          'resume_image_${DateTime.now().millisecondsSinceEpoch}$origExt';
      final safeFile = File('${tmpDir.path}/$fileName');
      await safeFile.writeAsBytes(bytes, flush: true);

      if (!mounted) return;
      setState(() => _isUploading = true);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );

      // Forzar mime de imagen según extensión
      final mimeForUpload = (origExt == '.png') ? 'image/png' : 'image/jpeg';

      // Subir la imagen usando el mismo endpoint y campo que los CV
      final success = await _uploadFilesToServer(
        [safeFile],
        endpointSuffix: '/register/cv', // mismo endpoint que _pickFile
        fileField: 'file', // mismo campo que CV
        extraFields: {'type': 'CV'},
        forceMime: {safeFile.path: mimeForUpload},
      );
      if (mounted) Navigator.of(context).pop(); // cerrar loading
      if (success) {
        if (!mounted) return;
        await showDialog(
          context: context,
          builder: (_) => const CustomAlertDialog(
            title: 'Documents sent',
            message: 'Documents sent successfully',
            icon: Icons.check_circle,
            iconColor: Colors.green,
            okText: 'Accept',
          ),
        );
      }
    } catch (e) {
      debugPrint('pickImage error: $e');
      if (mounted) {
        Navigator.of(context).pop(); // cerrar loading si quedó abierto
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error loading image')));
      }
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchDocuments();
  }

  Future<void> _fetchDocuments() async {
    setState(() {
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
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      debugPrint(
        'Fetch documents status=${response.statusCode} body=${response.body}',
      );
      if (response.statusCode == 200) {
        final List docsRaw = json.decode(response.body);
        final docs = docsRaw
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
        setState(() {
          _documents = docs;
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error loading documents: ${response.statusCode}';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error loading documents';
        _loading = false;
      });
    }
  }

  bool _isResumeDoc(Map<String, dynamic> doc) {
    final type = (doc['type'] ?? '').toString().toUpperCase();
    return type == 'CV';
  }

  @override
  Widget build(BuildContext context) {
    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );
    final userId = usuarioProvider.usuario?.id ?? '';

    final filteredDocs = _documents.where(_isResumeDoc).toList();

    return Column(
      children: [
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Upload file'),
                  onPressed: _pickFile,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Photo / Gallery'),
                  onPressed: _pickImageSource,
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
                    'There are no Resumes documents available',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final doc = filteredDocs[index];
                  return DocumentsCard(
                    document: doc,
                    userId: userId,
                    token: usuarioProvider.usuario?.token ?? '',
                  );
                },
              ),
        ),
      ],
    );
  }
}
