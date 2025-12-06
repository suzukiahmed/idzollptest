import 'package:flutter/material.dart';

void buildSnackbar(
  BuildContext context,
  String message, {
  SnackbarType snackType = SnackbarType.neutral,
}) {
  WidgetsBinding.instance.addPostFrameCallback(
    (_) => ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(color: snackbarColorScheme[snackType]!.text),
        ),
        backgroundColor: snackbarColorScheme[snackType]!.background,
        // margin: const EdgeInsets.fromLTRB(8, 0, 8, 0),
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
      ),
    ),
  );
}

class SnackbarColors {
  final Color background;
  final Color text;

  SnackbarColors({required this.background, required this.text});
}

Map<SnackbarType, SnackbarColors> snackbarColorScheme = {
  SnackbarType.success: SnackbarColors(
    background: Colors.green,
    text: Colors.white,
  ),
  SnackbarType.error: SnackbarColors(
    background: Colors.red,
    text: Colors.white,
  ),
  SnackbarType.warning: SnackbarColors(
    background: Colors.amber,
    text: Colors.black,
  ),
  SnackbarType.info: SnackbarColors(
    background: const Color(0xFF5097d1), // Your app's primary blue1 color
    text: Colors.white,
  ),
  SnackbarType.neutral: SnackbarColors(
    background: Colors.grey,
    text: Colors.white,
  ),
  SnackbarType.custom: SnackbarColors(
    background: Colors.purple,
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
