import 'package:flutter/material.dart';
import 'package:elegant_notification/elegant_notification.dart';
import 'package:elegant_notification/resources/arrays.dart';

void snackbar(BuildContext context, String message,
    {SnackbarType snackType = SnackbarType.neutral,
    String? title,
    Alignment position = Alignment.bottomCenter}) {
  WidgetsBinding.instance.addPostFrameCallback(
    (_) {
      final defaultTitles = {
        SnackbarType.success: "Success",
        SnackbarType.error: "Error",
        SnackbarType.warning: "Warning",
        SnackbarType.info: "Information",
        SnackbarType.neutral: "Notification",
        SnackbarType.custom: "Notification",
      };

      final displayTitle = title ?? defaultTitles[snackType]!;

      // Determine animation type based on position
      AnimationType animationType;
      if (position == Alignment.bottomCenter) {
        animationType = AnimationType.fromBottom;
      } else if (position == Alignment.topCenter) {
        animationType = AnimationType.fromTop;
      } else if (position == Alignment.centerLeft) {
        animationType = AnimationType.fromLeft;
      } else if (position == Alignment.centerRight) {
        animationType = AnimationType.fromRight;
      } else {
        animationType = AnimationType.fromBottom; // Default
      }

      switch (snackType) {
        case SnackbarType.success:
          ElegantNotification.success(
            position: position,
            animation: animationType,
            title: Text(displayTitle),
            description: Text(message),
            notificationMargin: 40,
          ).show(context);
          break;
        case SnackbarType.error:
          ElegantNotification.error(
            position: position,
            animation: animationType,
            animationCurve: Curves.bounceOut,
            title: Text(displayTitle),
            description: Text(message),
            background: Colors.white,
            notificationMargin: 40,
          ).show(context);
          break;
        case SnackbarType.warning:
          ElegantNotification.info(
            position: position,
            animation: animationType,
            title: Text(displayTitle),
            description: Text(message),
            notificationMargin: 40,
          ).show(context);
          break;
        case SnackbarType.info:
          ElegantNotification.info(
            position: position,
            animation: animationType,
            notificationMargin: 40,
            title: Text(displayTitle),
            description: Text(message),
            background: Colors.white,
            progressIndicatorBackground:
                snackbarColorScheme[snackType]!.background,
          ).show(context);
          break;
        default:
          ElegantNotification(
            position: position,
            animation: animationType,
            title: Text(displayTitle),
            description: Text(message),
            notificationMargin: 40,
            background: Colors.white,
            animationCurve: Curves.bounceOut,
            progressIndicatorColor: snackbarColorScheme[snackType]!.text,
            progressIndicatorBackground:
                snackbarColorScheme[snackType]!.background,
            icon: const Icon(Icons.notifications, color: Colors.white),
          ).show(
            context,
          );
      }
    },
  );
}

class SnackbarColors {
  final Color background;
  final Color text;

  SnackbarColors({required this.background, required this.text});
}

Map<SnackbarType, SnackbarColors> snackbarColorScheme = {
  SnackbarType.success: SnackbarColors(
    background: const Color(0xFF4CAF50), // Material Green
    text: Colors.white,
  ),
  SnackbarType.error: SnackbarColors(
    background: const Color(0xFFF44336), // Material Red
    text: Colors.white,
  ),
  SnackbarType.warning: SnackbarColors(
    background: const Color(0xFFFF9800), // Material Orange
    text: Colors.white,
  ),
  SnackbarType.info: SnackbarColors(
    background: const Color(0xFF2196F3), // Material Blue
    text: Colors.white,
  ),
  SnackbarType.neutral: SnackbarColors(
    background: const Color(0xFF607D8B), // Material Blue Grey
    text: Colors.white,
  ),
  SnackbarType.custom: SnackbarColors(
    background: const Color(0xFF9C27B0), // Material Purple
    text: Colors.white,
  ),
};

enum SnackbarType {
  success, // Green color
  error, // Red color
  warning, // Amber or Yellow color
  info, // Blue color (matching primary colors in your app)
  neutral, // Grey color for neutral messages
  custom, // Any other color based on custom needs
}
