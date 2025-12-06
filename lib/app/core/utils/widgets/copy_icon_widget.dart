import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';

class CopyIconWidget extends StatelessWidget {
  final double size;
  final Color? color;

  const CopyIconWidget({
    super.key,
    this.size = 16,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.copy,
      size: size,
      color: color ?? AppColors.grey40,
    );
  }
}
