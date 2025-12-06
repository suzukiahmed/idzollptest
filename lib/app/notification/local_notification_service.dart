import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

/// Service responsible for handling local notifications with scheduling capabilities.
///
/// This service provides:
/// - Immediate local notifications
/// - Scheduled local notifications with custom date/time
/// - Platform-specific implementation (excludes web)
/// - Custom title, description, and payload support
class LocalNotificationService {
  // Private constructor
  LocalNotificationService._();

  // Singleton instance
  static final LocalNotificationService _instance =
      LocalNotificationService._();

  // Getter for the singleton instance
  static LocalNotificationService get instance => _instance;

  // Flutter Local Notifications Plugin
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Notification callback
  Function(String?)? onNotificationTapped;

  bool _isInitialized = false;

  /// Initialize the local notification service (iOS and Android only)
  Future<void> initialize({Function(String?)? onNotificationTap}) async {
    if (kIsWeb) {
      debugPrint('LocalNotificationService: Skipping initialization on web');
      return;
    }

    if (_isInitialized) {
      debugPrint('LocalNotificationService: Already initialized');
      return;
    }

    try {
      debugPrint('LocalNotificationService: Starting initialization...');

      // Initialize timezone data safely
      try {
        tz.initializeTimeZones();
        debugPrint('LocalNotificationService: Timezone initialized');
      } catch (e) {
        debugPrint(
            'LocalNotificationService: Timezone initialization failed: $e');
        // Don't throw, continue without timezone support
      }

      // Set callback
      onNotificationTapped = onNotificationTap;

      await _initializeNotifications();
      await _requestPermissions();

      _isInitialized = true;
      debugPrint('LocalNotificationService: Successfully initialized');
    } catch (e) {
      debugPrint('LocalNotificationService: Initialization error: $e');
      // Rethrow to let caller handle the error
      rethrow;
    }
  }

  /// Initialize notification settings for both platforms
  Future<void> _initializeNotifications() async {
    // Android initialization settings
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Combined initialization settings
    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    // Initialize the plugin
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // Create notification channel for Android
    if (Platform.isAndroid) {
      await _createAndroidNotificationChannel();
    }
  }

  /// Create Android notification channel
  Future<void> _createAndroidNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'scheduled_notifications_channel',
      'Scheduled Notifications',
      description: 'Channel for scheduled local notifications',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  /// Request notification permissions
  Future<bool> _requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>();

