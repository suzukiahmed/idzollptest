# Local Notifications Implementation Guide

This guide explains how to use the new local notification system in your Flutter app. The implementation supports scheduling notifications with custom title, description, and time - all excluding web platform as requested.

## 🚀 Features

- ✅ **Platform-specific** - Automatically excludes web platform (`if (!kIsWeb)`)
- ✅ **Custom Title & Description** - Set notification title and message from parameters
- ✅ **Scheduled Notifications** - Schedule notifications for specific date/time
- ✅ **Immediate Notifications** - Show notifications instantly
- ✅ **Payload Support** - Pass custom data with notifications
- ✅ **Easy-to-use Helper Classes** - Simple API for common use cases

## 📁 Files Added

1. **`local_notification_service.dart`** - Core service for local notifications
2. **`notification_helper.dart`** - Simplified API for easy usage
3. **`notification_examples.dart`** - Usage examples and templates

## 🛠 Setup

### Dependencies Added

```yaml
timezone: ^0.10.0 # Already added to pubspec.yaml
```

### Initialization

The service is automatically initialized in `main.dart` for non-web platforms:

```dart
// Already added in main.dart
if (!kIsWeb) {
  await LocalNotificationService.instance.initialize(
    onNotificationTap: (payload) {
      debugPrint("Local notification tapped with payload: $payload");
    },
  );
}
```

## 📱 Usage Examples

### 1. Basic Scheduled Notification

```dart
import 'package:idzo_lite/app/notification/notification_helper.dart';

// Schedule a notification with title, description, and time
final notificationId = await NotificationHelper.scheduleNotification(
  title: "Order Ready",                    // Your custom title
  description: "Your order #12345 is ready for pickup",  // Your custom description
  scheduledTime: DateTime.now().add(Duration(minutes: 30)),  // Your custom time
);

print('Scheduled notification ID: $notificationId');
```

### 2. Notification with Extra Data

```dart
await NotificationHelper.scheduleNotification(
  title: "Payment Due",
  description: "Your payment of \$99.99 is due tomorrow",
  scheduledTime: DateTime(2025, 10, 9, 10, 0), // Oct 9, 2025 at 10:00 AM
  extraData: {
    'orderId': '12345',
    'amount': 99.99,
    'type': 'payment'
  },
);
```

### 3. Schedule Multiple Notifications

```dart
final notifications = [
  NotificationData(
    title: "Meeting Reminder",
    description: "Daily standup in 5 minutes",
    scheduledTime: DateTime.now().add(Duration(minutes: 5)),
  ),
  NotificationData(
    title: "Lunch Break",
    description: "Time for lunch!",
    scheduledTime: DateTime.now().add(Duration(hours: 2)),
  ),
];

final ids = await NotificationHelper.scheduleMultiple(notifications);
print('Scheduled ${ids.length} notifications');
```

### 4. Immediate Notification

```dart
await NotificationHelper.showNow(
  title: "Order Confirmed",
  description: "Your order has been successfully placed",
  extraData: {'orderId': '12345'},
);
```

### 5. Schedule with Delay

```dart
await NotificationHelper.scheduleNotificationAfter(
  title: "Break Reminder",
  description: "Take a 15-minute break",
  delay: Duration(hours: 2),
);
```

## 🏗 Real-World Examples

### Order Management

```dart
// When order is ready for pickup
await NotificationExamples.scheduleOrderPickup(
  orderNumber: "ORD-001",
  customerName: "John Doe",
  pickupTime: DateTime.now().add(Duration(minutes: 20)),
);
```

### Appointment Reminders

```dart
// 1 hour before appointment
await NotificationExamples.scheduleAppointmentReminder(
  doctorName: "Smith",
  appointmentType: "Checkup",
  appointmentTime: DateTime(2025, 10, 9, 14, 30),
);
```

### Medication Reminders

```dart
await NotificationExamples.scheduleMedicationReminder(
  medicationName: "Vitamin D",
  dosage: "1 tablet",
  reminderTime: DateTime.now().add(Duration(hours: 8)),
);
```

### Daily Reminders

```dart
// Set daily reminder at 9 AM
await NotificationHelper.createDailyReminder(
  title: "Daily Standup",
  description: "Team meeting starts now",
  hour: 9,
  minute: 0,
);
```

## 🎯 Using with Parameters

### From Function Parameters

