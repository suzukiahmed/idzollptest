import 'package:flutter/material.dart';

class CustomSelectableTextWidget extends StatelessWidget {
  final String data;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign textAlign;
  final double? height;
  final int? maxLines;
  final TextOverflow? textOverflow;
  final TextDecoration? decoration;

  const CustomSelectableTextWidget(
    this.data, {
    super.key,
    this.fontSize = 14,
    this.fontWeight = FontWeight.normal,
    this.color = Colors.black,
    this.textAlign = TextAlign.center,
    this.height,
    this.maxLines,
    this.textOverflow,
    this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    return SelectableText(
      data,
      textAlign: textAlign,
      maxLines: maxLines,
      style: TextStyle(
        height: height,
        decoration: decoration,
        color: color,
        fontSize: fontSize * 0.8,
        fontWeight: fontWeight,
      ),
    );
  }
}
