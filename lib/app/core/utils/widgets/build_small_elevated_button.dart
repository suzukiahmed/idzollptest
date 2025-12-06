import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';

import 'build_text_widget.dart';

class BuildSmallElevatedButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Color backgroundColor;
  final String title;
  final Color titleColor;
  final double fontSize;
  final OutlinedBorder? shape;
  final bool isLoading;
  final Widget? child;

  const BuildSmallElevatedButton({
    super.key,
    required this.onPressed,
    this.backgroundColor =
        AppColors.primaryColor, // Assuming 'blue2' refers to Colors.blue
    required this.title,
    this.titleColor = Colors.white,
    this.fontSize = 10,
    this.shape,
    this.isLoading = false,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Padding(
        padding: const EdgeInsets.only(left: 6.0, right: 6, top: 3, bottom: 3),
        child: Card(
          shape: shape,
          color: backgroundColor,
          child: Padding(
            padding:
                const EdgeInsets.only(left: 12, right: 12, top: 5, bottom: 5),
            child: child ??
                (isLoading
                    ? const SizedBox(
                        height: 10,
                        width: 10,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : BuildTextWidget(
                        title,
                        color: titleColor,
                        fontSize: fontSize,
                      )),
          ),
        ),
      ),
    );
  }
}
