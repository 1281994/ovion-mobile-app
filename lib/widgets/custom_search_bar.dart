// Archivo: custom_search_bar.dart (o el nombre que uses)

import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSearch;

  const CustomSearchBar({
    super.key,
    required this.controller,
    required this.focusNode,
    this.hintText = 'Search...',
    this.onChanged,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 6), // ajusta el largo horizontal
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 137, 75, 33),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.white, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              focusNode: focusNode,
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
                isCollapsed: true,
                contentPadding: EdgeInsets.zero,
              ),
              cursorColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}