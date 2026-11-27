import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;

  // Logic for the "red dot": true if there is at least one active notification?
  // Or simply if there are any notifications.
  // Assuming "active" means status == 1.
  bool get hasUnread => _notifications.any((n) => n.status == 1);

  Future<void> fetchNotifications(String token, String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _notifications = await NotificationService.fetchNotifications(
        token: token,
        userId: userId,
      );
    } catch (e) {
      // print('Provider Error: $e');
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteNotification(String token, String notificationId) async {
    final success = await NotificationService.deleteNotification(
      token: token,
      notificationId: notificationId,
    );
    if (success) {
      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    }
  }
}
