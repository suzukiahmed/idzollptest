import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

void buildAlertDialog(
  BuildContext context, {
  required String title,
  required String content,
  Color bgColor = Colors.black87,
  Color textColor = AppColors.light100,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        backgroundColor: bgColor, // Set the background color to light black
        title: BuildTextWidget(
          title,
          color: textColor,
        ),
        content: BuildTextWidget(
          content,
          color: textColor,
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.pop(
                  context); // Close the dialog when the button is pressed
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: BuildTextWidget(
                'OK',
                color: AppColors.blue80,
              ),
            ),
          ),
        ],
      );
    },
  );
}