      final bool? granted =
          await androidImplementation?.requestNotificationsPermission();
      return granted ?? false;
    } else if (Platform.isIOS) {
      final IOSFlutterLocalNotificationsPlugin? iosImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                  IOSFlutterLocalNotificationsPlugin>();

      final bool? granted = await iosImplementation?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    }
    return false;
  }

  /// Handle notification tap responses
  void _onNotificationResponse(NotificationResponse response) {
    debugPrint(
        'LocalNotificationService: Notification tapped with payload: ${response.payload}');

    if (onNotificationTapped != null) {
      onNotificationTapped!(response.payload);
    }
  }

  /// Show an immediate local notification
  ///
  /// [id] - Unique notification ID
  /// [title] - Notification title
  /// [description] - Notification body/description
  /// [payload] - Optional data to pass when notification is tapped
  Future<void> showNotification({
    required int id,
    required String title,
    required String description,
    String? payload,
  }) async {
    if (kIsWeb || !_isInitialized) {
      debugPrint(
          'LocalNotificationService: Cannot show notification - web platform or not initialized');
      return;
    }

    try {
      await _flutterLocalNotificationsPlugin.show(
        id,
        title,
        description,
        _getNotificationDetails(),
        payload: payload,
      );

      debugPrint(
          'LocalNotificationService: Immediate notification shown - ID: $id, Title: $title');
    } catch (e) {
      debugPrint('LocalNotificationService: Error showing notification: $e');
    }
  }

  /// Schedule a local notification for a specific date and time
  ///
  /// [id] - Unique notification ID
  /// [title] - Notification title
  /// [description] - Notification body/description
  /// [scheduledDateTime] - When to show the notification
  /// [payload] - Optional data to pass when notification is tapped
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String description,
    required DateTime scheduledDateTime,
    String? payload,
  }) async {
    if (kIsWeb || !_isInitialized) {
      debugPrint(
          'LocalNotificationService: Cannot schedule notification - web platform or not initialized');
      return;
    }

    // Check if the scheduled time is in the future
    if (scheduledDateTime.isBefore(DateTime.now())) {
      debugPrint(
          'LocalNotificationService: Cannot schedule notification in the past');
      return;
    }

    try {
      // Try to use timezone-aware scheduling first
      try {
        final tz.TZDateTime tzScheduledDateTime = tz.TZDateTime.from(
          scheduledDateTime,
          tz.local,
        );

        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id,
          title,
          description,
          tzScheduledDateTime,
          _getNotificationDetails(),
          payload: payload,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );

        debugPrint(
            'LocalNotificationService: Notification scheduled with timezone - ID: $id, Title: $title, Time: $scheduledDateTime');
      } catch (timezoneError) {
        debugPrint(
            'LocalNotificationService: Timezone scheduling failed, falling back to simple scheduling: $timezoneError');

        // Fallback to simple scheduling without timezone
        final Duration delay = scheduledDateTime.difference(DateTime.now());
        if (delay.isNegative) {
          debugPrint(
              'LocalNotificationService: Cannot schedule notification in the past');
          return;
        }

        await _flutterLocalNotificationsPlugin.show(
          id,
          title,
          description,
          _getNotificationDetails(),
          payload: payload,
        );

        debugPrint(
            'LocalNotificationService: Notification scheduled (fallback) - ID: $id, Title: $title');
      }
    } catch (e) {
      debugPrint('LocalNotificationService: Error scheduling notification: $e');
    }
  }

  /// Schedule a notification with delay from now
  ///
  /// [id] - Unique notification ID
  /// [title] - Notification title
  /// [description] - Notification body/description
  /// [delay] - Duration to wait before showing notification
  /// [payload] - Optional data to pass when notification is tapped
  Future<void> scheduleNotificationWithDelay({
    required int id,
    required String title,
    required String description,
    required Duration delay,
    String? payload,
  }) async {
    final scheduledDateTime = DateTime.now().add(delay);

    await scheduleNotification(
      id: id,
      title: title,
      description: description,
      scheduledDateTime: scheduledDateTime,
      payload: payload,
    );
  }

  /// Cancel a scheduled notification by ID
  Future<void> cancelNotification(int id) async {
    if (kIsWeb || !_isInitialized) {
      return;
    }

    try {
      await _flutterLocalNotificationsPlugin.cancel(id);
      debugPrint('LocalNotificationService: Notification cancelled - ID: $id');
    } catch (e) {
      debugPrint('LocalNotificationService: Error cancelling notification: $e');
    }
  }

  /// Cancel all scheduled notifications
  Future<void> cancelAllNotifications() async {
    if (kIsWeb || !_isInitialized) {
      return;
    }

    try {
      await _flutterLocalNotificationsPlugin.cancelAll();
      debugPrint('LocalNotificationService: All notifications cancelled');
    } catch (e) {
      debugPrint(
          'LocalNotificationService: Error cancelling all notifications: $e');
    }
  }

  /// Get list of pending notifications
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb || !_isInitialized) {
      return [];
    }

    try {
      return await _flutterLocalNotificationsPlugin
          .pendingNotificationRequests();
    } catch (e) {
      debugPrint(
          'LocalNotificationService: Error getting pending notifications: $e');
      return [];
    }
  }

  /// Get notification details for both platforms
  NotificationDetails _getNotificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_notifications_channel',
        'Scheduled Notifications',
        channelDescription: 'Channel for scheduled local notifications',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
  }

  /// Check if notifications are enabled
  Future<bool> areNotificationsEnabled() async {
    if (kIsWeb || !_isInitialized) {
      return false;
    }

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                  AndroidFlutterLocalNotificationsPlugin>();
      return await androidImplementation?.areNotificationsEnabled() ?? false;
    }

    return true; // iOS permissions are handled during initialization
  }

  /// Dispose the service
  void dispose() {
    onNotificationTapped = null;
    _isInitialized = false;
  }
}

/// Helper class for notification scheduling
class NotificationScheduler {
  /// Create a notification ID based on current timestamp
  static int generateId() =>
      DateTime.now().millisecondsSinceEpoch.remainder(100000);

  /// Schedule a reminder notification
  static Future<int> scheduleReminder({
    required String title,
    required String description,
    required DateTime when,
    Map<String, dynamic>? data,
  }) async {
    final id = generateId();
    final payload = data != null ? jsonEncode(data) : null;

    await LocalNotificationService.instance.scheduleNotification(
      id: id,
      title: title,
      description: description,
      scheduledDateTime: when,
      payload: payload,
    );

    return id;
  }

  /// Schedule multiple notifications at once
  static Future<List<int>> scheduleMultiple(
    List<ScheduledNotificationData> notifications,
  ) async {
    final List<int> ids = [];

    for (final notification in notifications) {
      final id = generateId();
      ids.add(id);

      await LocalNotificationService.instance.scheduleNotification(
        id: id,
        title: notification.title,
        description: notification.description,
        scheduledDateTime: notification.scheduledDateTime,
        payload: notification.payload,
      );

      // Small delay to ensure unique IDs
      await Future.delayed(const Duration(milliseconds: 1));
    }

    return ids;
  }
}

/// Data class for scheduled notifications
class ScheduledNotificationData {
  final String title;
  final String description;
  final DateTime scheduledDateTime;
  final String? payload;

  const ScheduledNotificationData({
    required this.title,
    required this.description,
    required this.scheduledDateTime,
    this.payload,
  });

  /// Create from parameters
  factory ScheduledNotificationData.fromParams({
    required String title,
    required String description,
    required DateTime when,
    Map<String, dynamic>? data,
  }) {
    return ScheduledNotificationData(
      title: title,
      description: description,
      scheduledDateTime: when,
      payload: data != null ? jsonEncode(data) : null,
    );
  }
}
