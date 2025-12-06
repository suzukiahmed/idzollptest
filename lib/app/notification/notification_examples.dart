// import 'package:flutter/foundation.dart';
// import 'package:idzo_lite/app/notification/notification_helper.dart';

// /// Example usage of the local notification system
// ///
// /// This file demonstrates how to use the notification features
// /// with title, description, and scheduling time from parameters.
// class NotificationExamples {
//   /// Example 1: Schedule a simple notification with parameters
//   ///
//   /// Usage in your code:
//   /// ```dart
//   /// await NotificationExamples.scheduleBasicNotification(
//   ///   title: "Order Ready",
//   ///   description: "Your order #12345 is ready for pickup",
//   ///   when: DateTime.now().add(Duration(minutes: 30)),
//   /// );
//   /// ```
//   static Future<void> scheduleBasicNotification({
//     required String title,
//     required String description,
//     required DateTime when,
//   }) async {
//     if (kIsWeb) {
//       debugPrint('Notifications not supported on web platform');
//       return;
//     }

//     final notificationId = await NotificationHelper.scheduleNotification(
//       title: title,
//       description: description,
//       scheduledTime: when,
//     );

//     if (notificationId != null) {
//       debugPrint(
//           'Successfully scheduled notification with ID: $notificationId');
//     } else {
//       debugPrint('Failed to schedule notification');
//     }
//   }

//   /// Example 2: Schedule notification with extra data
//   ///
//   /// Usage:
//   /// ```dart
//   /// await NotificationExamples.scheduleWithData(
//   ///   title: "Payment Due",
//   ///   description: "Your payment of \$99.99 is due tomorrow",
//   ///   when: DateTime(2025, 10, 9, 10, 0), // Oct 9, 2025 at 10:00 AM
//   ///   data: {'orderId': '12345', 'amount': 99.99, 'type': 'payment'},
//   /// );
//   /// ```
//   static Future<void> scheduleWithData({
//     required String title,
//     required String description,
//     required DateTime when,
//     Map<String, dynamic>? data,
//   }) async {
//     if (kIsWeb) return;

//     final notificationId = await NotificationHelper.scheduleNotification(
//       title: title,
//       description: description,
//       scheduledTime: when,
//       extraData: data,
//     );

//     debugPrint('Notification scheduled with ID: $notificationId, data: $data');
//   }

//   /// Example 3: Schedule multiple notifications from a list of parameters
//   ///
//   /// Usage:
//   /// ```dart
//   /// final notifications = [
//   ///   {'title': 'Meeting 1', 'desc': 'Daily standup', 'time': DateTime.now().add(Duration(hours: 1))},
//   ///   {'title': 'Meeting 2', 'desc': 'Project review', 'time': DateTime.now().add(Duration(hours: 3))},
//   /// ];
//   ///
//   /// await NotificationExamples.scheduleMultipleFromParams(notifications);
//   /// ```
//   static Future<void> scheduleMultipleFromParams(
//     List<Map<String, dynamic>> notificationParams,
//   ) async {
//     if (kIsWeb) return;

//     final List<NotificationData> notifications = [];

//     for (final params in notificationParams) {
//       if (params.containsKey('title') &&
//           params.containsKey('description') &&
//           params.containsKey('scheduledTime')) {
//         notifications.add(NotificationData(
//           title: params['title'] as String,
//           description: params['description'] as String,
//           scheduledTime: params['scheduledTime'] as DateTime,
//           extraData: params['extraData'] as Map<String, dynamic>?,
//         ));
//       }
//     }

//     final ids = await NotificationHelper.scheduleMultiple(notifications);
//     debugPrint('Scheduled ${ids.length} notifications with IDs: $ids');
//   }

//   /// Example 4: Real-world use cases

//   /// Schedule order pickup notification
//   static Future<int?> scheduleOrderPickup({
//     required String orderNumber,
//     required String customerName,
//     required DateTime pickupTime,
//   }) async {
//     return await NotificationHelper.scheduleNotification(
//       title: "Order Ready for Pickup",
//       description: "Order #$orderNumber for $customerName is ready",
//       scheduledTime: pickupTime,
//       extraData: {
//         'type': 'order_pickup',
//         'order_number': orderNumber,
//         'customer_name': customerName,
//       },
//     );
//   }

//   /// Schedule appointment reminder
//   static Future<int?> scheduleAppointmentReminder({
//     required String doctorName,
//     required String appointmentType,
//     required DateTime appointmentTime,
//   }) async {
//     // Schedule 1 hour before appointment
//     final reminderTime = appointmentTime.subtract(const Duration(hours: 1));

//     return await NotificationHelper.scheduleNotification(
//       title: "Appointment Reminder",
//       description: "$appointmentType with Dr. $doctorName in 1 hour",
//       scheduledTime: reminderTime,
//       extraData: {
//         'type': 'appointment',
//         'doctor': doctorName,
//         'appointment_type': appointmentType,
//         'appointment_time': appointmentTime.toIso8601String(),
//       },
//     );
//   }

//   /// Schedule medication reminder
//   static Future<int?> scheduleMedicationReminder({
//     required String medicationName,
//     required String dosage,
//     required DateTime reminderTime,
//   }) async {
//     return await NotificationHelper.scheduleNotification(
//       title: "Medication Reminder",
//       description: "Time to take $medicationName ($dosage)",
//       scheduledTime: reminderTime,
//       extraData: {
//         'type': 'medication',
//         'medication_name': medicationName,
//         'dosage': dosage,
//       },
//     );
//   }

