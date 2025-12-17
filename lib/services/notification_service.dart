import 'package:flutter/material.dart';
import 'package:readless/models/notification_model.dart';

class NotificationService with ChangeNotifier {
  List<AppNotification> _notifications = [];
  bool _isLoading = false;

  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    _notifications = [
      AppNotification(
        id: '1',
        title: 'Welcome to the App!',
        message:
            'We\'re glad to have you here. Explore all the amazing features we have to offer.',
        timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
        type: NotificationType.info,
      ),
      AppNotification(
        id: '2',
        title: 'Security Alert',
        message: 'New login detected from Chrome browser.',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        type: NotificationType.warning,
      ),
      AppNotification(
        id: '3',
        title: 'Payment Successful',
        message: 'Your payment of \$49.99 has been processed successfully.',
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        type: NotificationType.success,
      ),
      AppNotification(
        id: '4',
        title: 'Special Offer',
        message: 'Get 50% off on your next purchase. Limited time offer!',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
        type: NotificationType.promotion,
      ),
      AppNotification(
        id: '5',
        title: 'System Maintenance',
        message: 'Scheduled maintenance on Saturday 2:00 AM - 4:00 AM.',
        timestamp: DateTime.now().subtract(const Duration(days: 2)),
        type: NotificationType.system,
      ),
    ];

    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
  }

  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    notifyListeners();
  }

  Future<void> clearAll() async {
    _notifications.clear();
    notifyListeners();
  }

  void addNotification(AppNotification notification) {
    _notifications.insert(0, notification);
    notifyListeners();
  }
}
