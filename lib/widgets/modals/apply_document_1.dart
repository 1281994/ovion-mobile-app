import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class SelectDocumentsModal extends StatefulWidget {
  final String userId; // <-- Recibe el id del usuario

  const SelectDocumentsModal({super.key, required this.userId});

  @override
  State<SelectDocumentsModal> createState() => _SelectDocumentsModalState();
}

class _SelectDocumentsModalState extends State<SelectDocumentsModal> {
  String? selectedDoc;
  List<Map<String, String>> documents = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchDocuments();
  }

  Future<void> fetchDocuments() async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://ovion-documents-service.livelymoss-5dbc2da5.centralus.azurecontainerapps.io/documents/users/${widget.userId}/list',
        ),
      );
      if (response.statusCode == 200) {
        final List docs = json.decode(response.body);
        setState(() {
          documents = docs
              .map<Map<String, String>>(
                (doc) => {
                  "title": doc["title"] ?? "",
                  "date": doc["date"] ?? "",
                  "url": doc["url"] ?? "",
                },
              )
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(16),
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header con título y botón cerrar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Select Documents",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "CV",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.deepOrange,
                    ),
                  ),
                  const SizedBox(height: 12),
                  RadioGroup<String>(
                    groupValue: selectedDoc,
                    onChanged: (value) {
                      setState(() {
                        selectedDoc = value;
                      });
                    },
                    child: Column(
                      children: documents.map((doc) {
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              Radio<String>(value: doc["title"]!),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doc["title"]!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      doc["date"]!,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        // Acción de ver documento
                                      },
                                      child: const Text(
                                        "View document",
                                        style: TextStyle(
                                          color: Colors.deepOrange,
                                          fontSize: 12,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Botón Next
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepOrange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: selectedDoc != null
                          ? () {
                              Navigator.pop(context, selectedDoc);
                            }
                          : null,
                      child: const Text("Next"),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