//   /// Schedule delivery notification
//   static Future<int?> scheduleDeliveryNotification({
//     required String trackingNumber,
//     required String deliveryAddress,
//     required DateTime estimatedDeliveryTime,
//   }) async {
//     return await NotificationHelper.scheduleNotification(
//       title: "Package Delivery",
//       description: "Your package will be delivered to $deliveryAddress",
//       scheduledTime:
//           estimatedDeliveryTime.subtract(const Duration(minutes: 30)),
//       extraData: {
//         'type': 'delivery',
//         'tracking_number': trackingNumber,
//         'address': deliveryAddress,
//         'estimated_time': estimatedDeliveryTime.toIso8601String(),
//       },
//     );
//   }

//   /// Example 5: Using notification templates

//   /// Create meeting reminders using template
//   static Future<void> createMeetingReminders() async {
//     final meetings = [
//       NotificationTemplates.meeting(
//         meetingTitle: "Daily Standup",
//         startTime: DateTime.now().add(const Duration(hours: 1)),
//         location: "Conference Room A",
//       ),
//       NotificationTemplates.meeting(
//         meetingTitle: "Sprint Planning",
//         startTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
//         location: "Virtual Meeting",
//       ),
//     ];

//     final ids = await NotificationHelper.scheduleMultiple(meetings);
//     debugPrint('Created ${ids.length} meeting reminders');
//   }

//   /// Create deadline reminders using template
//   static Future<void> createDeadlineReminders() async {
//     final deadlines = [
//       NotificationTemplates.deadline(
//         taskName: "Submit Project Report",
//         dueDate: DateTime.now().add(const Duration(days: 2)),
//         reminderBefore: const Duration(hours: 2),
//       ),
//       NotificationTemplates.deadline(
//         taskName: "Complete Code Review",
//         dueDate: DateTime.now().add(const Duration(hours: 8)),
//         reminderBefore: const Duration(minutes: 30),
//       ),
//     ];

//     final ids = await NotificationHelper.scheduleMultiple(deadlines);
//     debugPrint('Created ${ids.length} deadline reminders');
//   }

//   /// Example 6: Utility functions

//   /// Show notification status
//   static Future<void> showNotificationStatus() async {
//     final isEnabled = await NotificationHelper.areNotificationsEnabled();
//     final pendingCount = await NotificationHelper.getPendingCount();

//     debugPrint('Notifications enabled: $isEnabled');
//     debugPrint('Pending notifications: $pendingCount');
//   }

//   /// Cancel all notifications and show confirmation
//   static Future<void> clearAllNotifications() async {
//     final pendingCount = await NotificationHelper.getPendingCount();
//     await NotificationHelper.cancelAll();

//     debugPrint('Cancelled $pendingCount notifications');

//     // Show immediate confirmation
//     await NotificationHelper.showNow(
//       title: "Notifications Cleared",
//       description:
//           "All $pendingCount pending notifications have been cancelled",
//     );
//   }

//   /// Example of daily reminder setup
//   static Future<void> setupDailyReminders() async {
//     // Morning reminder
//     await NotificationHelper.createDailyReminder(
//       title: "Good Morning!",
//       description: "Start your day with a positive attitude",
//       hour: 8,
//       minute: 0,
//       extraData: {'type': 'daily_motivation', 'time': 'morning'},
//     );

//     // Evening reminder
//     await NotificationHelper.createDailyReminder(
//       title: "Day Reflection",
//       description: "Take a moment to reflect on your day",
//       hour: 20,
//       minute: 0,
//       extraData: {'type': 'daily_reflection', 'time': 'evening'},
//     );
//   }
// }

// /// Example widget showing how to integrate notifications in UI
// class NotificationUI {
//   /// Example: Schedule notification from user input
//   static Future<void> scheduleFromUserInput({
//     required String userTitle,
//     required String userDescription,
//     required DateTime userSelectedTime,
//     Map<String, dynamic>? additionalData,
//   }) async {
//     // Validate inputs
//     if (userTitle.isEmpty || userDescription.isEmpty) {
//       debugPrint('Title and description cannot be empty');
//       return;
//     }

//     if (userSelectedTime.isBefore(DateTime.now())) {
//       debugPrint('Cannot schedule notification in the past');
//       return;
//     }

//     // Schedule the notification
//     final id = await NotificationHelper.scheduleNotification(
//       title: userTitle,
//       description: userDescription,
//       scheduledTime: userSelectedTime,
//       extraData: additionalData,
//     );

//     if (id != null) {
//       debugPrint('Notification scheduled successfully with ID: $id');
//       // You can save this ID to cancel later if needed
//     }
//   }

//   /// Example: Quick action buttons for common notifications
//   static Future<void> scheduleQuickReminder(String reminderType) async {
//     switch (reminderType) {
//       case 'break':
//         await NotificationHelper.scheduleNotificationAfter(
//           title: "Take a Break",
//           description: "You've been working hard. Time for a short break!",
//           delay: const Duration(minutes: 30),
//         );
//         break;

//       case 'water':
//         await NotificationHelper.scheduleNotificationAfter(
//           title: "Drink Water",
//           description: "Stay hydrated! Drink a glass of water.",
//           delay: const Duration(hours: 1),
//         );
//         break;

//       case 'exercise':
//         await NotificationHelper.scheduleNotificationAfter(
//           title: "Exercise Time",
//           description: "Time for some physical activity!",
//           delay: const Duration(hours: 2),
//         );
//         break;

//       default:
//         debugPrint('Unknown reminder type: $reminderType');
//     }
//   }
// }
