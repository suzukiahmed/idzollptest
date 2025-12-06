import 'package:flutter/foundation.dart';
import 'package:idzo_lite/app/notification/local_notification_service.dart';

/// Helper class that provides easy-to-use methods for scheduling notifications
/// with title, description, and time parameters.
///
/// This class wraps the LocalNotificationService to provide a simpler API
/// for common notification use cases.
class NotificationHelper {
  // Private constructor
  NotificationHelper._();

  // Static methods for easy access without needing an instance

  /// Schedule a notification with title, description, and specific time
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.scheduleNotification(
  ///   title: "Meeting Reminder",
  ///   description: "Team meeting starts in 5 minutes",
  ///   scheduledTime: DateTime.now().add(Duration(minutes: 5)),
  /// );
  /// ```
  ///
  /// Returns the notification ID that can be used to cancel it later
  static Future<int?> scheduleNotification({
    required String title,
    required String description,
    required DateTime scheduledTime,
    Map<String, dynamic>? extraData,
  }) async {
    if (kIsWeb) {
      debugPrint(
          'NotificationHelper: Notifications not supported on web platform');
      return null;
    }

    // Generate unique ID
    final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    try {
      await LocalNotificationService.instance.scheduleNotification(
        id: id,
        title: title,
        description: description,
        scheduledDateTime: scheduledTime,
        payload: extraData != null ? _encodePayload(extraData) : null,
      );

      debugPrint(
          'NotificationHelper: Scheduled notification - ID: $id, Title: "$title", Time: $scheduledTime');
      return id;
    } catch (e) {
      debugPrint('NotificationHelper: Error scheduling notification: $e');
      return null;
    }
  }

  /// Schedule a notification after a specific duration from now
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.scheduleNotificationAfter(
  ///   title: "Reminder",
  ///   description: "Check your tasks",
  ///   delay: Duration(hours: 2),
  /// );
  /// ```
  ///
  /// Returns the notification ID that can be used to cancel it later
  static Future<int?> scheduleNotificationAfter({
    required String title,
    required String description,
    required Duration delay,
    Map<String, dynamic>? extraData,
  }) async {
    final scheduledTime = DateTime.now().add(delay);

    return await scheduleNotification(
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      extraData: extraData,
    );
  }

  /// Show an immediate notification
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.showNow(
  ///   title: "Important Update",
  ///   description: "Your order has been confirmed",
  /// );
  /// ```
  ///
  /// Returns the notification ID
  static Future<int?> showNow({
    required String title,
    required String description,
    Map<String, dynamic>? extraData,
  }) async {
    if (kIsWeb) {
      debugPrint(
          'NotificationHelper: Notifications not supported on web platform');
      return null;
    }

    final int id = DateTime.now().millisecondsSinceEpoch.remainder(100000);

    try {
      await LocalNotificationService.instance.showNotification(
        id: id,
        title: title,
        description: description,
        payload: extraData != null ? _encodePayload(extraData) : null,
      );

      debugPrint(
          'NotificationHelper: Showed immediate notification - ID: $id, Title: "$title"');
      return id;
    } catch (e) {
      debugPrint('NotificationHelper: Error showing notification: $e');
      return null;
    }
  }

  /// Schedule multiple notifications at once
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.scheduleMultiple([
  ///   NotificationData(
  ///     title: "First Reminder",
  ///     description: "Don't forget task 1",
  ///     scheduledTime: DateTime.now().add(Duration(hours: 1)),
  ///   ),
  ///   NotificationData(
  ///     title: "Second Reminder",
  ///     description: "Don't forget task 2",
  ///     scheduledTime: DateTime.now().add(Duration(hours: 2)),
  ///   ),
  /// ]);
  /// ```
  ///
  /// Returns a list of notification IDs
  static Future<List<int>> scheduleMultiple(
      List<NotificationData> notifications) async {
    if (kIsWeb) {
      debugPrint(
          'NotificationHelper: Notifications not supported on web platform');
      return [];
    }

    final List<int> ids = [];

    for (final notification in notifications) {
      final id = await scheduleNotification(
        title: notification.title,
        description: notification.description,
        scheduledTime: notification.scheduledTime,
        extraData: notification.extraData,
      );

      if (id != null) {
        ids.add(id);
      }

      // Small delay to ensure unique timestamps
      await Future.delayed(const Duration(milliseconds: 2));
    }

    return ids;
  }

  /// Cancel a specific notification by ID
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.cancelNotification(notificationId);
  /// ```
  static Future<void> cancelNotification(int id) async {
    if (kIsWeb) return;

    try {
      await LocalNotificationService.instance.cancelNotification(id);
      debugPrint('NotificationHelper: Cancelled notification with ID: $id');
    } catch (e) {
      debugPrint('NotificationHelper: Error cancelling notification: $e');
    }
  }

  /// Cancel all pending notifications
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.cancelAll();
  /// ```
  static Future<void> cancelAll() async {
    if (kIsWeb) return;

    try {
      await LocalNotificationService.instance.cancelAllNotifications();
      debugPrint('NotificationHelper: Cancelled all notifications');
    } catch (e) {
      debugPrint('NotificationHelper: Error cancelling all notifications: $e');
    }
  }

  /// Get the count of pending notifications
  ///
  /// Usage:
  /// ```dart
  /// int count = await NotificationHelper.getPendingCount();
  /// print('You have $count pending notifications');
  /// ```
  static Future<int> getPendingCount() async {
    if (kIsWeb) return 0;

    try {
      final pending =
          await LocalNotificationService.instance.getPendingNotifications();
      return pending.length;
    } catch (e) {
      debugPrint('NotificationHelper: Error getting pending notifications: $e');
      return 0;
    }
  }

  /// Check if notifications are enabled on the device
  ///
  /// Usage:
  /// ```dart
  /// bool enabled = await NotificationHelper.areNotificationsEnabled();
  /// if (!enabled) {
  ///   // Show message to user about enabling notifications
  /// }
  /// ```
  static Future<bool> areNotificationsEnabled() async {
    if (kIsWeb) return false;

    try {
      return await LocalNotificationService.instance.areNotificationsEnabled();
    } catch (e) {
      debugPrint(
          'NotificationHelper: Error checking notification permissions: $e');
      return false;
    }
  }

  /// Create a daily reminder at specific time
  ///
  /// Usage:
  /// ```dart
  /// await NotificationHelper.createDailyReminder(
  ///   title: "Daily Standup",
  ///   description: "Time for daily team meeting",
  ///   hour: 9,     // 9 AM
  ///   minute: 0,   // 0 minutes
  /// );
  /// ```
  static Future<int?> createDailyReminder({
    required String title,
    required String description,
    required int hour,
    required int minute,
    Map<String, dynamic>? extraData,
  }) async {
    if (kIsWeb) return null;

    // Calculate next occurrence of the specified time
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);

    // If the time has already passed today, schedule for tomorrow
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    return await scheduleNotification(
      title: title,
      description: description,
      scheduledTime: scheduledTime,
      extraData: extraData,
    );
  }

  /// Private helper to encode payload data
  static String _encodePayload(Map<String, dynamic> data) {
    try {
      return data.entries.map((e) => '${e.key}=${e.value}').join('&');
    } catch (e) {
      debugPrint('NotificationHelper: Error encoding payload: $e');
      return '';
    }
  }
}

/// Data class for notification information
class NotificationData {
  final String title;
  final String description;
  final DateTime scheduledTime;
  final Map<String, dynamic>? extraData;

  const NotificationData({
    required this.title,
    required this.description,
    required this.scheduledTime,
    this.extraData,
  });

  /// Create notification data from parameters
  factory NotificationData.fromParams({
    required String title,
    required String description,
    required DateTime when,
    Map<String, dynamic>? data,
  }) {
    return NotificationData(
      title: title,
      description: description,
      scheduledTime: when,
      extraData: data,
    );
  }

  /// Create notification data with delay from now
  factory NotificationData.withDelay({
    required String title,
    required String description,
    required Duration delay,
    Map<String, dynamic>? data,
  }) {
    return NotificationData(
      title: title,
      description: description,
      scheduledTime: DateTime.now().add(delay),
      extraData: data,
    );
  }
}

/// Predefined notification templates for common use cases
class NotificationTemplates {
  /// Reminder notification template
  static NotificationData reminder({
    required String task,
    required DateTime when,
    String? details,
  }) {
    return NotificationData(
      title: "Reminder: $task",
      description: details ?? "Don't forget about $task",
      scheduledTime: when,
      extraData: {
        'type': 'reminder',
        'task': task,
      },
    );
  }

  /// Meeting notification template
  static NotificationData meeting({
    required String meetingTitle,
    required DateTime startTime,
    String? location,
  }) {
    final description = location != null
        ? "Meeting starts at ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')} at $location"
        : "Meeting starts at ${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}";

    return NotificationData(
      title: "Meeting: $meetingTitle",
      description: description,
      scheduledTime:
          startTime.subtract(const Duration(minutes: 5)), // 5 minutes before
      extraData: {
        'type': 'meeting',
        'meeting_title': meetingTitle,
        'start_time': startTime.toIso8601String(),
        if (location != null) 'location': location,
      },
    );
  }

  /// Deadline notification template
  static NotificationData deadline({
    required String taskName,
    required DateTime dueDate,
    Duration reminderBefore = const Duration(hours: 1),
  }) {
    return NotificationData(
      title: "Deadline Approaching: $taskName",
      description:
          "Due at ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}",
      scheduledTime: dueDate.subtract(reminderBefore),
      extraData: {
        'type': 'deadline',
        'task_name': taskName,
        'due_date': dueDate.toIso8601String(),
      },
    );
  }
}
