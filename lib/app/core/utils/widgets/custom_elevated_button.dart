import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class CustomElevatedButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? buttonColor;
  final Color? textColor;
  final double? elevation;
  final double? borderRadius;
  final double? paddingHorizontal;
  final double? paddingVertical;
  final Widget? icon;

  final FontWeight fontWeight;
  final Color color;
  final TextAlign textAlign;
  final double? height;
  final int? maxLines;
  final TextOverflow? textOverflow;
  final TextDecoration? decoration;
  final double fontSize;
  final BoxConstraints? constraints;
  final bool isLoading;
  final Widget? child;
  const CustomElevatedButton(
      {super.key,
      required this.text,
      required this.onPressed,
      this.buttonColor,
      this.textColor,
      this.elevation,
      this.borderRadius,
      this.constraints,
      this.isLoading = false,
      this.paddingHorizontal,
      this.paddingVertical,
      this.fontSize = 14,
      this.fontWeight = FontWeight.w500,
      this.color = Colors.white,
      this.textAlign = TextAlign.center,
      this.height,
      this.maxLines,
      this.textOverflow,
      this.decoration,
      this.icon,
      this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: elevation ?? 2.0,
          backgroundColor: buttonColor ?? AppColors.primaryColor,
          foregroundColor: textColor ?? Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius ?? 8.0),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: paddingHorizontal ?? 16.0,
            vertical: paddingVertical ?? 12.0,
          ),
        ),
        child: isLoading
            ? LoadingAnimationWidget.stretchedDots(
                color: color,
                size: 20,
              )
            : child ??
                (icon == null
                    ? BuildTextWidget(
                        text,
                        fontWeight: fontWeight,
                        fontSize: fontSize,
                        color: color,
                        decoration: decoration,
                        maxLines: maxLines,
                        textAlign: textAlign,
                        textOverflow: textOverflow,
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          icon!,
                          const SizedBox(width: 8),
                          BuildTextWidget(
                            text,
                            fontWeight: fontWeight,
                            fontSize: fontSize,
                            color: color,
                            decoration: decoration,
                            maxLines: maxLines,
                            textAlign: textAlign,
                            textOverflow: textOverflow,
                          ),
                        ],
                      )),
      ),
    );
  }
}
