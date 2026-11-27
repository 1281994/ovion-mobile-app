import 'dart:io';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

class PdfViewerScreen extends StatelessWidget {
  final String url;
  final String fileName;
  final Map<String, String>? headers;

  const PdfViewerScreen({
    super.key, 
    required this.url,
    required this.fileName,
    this.headers,
  });

  Future<void> _downloadFile(BuildContext context) async {
    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading...')));
      }

      String savePath;
      final safeName = fileName.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      
      if (Platform.isAndroid) {
         final dir = await getExternalStorageDirectory();
         final path = dir?.path ?? (await getApplicationDocumentsDirectory()).path;
         savePath = p.join(path, safeName);
      } else {
         final dir = await getApplicationDocumentsDirectory();
         savePath = p.join(dir.path, safeName);
      }

      final dio = Dio();
      await dio.download(
        url,
        savePath,
        options: Options(headers: headers),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Saved to $savePath'),
            action: SnackBarAction(
              label: 'OPEN',
              onPressed: () => OpenFile.open(savePath),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } catch (e) {
      debugPrint('Download error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error downloading: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF47721),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          fileName,
          style: const TextStyle(color: Colors.white, fontSize: 16),
          overflow: TextOverflow.ellipsis,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: () => _downloadFile(context),
          ),
        ],
      ),
      body: SfPdfViewerTheme(
        data: SfPdfViewerThemeData(
          backgroundColor: const Color(0xFF1E1E1E), // Dark background behind PDF
          progressBarColor: const Color(0xFFF47721), // Porgress bar orange
        ),
        child: SfPdfViewer.network(
          url,
          headers: headers,
          key: Key(url),
        ),
      ),
    );
  }
}
