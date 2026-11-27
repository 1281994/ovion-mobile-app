import 'dart:io';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;
import '../pdf_viewer_screen.dart';
import 'folder_card.dart';

class DocumentsCard extends StatelessWidget {
  final Map<String, dynamic> document;
  final String userId;
  final String token;

  const DocumentsCard({
    super.key,
    required this.document,
    required this.userId,
    required this.token,
  });

  Future<void> _downloadFile(
    BuildContext context,
    String url,
    String fileName,
  ) async {
    try {
      final dio = Dio();
      String savePath;
      if (Platform.isAndroid) {
        final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
        final dir = await getExternalStorageDirectory();
        final path = dir?.path ?? (await getApplicationDocumentsDirectory()).path;
        savePath = p.join(path, safeName);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        savePath = p.join(dir.path, fileName);
      }

      final response = await dio.download(
        url,
        savePath,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          responseType: ResponseType.bytes,
        ),
      );

      if (response.statusCode == 200) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Saved to: $savePath'),
              action: SnackBarAction(
                label: 'OPEN',
                onPressed: () => OpenFile.open(savePath),
              ),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Download failed: ${response.statusCode}')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error downloading: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = document['name'] ?? 'Unknown Document';
    final extension = (document['extension'] ?? '').toString().toLowerCase();

    // Robust detection logic
    final extLower = extension.isNotEmpty
        ? extension
        : p.extension(name.toString()).toLowerCase();
    final nameLower = name.toString().toLowerCase();

    final isWord =
        extLower.contains('doc') ||
        nameLower.endsWith('.doc') ||
        nameLower.endsWith('.docx');
    final isPdf = extLower.contains('pdf') || nameLower.endsWith('.pdf');

    final size = document['size'] ?? 'N/A';
    final date = document['createAt'] ?? document['createdOn'] ?? 'N/A';
    final description =
        document['description'] ?? document['type'] ?? 'Document';

    final docId =
        document['documentId']?.toString() ?? document['id']?.toString() ?? '';

    // Construct URL logic
    final fileUrl = docId.isNotEmpty
        ? 'https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users/$userId/download/$docId'
        : '';

    IconData fileIcon = Icons.insert_drive_file;
    if (isWord) fileIcon = Icons.description;
    if (isPdf) fileIcon = Icons.picture_as_pdf;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: FolderCard(
        height: 155, // Increased height to prevent overflow
        contentTopOffset: 25, // Adjusted offset
        width: double.infinity,
        content: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LEFT COLUMN: Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Title (Name)
                    Row(
                      children: [
                        Icon(fileIcon, size: 18, color: Colors.white),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Type / Description
                    Row(
                      children: [
                        const Icon(
                          Icons.category, // Changed icon for variety
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            description,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Size & Ext
                    Row(
                      children: [
                        const Icon(
                          Icons.data_usage,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$size · ${extLower.toUpperCase()}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // Date
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            date.toString().contains('T')
                                ? date.toString().split('T')[0]
                                : date.toString(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // RIGHT COLUMN: Actions
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  IconButton(
                    icon: const Icon(Icons.download, color: Colors.white),
                    onPressed: () {
                      if (docId.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Document ID not found'),
                          ),
                        );
                        return;
                      }

                      if (isPdf) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PdfViewerScreen(
                              url: fileUrl,
                              fileName: name,
                              headers: {'Authorization': 'Bearer $token'},
                            ),
                          ),
                        );
                      } else {
                        // Non-PDF download
                        _downloadFile(context, fileUrl, name);
                      }
                    },
                  ),
                  // Optional: Delete/Trash icon visualization if needed
                  // IconButton(
                  //   icon: const Icon(Icons.delete_outline, color: Colors.white70, size: 20),
                  //   onPressed: () {},
                  // ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
