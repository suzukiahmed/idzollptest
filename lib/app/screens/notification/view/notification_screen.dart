import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  // Sample notification data
  final List<NotificationItem> _notifications = [
    // NotificationItem(
    //   id: '1',
    //   title: 'New Message',
    //   message: 'You have received a new message from John Doe',
    //   time: DateTime.now().subtract(const Duration(minutes: 5)),
    //   isRead: false,
    //   type: NotificationType.message,
    // ),
    // NotificationItem(
    //   id: '2',
    //   title: 'System Update',
    //   message: 'A new version of the app is available. Please update.',
    //   time: DateTime.now().subtract(const Duration(hours: 2)),
    //   isRead: true,
    //   type: NotificationType.system,
    // ),
    // NotificationItem(
    //   id: '3',
    //   title: 'Payment Successful',
    //   message: 'Your payment of \$50.00 has been processed successfully',
    //   time: DateTime.now().subtract(const Duration(days: 1)),
    //   isRead: false,
    //   type: NotificationType.payment,
    // ),
    // NotificationItem(
    //   id: '4',
    //   title: 'Appointment Reminder',
    //   message: 'You have an appointment scheduled for tomorrow at 10:00 AM',
    //   time: DateTime.now().subtract(const Duration(days: 2)),
    //   isRead: true,
    //   type: NotificationType.reminder,
    // ),
  ];

  bool get hasNotifications => _notifications.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainScaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.light100,
        elevation: 0,
        centerTitle: true,
        title: const BuildTextWidget(
          'Notifications',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.blackText,
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Implement mark all as read functionality
              // You could add a provider to manage this state

              
            },
            icon: const Icon(
              Icons.done_all,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
      body: hasNotifications
          ? ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _notifications.length,
              itemBuilder: (context, index) {
                final notification = _notifications[index];
                return NotificationCard(
                  notification: notification,
                  onTap: () {
                    // Handle notification tap
                    // Mark as read and navigate to relevant screen
                  },
                );
              },
            )
          : const EmptyNotificationState(),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final NotificationItem notification;
  final VoidCallback onTap;

  const NotificationCard({
    Key? key,
    required this.notification,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: AppColors.borderGrey.withOpacity(0.5),
            width: 1,
          ),
        ),
        color: notification.isRead
            ? AppColors.light100
            : AppColors.lightBlue2.withOpacity(0.3),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNotificationIcon(),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BuildTextWidget(
                        notification.title,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: AppColors.blackText,
                        textAlign: TextAlign.left,
                      ),
                      const SizedBox(height: 4),
                      BuildTextWidget(
                        notification.message,
                        fontWeight: FontWeight.normal,
                        fontSize: 14,
                        color: AppColors.dark50,
                        textAlign: TextAlign.left,
                        maxLines: 2,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      BuildTextWidget(
                        _formatTimeAgo(notification.time),
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        color: AppColors.dark25,
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),
                ),
                if (!notification.isRead)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryColor,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationIcon() {
    IconData iconData;
    Color backgroundColor;
    Color iconColor;

    switch (notification.type) {
      case NotificationType.message:
        iconData = Icons.message;
        backgroundColor = AppColors.blue20;
        iconColor = AppColors.blue100;
        break;
      case NotificationType.system:
        iconData = Icons.system_update;
        backgroundColor = AppColors.violet20;
        iconColor = AppColors.violet100;
        break;
      case NotificationType.payment:
        iconData = Icons.payment;
        backgroundColor = AppColors.green20;
        iconColor = AppColors.green100;
        break;
      case NotificationType.reminder:
        iconData = Icons.calendar_today;
        backgroundColor = AppColors.yellow20;
        iconColor = AppColors.yellow100;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        iconData,
        size: 24,
        color: iconColor,
      ),
    );
  }

  String _formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    } else {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    }
  }
}

class EmptyNotificationState extends StatelessWidget {
  const EmptyNotificationState({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.lightBlue.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              size: 48,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: 24),
          const BuildTextWidget(
            'No Notifications',
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.blackText,
          ),
          const SizedBox(height: 8),
          const BuildTextWidget(
            'You don\'t have any notifications at the moment.',
            fontSize: 16,
            color: AppColors.dark25,
          ),
        ],
      ),
    );
  }
}

enum NotificationType { message, system, payment, reminder }

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final bool isRead;
  final NotificationType type;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    required this.isRead,
    required this.type,
  });
}
