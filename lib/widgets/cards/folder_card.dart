import 'package:flutter/material.dart';

class FolderCard extends StatelessWidget {
  final Widget content;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;
  final Color folderColor;
  final double width;
  final double height;
  final double contentTopOffset;

  const FolderCard({
    super.key,
    required this.content,
    this.onTap,
    this.onDoubleTap,
    this.folderColor = const Color(0xFFF07B1E), // Ovion Orange
    this.width = 160,
    this.height = 140, // Slightly taller for content
    this.contentTopOffset = 75,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Folder Shape Background
            CustomPaint(
              size: Size(width, height),
              painter: _FolderPainter(color: folderColor),
            ),
            
            Positioned.fill(
              top: contentTopOffset,
              left: 12,
              right: 12,
              bottom: 12,
              child: Align(
                alignment: Alignment.topCenter,
                child: content,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderPainter extends CustomPainter {
  final Color color;

  _FolderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    
    // Configurable dimensions relative to size
    final double tabHeight = size.height * 0.15; // 15% for the tab
    final double tabWidth = size.width * 0.4;    // 40% width for the tab
    final double cornerRadius = 12.0;

    // Start from bottom-left
    path.moveTo(0, size.height - cornerRadius);
    
    // Bottom-left corner
    path.quadraticBezierTo(0, size.height, cornerRadius, size.height);
    
    // Bottom edge to bottom-right
    path.lineTo(size.width - cornerRadius, size.height);
    
    // Bottom-right corner
    path.quadraticBezierTo(size.width, size.height, size.width, size.height - cornerRadius);
    
    // Right edge to top-right of the main body (below the visual tab level if it were separate, but here it's one shape)
    // Actually, the main body starts a bit lower than the tab.
    // Let's visualize:
    //      Tab
    //    /----\
    //   /      \____________________
    //  |                            |
    //  |                            |
    //  |____________________________|
    
    final bodyTop = tabHeight; 

    path.lineTo(size.width, bodyTop + cornerRadius);
    
    // Top-right corner of main body
    path.quadraticBezierTo(size.width, bodyTop, size.width - cornerRadius, bodyTop);
    
    // Main body top edge (right side part)
    path.lineTo(tabWidth + cornerRadius, bodyTop); // Going left until we hit the tab area
    
    // Curve up to the tab
    // We want a smooth transition or a sharp one? Standard folders usually have a slight curve or angle.
    // Let's do a small curve up.
    path.quadraticBezierTo(tabWidth, bodyTop, tabWidth - 4, bodyTop - 4); // small inset curve
    path.lineTo(tabWidth - (tabHeight * 0.2), 4); // Slant up?? 
    // Simpler tab: pure rounded rect on top left.
    
    // Resetting path strategy for a cleaner SVG-like look based on standard folder icons.
    path.reset();
    
    // Parameters
    // We draw the silhouette.
    // 1. Bottom Left -> Bottom Right -> Up to 'Shoulder' -> Left to Tab -> Tab Top -> Down to Start
    
    // Start Bottom Left (after radius)
    path.moveTo(cornerRadius, size.height);
    
    // Bottom Line
    path.lineTo(size.width - cornerRadius, size.height);
    
    // Bottom Right Corner
    path.quadraticBezierTo(size.width, size.height, size.width, size.height - cornerRadius);
    
    // Right Line
    path.lineTo(size.width, tabHeight + cornerRadius);
    
    // Top Right Corner (of the body)
    path.quadraticBezierTo(size.width, tabHeight, size.width - cornerRadius, tabHeight);
    
    // Top Line (Body part)
    path.lineTo(tabWidth + 20, tabHeight); // Go left. +20 is a bit of smoothing space
    
    // Transition to Tab
    // Smooth curve up
    path.cubicTo(
      tabWidth + 10, tabHeight, // control point 1
      tabWidth + 10, 0,         // control point 2 (up high)
      tabWidth, 0               // end point (top right of tab)
    );
    
    // Top Line (Tab)
    path.lineTo(cornerRadius, 0);
    
    // Top Left Corner (Tab)
    path.quadraticBezierTo(0, 0, 0, cornerRadius);
    
    // Left Line
    path.lineTo(0, size.height - cornerRadius);
    
    // Bottom Left Corner
    path.quadraticBezierTo(0, size.height, cornerRadius, size.height);
    
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
