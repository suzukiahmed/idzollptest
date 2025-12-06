import 'package:flutter/material.dart';

import 'build_text_widget.dart';

class BuildChip extends StatelessWidget {
  final Color titleColor;
  final Color backgroundColor;
  final String title;

  const BuildChip({
    super.key,
    this.titleColor = const Color(0xFFFFD700), // Assuming AppColors.yellow100
    this.backgroundColor = const Color(0xFFFFE5B4), // Assuming AppColors.yellow20
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(18),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 8,
      ),
      child: BuildTextWidget(
        title,
        color: titleColor,
      ),
    );
  }
}
