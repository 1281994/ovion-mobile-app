import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../../providers/system_notification_provider.dart';
import '../../../../providers/usuario_provider.dart';

class SupervisorNotificationsModal extends StatelessWidget {
  final VoidCallback? onClose;

  const SupervisorNotificationsModal({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF121212), // Very dark background
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
        child: Column(
          children: [
            // Header
            Consumer<SystemNotificationProvider>(
              builder: (context, provider, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.chat_bubble_outline,
                            color: Color(0xFFF47721),
                            size: 28,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Notificaciones ${provider.notifications.length}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        if (onClose != null) {
                          onClose!();
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // List
            Expanded(
              child: Consumer<SystemNotificationProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFFF47721),
                      ),
                    );
                  }
                  if (provider.notifications.isEmpty) {
                    return const Center(
                      child: Text(
                        'No hay notificaciones',
                        style: TextStyle(color: Colors.white54),
                      ),
                    );
                  }

                  return ListView.separated(
                    itemCount: provider.notifications.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (ctx, index) {
                      final notif = provider.notifications[index];
                      final isActive = !notif.isRead;

                      // Date formatting
                      String timeStr = notif.createdAt;
                      try {
                        final date = DateTime.parse(notif.createdAt);
                        timeStr = DateFormat('hh:mm a').format(date);
                      } catch (_) {}

                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C252F), // Dark grey card
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Row: Avatar + Middle + Right
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Avatar (Placeholder)
                                CircleAvatar(
                                  radius: 24,
                                  backgroundColor: const Color(
                                    0xFFFFD180,
                                  ), // Light orange bg
                                  child: Image.asset(
                                    'assets/images/splash_logo_ovion.png',
                                    width: 30,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            const Icon(
                                              Icons.person,
                                              color: Colors.black54,
                                            ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Middle Content
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        notif.payload.message,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      if (notif.details != null) ...[
                                        const SizedBox(height: 8),
                                        Text(
                                          notif.details!.title,
                                          style: const TextStyle(
                                            color: Color(
                                              0xFFF47721,
                                            ), // Accent color for detail title
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${notif.details!.category} | Location: ${notif.details!.location}',
                                          style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          DateFormat('MM/dd/yyyy').format(
                                            DateTime.tryParse(
                                                  notif.details!.updatedAt,
                                                ) ??
                                                DateTime.now(),
                                          ),
                                          style: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // Right Content: Time + Dot
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Align(
                                      alignment: Alignment.topRight,
                                      child: isActive
                                          ? Container(
                                              width: 12,
                                              height: 12,
                                              decoration: const BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: Colors.green,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.check_circle,
                                              color: Colors.green,
                                              size: 18,
                                            ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      timeStr,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Buttons Row
                            Row(
                              children: [
                                // Delete Button
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      provider.removeNotification(notif.id);
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 20,
                                    ),
                                    label: const Text('Delete'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF47721),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Read Button
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: isActive
                                        ? () {
                                            final userProv =
                                                Provider.of<UsuarioProvider>(
                                                  context,
                                                  listen: false,
                                                );
                                            final token =
                                                userProv.usuario?.token;
                                            if (token != null) {
                                              provider.markAsRead(
                                                token,
                                                notif.id,
                                              );
                                            }
                                          }
                                        : null,
                                    icon: Icon(
                                      isActive
                                          ? Icons.visibility_outlined
                                          : Icons.check,
                                      size: 20,
                                    ),
                                    label: const Text('Read'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4CAF50),
                                      foregroundColor: Colors.white,
                                      disabledBackgroundColor: const Color(
                                        0xFF4CAF50,
                                      ),
                                      disabledForegroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Logic to clear all?
                  // Example: Provider.of<SystemNotificationProvider>(context, listen: false).clearAll();
                },
                icon: const Icon(Icons.delete_outline, size: 20),
                label: const Text('clear all notifications'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF47721),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
