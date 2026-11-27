import 'package:flutter/material.dart';
import '../models/system_notification_model.dart';
import '../services/system_notification_service.dart';

class SystemNotificationProvider extends ChangeNotifier {
  List<SystemNotification> _notifications = [];
  bool _isLoading = false;

  List<SystemNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  bool get hasUnread => _notifications.any((n) => !n.isRead);

  Future<void> fetchNotifications(String token) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await SystemNotificationService.getNotifications(
        token: token,
        pageNumber: 1,
        pageSize: 50,
      );
      if (response.containsKey('data')) {
        final List<dynamic> data = response['data'];
        _notifications = data
            .map((json) => SystemNotification.fromJson(json))
            .toList();

        // Enrich notifications with details
        await Future.wait(
          _notifications.map((n) async {
            try {
              if (n.payload.type == 'CHANGE_POST_STATUS') {
                final details = await SystemNotificationService.getPostDetails(
                  token: token,
                  postId: n.payload.reference,
                );
                if (details != null) {
                  n.details = NotificationDetails.fromJson(details);
                }
              } else if (n.payload.type == 'NEW_VACANCY') {
                final details =
                    await SystemNotificationService.getVacancyDetails(
                      token: token,
                      vacancyId: n.payload.reference,
                    );
                if (details != null) {
                  n.details = NotificationDetails.fromJson(details);
                }
              }
            } catch (e) {
              // print('Error fetching details for notification ${n.id}: $e');
            }
          }),
        );
      } else {
        _notifications = [];
      }
    } catch (e) {
      // print('Provider Error: $e');
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String token, String notificationId) async {
    // Optimistic update
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index].isRead = true;
      notifyListeners();
    }

    final success = await SystemNotificationService.markAsRead(
      token: token,
      notificationId: notificationId,
    );
    if (!success) {
      if (index != -1) {
        _notifications[index].isRead = false;
        notifyListeners();
      }
    }
  }

  void removeNotification(String notificationId) {
    _notifications.removeWhere((n) => n.id == notificationId);
    notifyListeners();
  }
}
