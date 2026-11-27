import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/notification_provider.dart';
import '../../providers/usuario_provider.dart';

class NotificationsVacanciesModal extends StatelessWidget {
  final VoidCallback? onClose;

  const NotificationsVacanciesModal({super.key, this.onClose});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // Handle background in container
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
            Consumer<NotificationProvider>(
              builder: (context, provider, _) {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline,
                          color: Color(0xFFF47721),
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Notifications ${provider.notifications.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {
                        // Logic to clear all?
                        // For now just close or show unimplemented
                      },
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text('Clear inbox'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF47721),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),

            // List
            Expanded(
              child: Consumer<NotificationProvider>(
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
                        'No notifications',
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
                      final isActive = notif.status == 1; // 1 = Unread/Active

                      // Date formatting
                      DateTime? date;
                      try {
                        date = DateTime.parse(notif.createdAt);
                      } catch (_) {}
                      final timeStr = date != null
                          ? DateFormat('hh:mm a').format(date)
                          : '--:--';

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
                                    'assets/images/splash_logo_ovion.png', // Fallback to logo or generic person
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
                                        notif
                                            .keyWord, // Using keyword as Title/User
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${notif.location} ${notif.workAvailability ?? ''}',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 14,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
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
                                      child: Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isActive
                                              ? Colors.green
                                              : Colors.grey,
                                          border: Border.all(
                                            color: isActive
                                                ? Colors.green
                                                : Colors.grey,
                                            width: 2,
                                          ),
                                        ),
                                        child: isActive
                                            ? null // Solid green
                                            : Center(
                                                child: Container(
                                                  width: 8,
                                                  height: 8,
                                                  color: const Color(
                                                    0xFF2C252F,
                                                  ),
                                                  margin: EdgeInsets.all(1),
                                                ),
                                              ), // Hollow look for read? Or just grey solid. Status 0 = read.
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
                                // Eliminar Button
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      final userProvider =
                                          Provider.of<UsuarioProvider>(
                                            context,
                                            listen: false,
                                          );
                                      final token = userProvider.usuario?.token;
                                      if (token != null) {
                                        provider.deleteNotification(
                                          token,
                                          notif.id,
                                        );
                                      }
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
                                // Marcar leído Button
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      // Visual only for now as endpoint "is not working"?
                                      // or maybe I'll try calling something if I had it.
                                      // User requested UI. I'll leave action empty or simple print.
                                      // print('Mark as read clicked');
                                    },
                                    icon: const Icon(Icons.check, size: 20),
                                    label: const Text('Mark as read'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(
                                        0xFF4CAF50,
                                      ), // Green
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
          ],
        ),
      ),
    );
  }
}
