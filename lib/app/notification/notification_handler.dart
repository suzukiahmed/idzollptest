import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/notification/notification_service.dart';

/// A widget that listens for notification clicks and navigates accordingly.
///
/// This widget wraps your app's content and provides notification handling:
/// - Listens for notification clicks in any app state (foreground, background, terminated)
/// - Processes notification data and navigates to the appropriate screen
/// - Can be customized to handle different notification types
class NotificationHandler extends StatefulWidget {
  final Widget child;

  const NotificationHandler({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<NotificationHandler> createState() => _NotificationHandlerState();
}

class _NotificationHandlerState extends State<NotificationHandler> {
  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
  }

  void _setupNotificationListener() {
    // Listen to the ValueNotifier in the NotificationService
    NotificationService.instance.notificationStreamController.addListener(() {
      final message =
          NotificationService.instance.notificationStreamController.value;
      if (message != null) {
        _handleNotification(message);
      }
    });
  }

  void _handleNotification(RemoteMessage message) {
    // Extract notification data
    final Map<String, dynamic> data = message.data;

    debugPrint('Handling notification: ${message.notification?.title}');
    debugPrint('Notification data: $data');

    // Check for notification type and navigate accordingly
    // For example, if you have different types of notifications:
    if (data.containsKey('type')) {
      final String notificationType = data['type'] as String;

      switch (notificationType) {
        case 'message':
          // Navigate to message screen
          // Navigator.of(context).pushNamed('/messages', arguments: data);
          _showNotificationDialog(
            'New Message',
            message.notification?.body ?? 'You have a new message',
            data,
          );
          break;

        case 'reminder':
          // Navigate to reminder details
          // Navigator.of(context).pushNamed('/reminder', arguments: data);
          _showNotificationDialog(
            'Reminder',
            message.notification?.body ?? 'You have a reminder',
            data,
          );
          break;

        default:
          // Handle general notification
          _showNotificationDialog(
            message.notification?.title ?? 'Notification',
            message.notification?.body ?? 'You have a new notification',
            data,
          );
      }
    } else {
      // Default handling for notifications without type
      _showNotificationDialog(
        message.notification?.title ?? 'Notification',
        message.notification?.body ?? 'You have a new notification',
        data,
      );
    }
  }

  Future<void> _showNotificationDialog(
      String title, String body, Map<String, dynamic> data) async {
    // Only show dialog if context is available and mounted
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
          if (data.containsKey('actionUrl') || data.containsKey('action_url'))
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Handle action URL or specific navigation
                final actionUrl = data['actionUrl'] ?? data['action_url'];
                debugPrint('Action URL: $actionUrl');

                // TODO: Implement deep linking or navigation based on action URL
              },
              child: const Text('View'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
