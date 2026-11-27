import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Campo de teléfono con formateo y validación US: "+1 (XXX) XXX-XXXX"
class CustomPhoneTextField extends StatefulWidget {
  final TextEditingController? controller;
  final String label;
  final bool showErrorBorder;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final String? hintText;

  const CustomPhoneTextField({
    super.key,
    this.controller,
    this.label = 'Phone number',
    this.showErrorBorder = false,
    this.onChanged,
    this.enabled = true,
    this.hintText,
  });

  @override
  State<CustomPhoneTextField> createState() => _CustomPhoneTextFieldState();
}

class _CustomPhoneTextFieldState extends State<CustomPhoneTextField> {
  late final TextEditingController _controller;
  bool _internalController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _controller = TextEditingController();
      _internalController = true;
    } else {
      _controller = widget.controller!;
      // si ya viene con dígitos sin formato, los formateamos
      if (_controller.text.trim().isNotEmpty &&
          !isValidUSPhone(_controller.text.trim())) {
        final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
        _controller.text = formatFromDigits(digits);
      }
    }
  }

  @override
  void dispose() {
    if (_internalController) _controller.dispose();
    super.dispose();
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
        const SizedBox(height: 6),
        TextField(
          controller: _controller,
          keyboardType: TextInputType.phone,
          enabled: widget.enabled,
          // No usar `const` aquí: los formateadores/limiters no son necesariamente constantes.
          inputFormatters: [
            LengthLimitingTextInputFormatter(17),
            USPhoneNumberFormatter(),
          ],
          decoration: InputDecoration(
            hintText: widget.hintText ?? '+1 (555) 223-4567',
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
                color: widget.showErrorBorder ? Colors.red : Colors.orange,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: widget.showErrorBorder ? Colors.red : Colors.orange,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
          ),
          style: const TextStyle(color: Colors.white),
          onChanged: (v) {
            widget.onChanged?.call(v);
          },
        ),
      ],
    );
  }

  /// Devuelve los 10 dígitos sin formato (o cadena vacía)
  String getRawDigits() => _controller.text.replaceAll(RegExp(r'\D'), '');

  /// Formatea desde una cadena de hasta 10 dígitos
  static String formatFromDigits(String digits) {
    var d = digits.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('1')) d = d.substring(1);
    if (d.length > 10) d = d.substring(0, 10);

    final buf = StringBuffer('+1 ');
    if (d.isNotEmpty) {
      buf.write('(');
      buf.write(d.substring(0, d.length >= 3 ? 3 : d.length));
      if (d.length >= 3) buf.write(') ');
    } else {
      buf.write('(');
    }

    if (d.length > 3) {
      final start = 3;
      final midEnd = d.length >= 6 ? 6 : d.length;
      buf.write(d.substring(start, midEnd));
      if (d.length >= 6) buf.write('-');
    }

    if (d.length > 6) buf.write(d.substring(6));
    return buf.toString();
  }
}

/// Formateador que transforma la entrada a: +1 (XXX) XXX-XXXX mientras se escribe
class USPhoneNumberFormatter extends TextInputFormatter {
  const USPhoneNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    // ignorar 1 inicial si el usuario lo puso
    if (digits.startsWith('1')) digits = digits.substring(1);
    if (digits.length > 10) digits = digits.substring(0, 10);

    final buf = StringBuffer('+1 ');
    if (digits.isNotEmpty) {
      buf.write('(');
      buf.write(digits.substring(0, digits.length >= 3 ? 3 : digits.length));
      if (digits.length >= 3) buf.write(') ');
    } else {
      buf.write('(');
    }

    if (digits.length > 3) {
      final start = 3;
      final midEnd = digits.length >= 6 ? 6 : digits.length;
      buf.write(digits.substring(start, midEnd));
      if (digits.length >= 6) buf.write('-');
    }

    if (digits.length > 6) buf.write(digits.substring(6));

    final formatted = buf.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Valida formato estricto: +1 (NXX) NXX-XXXX con N = [2-9]
bool isValidUSPhone(String s) {
  final re = RegExp(r'^\+1 \([2-9]\d{2}\) [2-9]\d{2}-\d{4}$');
  return re.hasMatch(s);
}
