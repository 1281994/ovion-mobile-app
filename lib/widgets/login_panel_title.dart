import 'package:flutter/material.dart';

/// Widget reutilizable para el título superior de panel (Login, Vacantes, etc)
class LoginPanelTitle extends StatelessWidget {
  final String title;
  final EdgeInsetsGeometry? margin;
  const LoginPanelTitle({
    this.title = 'Login',
    this.margin,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
  margin: margin ?? const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0, top: 8.0),
      padding: const EdgeInsets.symmetric(vertical: 14.0),
         decoration: BoxDecoration(
           color: const Color.fromARGB(255, 43, 38, 45),
           borderRadius: BorderRadius.circular(12),
           boxShadow: const [
             BoxShadow(
               color: Colors.black26,
               blurRadius: 4,
               offset: Offset(0, 2),
             ),
           ],
         ),
      child: Center(
        child: Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
