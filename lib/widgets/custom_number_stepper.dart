import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomNumberStepper extends StatefulWidget {
  final String label;
  final double value;
  final ValueChanged<double> onChanged;
  final String suffix;
  final double min;
  final double max;
  final double step;

  const CustomNumberStepper({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.suffix = '',
    this.min = 0,
    this.max = 100,
    this.step = 1,
  });

  @override
  State<CustomNumberStepper> createState() => _CustomNumberStepperState();
}

class _CustomNumberStepperState extends State<CustomNumberStepper> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    // Initialize controller with current value integer part
    _controller = TextEditingController(text: widget.value.toInt().toString());
  }

  @override
  void didUpdateWidget(covariant CustomNumberStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If value changed externally, update text
    if (oldWidget.value != widget.value) {
      final currentTextVal = double.tryParse(_controller.text) ?? 0;
      if (currentTextVal != widget.value) {
        _controller.text = widget.value.toInt().toString();
        // Keep cursor at end
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: _controller.text.length),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _increment() {
    final newValue = (widget.value + widget.step).clamp(widget.min, widget.max);
    widget.onChanged(newValue);
  }

  void _decrement() {
    final newValue = (widget.value - widget.step).clamp(widget.min, widget.max);
    widget.onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label.isNotEmpty) ...[
          Text(
            widget.label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
        ],
        Container(
          height: 55, // Fixed height to match other inputs roughly
          decoration: BoxDecoration(
            color: const Color(0xFF2C252F),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.orange, width: 1),
          ),
          padding: const EdgeInsets.only(left: 15, right: 5),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    suffixText: widget.suffix,
                    suffixStyle: const TextStyle(color: Colors.white70),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  onChanged: (val) {
                    if (val.isEmpty) {
                      widget.onChanged(widget.min);
                      return;
                    }
                    final d = double.tryParse(val);
                    if (d != null) {
                      // We don't clamp immediately on typing to allow user to backspace and type
                      // But effectively for state we might want to?
                      // Let's passed raw value and handle validation on blur or rely on max logic elsewhere if needed.
                      // For now, let's clamp strict to avoid invalid states in parent.
                       widget.onChanged(d.clamp(widget.min, widget.max));
                    }
                  },
                ),
              ),
              // Spinner Buttons
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: _increment,
                    child: const Icon(Icons.arrow_drop_up, color: Colors.white, size: 24),
                  ),
                  GestureDetector(
                    onTap: _decrement,
                    child: const Icon(Icons.arrow_drop_down, color: Colors.white, size: 24),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
