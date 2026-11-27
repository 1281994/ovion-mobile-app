import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../../widgets/cards/documents_card.dart';
import '../../../../../providers/usuario_provider.dart';
import 'w4_form1_screens.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class W4DocumentsScreen extends StatefulWidget {
  const W4DocumentsScreen({super.key});

  @override
  State<W4DocumentsScreen> createState() => _W4DocumentsScreenState();
}

class _W4DocumentsScreenState extends State<W4DocumentsScreen> {
  List<Map<String, dynamic>> _documents = [];
  bool _loading = true;
  String? _error;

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
      // Obtén el usuario desde el provider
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

  @override
  Widget build(BuildContext context) {
    // Obtén el usuario aquí también para pasarlo a la card
    final usuarioProvider = Provider.of<UsuarioProvider>(
      context,
      listen: false,
    );
    final userId = usuarioProvider.usuario?.id ?? '';

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 218, 108, 33),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => W4Form1Screen(onNext: (formData) {}),
                  ),
                );
              },
              child: const Text(
                'New Form',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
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
              : _documents.where((doc) => doc['type'] == 'W4').isEmpty
              ? const Center(
                  child: Text(
                    'No W4 forms available',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _documents
                    .where((doc) => doc['type'] == 'W4')
                    .length,
                itemBuilder: (context, index) {
                  final filteredDocs = _documents
                      .where((doc) => doc['type'] == 'W4')
                      .toList();

                  final doc = filteredDocs[index];

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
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
