import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_service.dart';
import '../../data/models/notification_model.dart';

class NotificationsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<NotificationModel> _notifications = [];

  bool _isLoading = false;
  bool _isUpdating = false;
  String? _errorMessage;

  final Set<String> _seenIds = {};
  bool _firstLoadDone = false;

  /// Fires when a brand new unread notification arrives (not on first load).
  void Function(NotificationModel)? onNewNotification;

  Timer? _pollingTimer;

  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  int get unreadCount =>
      _notifications.where((notification) => !notification.isRead).length;

  bool get isLoading => _isLoading;

  bool get isUpdating => _isUpdating;

  String? get errorMessage => _errorMessage;

  // ==================== FETCH NOTIFICATIONS ====================

  Future<void> fetchNotifications({
    bool showLoading = true,
  }) async {
    if (_isLoading) return;

    if (showLoading) {
      _isLoading = true;
      notifyListeners();
    }

    try {
      final data = await _apiService.getAllNotifications(limit: 100);

      _notifications = data
          .map((item) => NotificationModel.fromJson(item))
          .toList();

      for (final n in _notifications) {
        final isNew = _seenIds.add(n.notificationId);
        if (isNew && _firstLoadDone && !n.isRead) {
          onNewNotification?.call(n);
        }
      }
      _firstLoadDone = true;

      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      if (showLoading) {
        _isLoading = false;
      }

      notifyListeners();
    }
  }

  // ==================== MARK AS READ ====================

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere(
      (notification) => notification.notificationId == notificationId,
    );

    if (index == -1) return;

    final notification = _notifications[index];

    if (notification.isRead) return;

    if (_isUpdating) return;

    _isUpdating = true;
    notifyListeners();

    try {
      await _apiService.markNotificationAsRead(
        examId: notification.examId,
        notificationId: notification.notificationId,
      );

      _notifications[index] = notification.copyWith(
        isRead: true,
        readAt: DateTime.now(),
      );

      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // ==================== POLLING ====================

  void startPolling() {
    if (_pollingTimer != null) return;

    fetchNotifications();

    _pollingTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        fetchNotifications(showLoading: false);
      },
    );
  }

  void stopPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  void dispose() {
    stopPolling();
    super.dispose();
  }
}