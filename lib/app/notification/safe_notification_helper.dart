import 'package:flutter/foundation.dart';
import 'package:idzo_lite/app/notification/local_notification_service.dart';

/// Debug-safe version of NotificationHelper for testing
/// This version avoids complex scheduling to prevent crashes during development
class SafeNotificationHelper {
  /// Show an immediate notification (safe version)
  static Future<int?> showNotificationNow({
    required String title,
    required String description,
    Map<String, dynamic>? extraData,
  }) async {
    if (kIsWeb) {
      debugPrint(
          'SafeNotificationHelper: Notifications not supported on web platform');
      return null;
    }

    final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    try {
      // Only use immediate notifications for safety
      await LocalNotificationService.instance.showNotification(
        id: id,
        title: title,
        description: description,
        payload: extraData != null ? _encodePayload(extraData) : null,
      );

      debugPrint(
          'SafeNotificationHelper: Showed notification - ID: $id, Title: "$title"');
      return id;
    } catch (e) {
      debugPrint('SafeNotificationHelper: Error showing notification: $e');
      return null;
    }
  }

  /// Test if notification service is working
  static Future<bool> testNotifications() async {
    if (kIsWeb) return false;

    try {
      final id = await showNotificationNow(
        title: "Test Notification",
        description: "Local notifications are working!",
        extraData: {'test': 'true'},
      );
      return id != null;
    } catch (e) {
      debugPrint('SafeNotificationHelper: Test failed: $e');
      return false;
    }
  }

  /// Check if notifications are enabled
  static Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;

    try {
      return await LocalNotificationService.instance.areNotificationsEnabled();
    } catch (e) {
      debugPrint(
          'SafeNotificationHelper: Error checking notification permissions: $e');
      return false;
    }
  }

  /// Simple schedule attempt (will show immediately if scheduling fails)
  static Future<int?> scheduleOrShowNow({
    required String title,
    required String description,
    required DateTime scheduledTime,
    Map<String, dynamic>? extraData,
  }) async {
    if (kIsWeb) return null;

    // If time is in the past or very close, show immediately
    final now = DateTime.now();
    if (scheduledTime.isBefore(now) ||
        scheduledTime.difference(now).inMinutes < 1) {
      return await showNotificationNow(
        title: title,
        description: description,
        extraData: extraData,
      );
    }

    // Try to schedule, fallback to immediate if it fails
    try {
      final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);

      await LocalNotificationService.instance.scheduleNotification(
        id: id,
        title: title,
        description: description,
        scheduledDateTime: scheduledTime,
        payload: extraData != null ? _encodePayload(extraData) : null,
      );

      debugPrint('SafeNotificationHelper: Scheduled notification - ID: $id');
      return id;
    } catch (e) {
      debugPrint(
          'SafeNotificationHelper: Scheduling failed, showing immediately: $e');
      return await showNotificationNow(
        title: title,
        description: description,
        extraData: extraData,
      );
    }
  }

  /// Private helper to encode payload data
  static String _encodePayload(Map<String, dynamic> data) {
    try {
      return data.entries.map((e) => '${e.key}=${e.value}').join('&');
    } catch (e) {
      debugPrint('SafeNotificationHelper: Error encoding payload: $e');
      return '';
    }
  }
}
