import 'package:flutter/material.dart';

class VacanteCard extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final String ubicacion;
  final String tiempo;
  final DateTime? fechaPublicacion;
  final EdgeInsetsGeometry? margin;

  const VacanteCard({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.ubicacion,
    required this.tiempo,
    this.fechaPublicacion,
    this.margin,
  });

  String getTiempoPublicacion() {
    if (fechaPublicacion == null) return '';
    final now = DateTime.now();
    final diff = now.difference(fechaPublicacion!);

    if (diff.inDays >= 365) {
      final years = (diff.inDays / 365).round();
      return '$years ${years > 1 ? 'years' : 'year'} ago';
    } else if (diff.inDays >= 30) {
      final months = (diff.inDays / 30).round();
      return '$months ${months > 1 ? 'months' : 'month'} ago';
    } else if (diff.inDays >= 1) {
      return '${diff.inDays} ${diff.inDays > 1 ? 'days' : 'day'} ago';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours} ${diff.inHours > 1 ? 'hours' : 'hour'} ago';
    } else if (diff.inMinutes >= 1) {
      return '${diff.inMinutes} ${diff.inMinutes > 1 ? 'minutes' : 'minute'} ago';
    } else {
      return 'a few seconds ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF231F20),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitulo.toUpperCase(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                titulo,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(
                    255,
                    218,
                    108,
                    33,
                  ), // Color naranja original
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.white,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        ubicacion.trim().isEmpty ? '—' : ubicacion,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                getTiempoPublicacion(),
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