```dart
Future<void> scheduleCustomNotification({
  required String messageTitle,      // Your title parameter
  required String messageDescription, // Your description parameter
  required DateTime notificationTime, // Your time parameter
  Map<String, dynamic>? extraInfo,   // Optional extra data
}) async {
  // Platform check (automatically handled by helper)
  final id = await NotificationHelper.scheduleNotification(
    title: messageTitle,
    description: messageDescription,
    scheduledTime: notificationTime,
    extraData: extraInfo,
  );

  if (id != null) {
    print('Notification scheduled with ID: $id');
  }
}

// Usage
await scheduleCustomNotification(
  messageTitle: "Custom Title",
  messageDescription: "Custom message body",
  notificationTime: DateTime.now().add(Duration(minutes: 15)),
  extraInfo: {'userId': '123', 'type': 'reminder'},
);
```

### From User Input

```dart
// From form or user interface
await NotificationHelper.scheduleNotification(
  title: titleController.text,           // From TextField
  description: descriptionController.text, // From TextField
  scheduledTime: selectedDateTime,         // From DateTimePicker
  extraData: {
    'source': 'user_input',
    'category': selectedCategory,
  },
);
```

## 🔧 Management Functions

### Cancel Notifications

```dart
// Cancel specific notification
await NotificationHelper.cancelNotification(notificationId);

// Cancel all notifications
await NotificationHelper.cancelAll();
```

### Check Status

```dart
// Check if notifications are enabled
bool isEnabled = await NotificationHelper.areNotificationsEnabled();

// Get pending notification count
int count = await NotificationHelper.getPendingCount();
print('You have $count pending notifications');
```

## 📋 Notification Templates

### Using Pre-built Templates

```dart
// Meeting template
final meetingNotification = NotificationTemplates.meeting(
  meetingTitle: "Project Review",
  startTime: DateTime.now().add(Duration(hours: 1)),
  location: "Conference Room A",
);

// Deadline template
final deadlineNotification = NotificationTemplates.deadline(
  taskName: "Submit Report",
  dueDate: DateTime.now().add(Duration(days: 1)),
  reminderBefore: Duration(hours: 2),
);

// Schedule them
await NotificationHelper.scheduleMultiple([
  meetingNotification,
  deadlineNotification,
]);
```

## ⚠️ Platform Notes

- **Web Platform**: Automatically excluded - no notifications will be scheduled
- **Android**: Requires notification permissions (automatically requested)
- **iOS**: Requires notification permissions (automatically requested)
- **Background**: Notifications work even when app is closed

## 🐛 Troubleshooting

### Notifications Not Showing

1. Check if notifications are enabled: `NotificationHelper.areNotificationsEnabled()`
2. Verify the scheduled time is in the future
3. Check device notification settings

### Permission Issues

```dart
// Check and request permissions
bool enabled = await NotificationHelper.areNotificationsEnabled();
if (!enabled) {
  // Show user message to enable notifications in device settings
  print('Please enable notifications in device settings');
}
```

### Debugging

```dart
// Check pending notifications
final pending = await LocalNotificationService.instance.getPendingNotifications();
for (final notification in pending) {
  print('Pending: ${notification.title} at ${notification.body}');
}
```

## 📝 Complete Example

```dart
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/notification/notification_helper.dart';

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _selectedDateTime = DateTime.now().add(Duration(minutes: 5));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Schedule Notification')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: 'Description'),
            ),
            SizedBox(height: 20),
            Text('Selected Time: ${_selectedDateTime.toString()}'),
            ElevatedButton(
              onPressed: () async {
                // Your custom notification with parameters
                final id = await NotificationHelper.scheduleNotification(
                  title: _titleController.text,
                  description: _descriptionController.text,
                  scheduledTime: _selectedDateTime,
                  extraData: {
                    'source': 'user_app',
                    'timestamp': DateTime.now().toIso8601String(),
                  },
                );

                if (id != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Notification scheduled with ID: $id')),
                  );
                }
              },
              child: Text('Schedule Notification'),
            ),
          ],
        ),
      ),
    );
  }
}
```

This implementation provides exactly what you requested:

- ✅ Platform check (`if platform != web`)
- ✅ Custom title from parameters
- ✅ Custom description from parameters
- ✅ Custom time from parameters
- ✅ Easy-to-use API
- ✅ Comprehensive examples
