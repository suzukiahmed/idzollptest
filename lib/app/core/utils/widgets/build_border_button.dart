import 'package:flutter/material.dart';

import 'build_text_widget.dart';

class BuildBorderButton extends StatelessWidget {
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final String title;
  final double? height;
  final double? width;

  const BuildBorderButton({
    super.key,
    this.color = Colors.red,
    this.textColor = Colors.red,
    required this.onTap,
    this.title = "delete",
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: color,
            width: 1,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 23, vertical: 4),
            child: BuildTextWidget(
              title,
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
