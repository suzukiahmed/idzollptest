import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class BuildSelectableText extends StatelessWidget {
  final String data;
  final double fontSize;
  final FontWeight fontWeight;
  final Color color;
  final TextAlign textAlign;
  final double? height;
  final int? maxLines;
  final TextOverflow? textOverflow;
  final TextDecoration? decoration;

  const BuildSelectableText(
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
      // overflow: textOverflow,
      maxLines: maxLines,
      style: GoogleFonts.inter(
        height: height,
        decoration: decoration,
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}
