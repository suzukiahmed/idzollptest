import 'dart:convert';
import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service responsible for handling Firebase Cloud Messaging (FCM) notifications.
///
/// This service:
/// - Sets up Firebase Cloud Messaging
/// - Handles foreground, background, and terminated state notifications
/// - Initializes the local notification channel for Android
/// - Provides methods to request notification permissions
/// - Handles FCM token refreshes
class NotificationService {
  // Private constructor
  NotificationService._();

  // Singleton instance
  static final NotificationService _instance = NotificationService._();

  // Getter for the singleton instance
  static NotificationService get instance => _instance;

  // Firebase Messaging instance
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;

  // Flutter Local Notifications Plugin for foreground notifications
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Stream controller for notification taps
  final notificationStreamController = ValueNotifier<RemoteMessage?>(null);

  // Android notification channel
  AndroidNotificationChannel? _androidChannel;

  /// Initialize the notification service (iOS and Android only)
  Future<void> initialize() async {
    if (kIsWeb) {
      // Skip notification initialization on web
      return;
    }

    await _setupForegroundNotifications();
    await _setupNotificationHandlers();
    await _getInitialMessage();
  }

  /// Setup foreground notification display (iOS and Android only)
  Future<void> _setupForegroundNotifications() async {
    // Setup Android notification channel
    if (Platform.isAndroid) {
      _androidChannel = const AndroidNotificationChannel(
        'high_importance_channel',
        'High Importance Notifications',
        description: 'This channel is used for important notifications.',
        importance: Importance.high,
        enableVibration: true,
      );

      // Create the Android notification channel
      await _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_androidChannel!);
    }

    // Initialize the local notifications plugin for both iOS and Android
    const initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings();
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Handle notification taps here
        debugPrint('Notification clicked: ${response.payload}');
        if (response.payload != null) {
          final payloadData = json.decode(response.payload!);
          // Handle the payload data here based on your app's requirements
          notificationStreamController.value = RemoteMessage(data: payloadData);
        }
      },
    );
  }

  /// Setup notification handlers for different app states
  Future<void> _setupNotificationHandlers() async {
    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      if (message.notification != null) {
        debugPrint(
            'Message also contained a notification: ${message.notification}');
        _showForegroundNotification(message);
      }
    });

    // Handle when the app is opened from a background state
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint(
          'A notification was clicked when the app was in the background!');
      notificationStreamController.value = message;
    });
  }

  /// Get any initial message that opened the app from terminated state
  Future<void> _getInitialMessage() async {
    // Handle when the app is launched from terminated state
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      debugPrint('App opened from terminated state with notification');
      // Set a slight delay to ensure app is initialized
      Future.delayed(const Duration(seconds: 1), () {
        notificationStreamController.value = initialMessage;
      });
    }
  }

  /// Shows a foreground notification when the app is open (iOS and Android only)
  void _showForegroundNotification(RemoteMessage message) {
    RemoteNotification? notification = message.notification;

    if (notification != null && Platform.isAndroid && _androidChannel != null) {
      _flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _androidChannel!.id,
            _androidChannel!.name,
            channelDescription: _androidChannel!.description,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        payload: json.encode(message.data),
      );
    }
  }

  /// Request notification permissions from the user (iOS and Android only)
  Future<bool> requestPermission() async {
    if (kIsWeb) {
      // Skip permission request on web
      return false;
    }

    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    debugPrint('User granted permission: ${settings.authorizationStatus}');

    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  /// Get the FCM token for this device (iOS and Android only)
  Future<String?> getToken() async {
    if (kIsWeb) {
      // Skip token retrieval on web
      return null;
    }
    return await _firebaseMessaging.getToken();
  }

  /// Subscribe to a topic for topic-based notifications (iOS and Android only)
  Future<void> subscribeToTopic(String topic) async {
    if (kIsWeb) {
      // Skip topic subscription on web
      return;
    }
    await _firebaseMessaging.subscribeToTopic(topic);
  }

  /// Unsubscribe from a topic (iOS and Android only)
  Future<void> unsubscribeFromTopic(String topic) async {
    if (kIsWeb) {
      // Skip topic unsubscription on web
      return;
    }
    await _firebaseMessaging.unsubscribeFromTopic(topic);
  }

  /// Set a message handler for background notifications
  void setupBackgroundHandler() {
    // This is set outside the class as a top-level function
    // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
}

/// Handle background messages (must be a top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Need to initialize Firebase here for background handling
  // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint("Handling a background message: ${message.messageId}");
  // You can do background processing here if needed
}
