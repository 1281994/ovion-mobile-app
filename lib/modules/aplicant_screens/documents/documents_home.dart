import 'package:flutter/material.dart';
import 'w4/w4_documents.dart';
import 'w9/w9_documents.dart';
import 'attachments/attachments_documents.dart';
import 'resumes/resumes_documents.dart'; // <-- Importa la pantalla de Resumes

class DocumentsScreen extends StatefulWidget {
  const DocumentsScreen({super.key});
  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final List<String> _buttonLabels = [
    'Form W4',
    'Form W9',
    'Resumes',
    'Attachments',
  ];
  int _selectedIndex = 0;

  Widget _getSelectedScreen() {
    switch (_selectedIndex) {
      case 0:
        return const W4DocumentsScreen();
      case 1:
        return const W9DocumentsScreen();
      case 2:
        return const ResumesDocumentsScreen(); // <-- Agrega este caso
      case 3:
        return const AttachmentsDocumentsScreen();
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 0, 0, 0),
      body: Column(
        children: [
          const SizedBox(height: 18),
          SizedBox(
            height: 40, // Reduced height for compactness
            width: double.infinity,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _buttonLabels.length,
              itemBuilder: (context, index) {
                final isSelected = _selectedIndex == index;
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                  ), // Reduced spacing
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: isSelected
                          ? Colors.white
                          : const Color.fromARGB(255, 218, 108, 33),
                      foregroundColor: isSelected
                          ? const Color.fromARGB(255, 218, 108, 33)
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 0,
                      ), // Compact padding
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          8,
                        ), // Smaller radius
                      ),
                      visualDensity:
                          VisualDensity.compact, // Enforces compactness
                    ),
                    onPressed: () {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    child: Text(
                      _buttonLabels[index],
                      style: TextStyle(
                        color: isSelected
                            ? const Color.fromARGB(255, 218, 108, 33)
                            : Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // Smaller font
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _getSelectedScreen()),
        ],
      ),
    );
  }
}
