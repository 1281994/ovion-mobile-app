import 'package:flutter/material.dart';

class CustomPanelBar extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final VoidCallback? onAvatarPressed;
  final VoidCallback? onNotificationPressed;
  final String title;
  final String? logoAsset;
  final Color? backgroundColor;
  final double borderRadius;
  final Widget? avatar;

  final bool hasUnread;

  const CustomPanelBar({
    super.key,
    required this.title,
    this.logoAsset,
    this.onMenuPressed,
    this.onAvatarPressed,
    this.onNotificationPressed,
    this.backgroundColor,
    this.borderRadius = 12,
    this.avatar,
    this.hasUnread = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 0),
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color.fromARGB(255, 137, 75, 33),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        children: [
          const SizedBox(width: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: onMenuPressed,
                splashRadius: 22,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              if (logoAsset != null)
                Image.asset(
                  logoAsset!,
                  width: 70,
                  height: 80,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.image_not_supported,
                    color: const Color.fromARGB(97, 0, 0, 0),
                  ),
                ),
            ],
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(width: 8),
          if (onNotificationPressed != null) ...[
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications, color: Colors.white),
                  onPressed: onNotificationPressed,
                  splashRadius: 22,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                if (hasUnread)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(
                        color: Color.fromARGB(
                          255,
                          218,
                          97,
                          33,
                        ), // Orange/Red color
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 8),
          ],
          const SizedBox(width: 8),
          // Avatar reducido
          avatar != null
              ? SizedBox(
                  width: 28,
                  height: 28,
                  child: GestureDetector(
                    onTap: onAvatarPressed,
                    child: avatar!,
                  ),
                )
              : const SizedBox(width: 28, height: 28),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}
