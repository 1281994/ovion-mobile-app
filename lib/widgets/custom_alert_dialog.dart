import 'package:flutter/material.dart';

class CustomAlertDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onOk;
  final VoidCallback? onCancel;
  final Color iconColor;
  final Color buttonColor;
  final String okText;
  final String cancelText;
  final bool showCancel;
  final IconData? icon; // <-- Nuevo parámetro
  /// Si es true, el mensaje va en un área con scroll (respuestas largas del API).
  final bool messageScrollable;

  const CustomAlertDialog({
    super.key,
    required this.title,
    required this.message,
    this.onOk,
    this.onCancel,
    this.iconColor = Colors.red,
    this.buttonColor = const Color.fromARGB(255, 255, 115, 0),
    this.okText = 'OK',
    this.cancelText = 'Cancel',
    this.showCancel = false,
    this.icon, // <-- Nuevo parámetro
    this.messageScrollable = false,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1E1E1E), // Dark background
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: iconColor, width: 3),
            ),
            child: Center(
              child: Icon(
                icon ??
                  (title == 'Registration successful!' || title == 'Success' 
                    ? Icons.check_circle
                    : Icons.close),
                color: iconColor,
                size: 40,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white, // White text
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          if (messageScrollable)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: SingleChildScrollView(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
            )
          else
            Text(
              message,
              style: const TextStyle(color: Colors.white70, fontSize: 16), // Light grey text
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showCancel) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel ?? () => Navigator.pop(context, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: buttonColor,
                      side: BorderSide(color: buttonColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(cancelText),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton(
                  onPressed: onOk ?? () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: buttonColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(okText),
                ),
              ),
            ],
          ),
        ],
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
    );
  }
}
