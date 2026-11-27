import 'package:flutter/material.dart';

class CustomTopButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData icon;
  
  const CustomTopButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon = Icons.arrow_back,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      height: 55,
      decoration: BoxDecoration(
        color: const Color(0xFF2C252F),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (onTap != null) ...[
                Icon(icon, color: Colors.white),
                const SizedBox(width: 10),
              ],
              Text(
                text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
