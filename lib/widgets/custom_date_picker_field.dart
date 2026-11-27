import 'package:flutter/material.dart';

class CustomDatePickerField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final bool showErrorBorder;
  final String? hintText;
  final Function(DateTime)? onDateSelected;
  final DateTime? minDate;
  final DateTime? maxDate;

  const CustomDatePickerField({
    super.key,
    required this.label,
    required this.controller,
    this.showErrorBorder = false,
    this.hintText,
    this.onDateSelected,
    this.minDate,
    this.maxDate,
  });

  @override
  State<CustomDatePickerField> createState() => _CustomDatePickerFieldState();
}

class _CustomDatePickerFieldState extends State<CustomDatePickerField> {
  Future<void> _selectDate(BuildContext context) async {
    DateTime initialDate = DateTime.now();
    if (widget.controller.text.isNotEmpty) {
      try {
        initialDate = DateTime.parse(widget.controller.text);
      } catch (_) {}
    }

    // Ensure initialDate is within range logic
    if (widget.minDate != null && initialDate.isBefore(widget.minDate!)) {
      initialDate = widget.minDate!;
    }
    if (widget.maxDate != null && initialDate.isAfter(widget.maxDate!)) {
      initialDate = widget.maxDate!;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: widget.minDate ?? DateTime(2000),
      lastDate: widget.maxDate ?? DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF47721),
              onPrimary: Colors.white,
              surface: Color(0xFF2C252F),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF161616),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      // Format: yyyy-MM-dd to be compatible with backend mainly,
      // but display can differ. Controller usually holds string value.
      // Let's use simple format matching the hint or standard ISO
      final formatted =
          "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
      widget.controller.text = formatted;
      if (widget.onDateSelected != null) {
        widget.onDateSelected!(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: AbsorbPointer(
            child: TextField(
              controller: widget.controller,
              decoration: InputDecoration(
                hintText: widget.hintText ?? 'dd/mm/yyyy',
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: const Color(0xFF2C252F),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 15,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: widget.showErrorBorder
                        ? Colors.red
                        : const Color(0xFFF47721),
                    width: widget.showErrorBorder ? 2 : 1,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: widget.showErrorBorder
                        ? Colors.red
                        : const Color(0xFFF47721),
                    width: 1.5,
                  ),
                ),
                suffixIcon: const Icon(
                  Icons.calendar_today,
                  color: Colors.white70,
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }
}
