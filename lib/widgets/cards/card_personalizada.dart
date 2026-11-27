import 'package:flutter/material.dart';

class CardPersonalizada extends StatelessWidget {
  final VoidCallback? onTap;

  const CardPersonalizada({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 4,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: SizedBox(
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Imagen de fondo
              Image.asset(
                'assets/images/workers-first-video.webp',
                fit: BoxFit.cover,
              ),
              // Capa de oscurecimiento para mejor contraste
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.black.withValues(alpha: 0.35),
                ),
              ),
              // Contenido alineado a la izquierda
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'We can\nwrite\nthe future',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          height: 1.1,
                        ),
                      ),
                      const Spacer(),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            // child: ElevatedButton(
                            //   onPressed: onTap,
                            //   style: ElevatedButton.styleFrom(
                            //     backgroundColor: const Color.fromARGB(255, 218, 108, 33),
                            //     foregroundColor: Colors.white,
                            //     shape: RoundedRectangleBorder(
                            //       borderRadius: BorderRadius.circular(10),
                            //     ),
                            //     padding: const EdgeInsets.symmetric(horizontal: 150, vertical: 56),
                            //   ),
                            //     child: const Text('Explore', style: TextStyle(fontSize: 62, fontWeight: FontWeight.bold)),
                            // ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
