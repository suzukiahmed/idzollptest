import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

class CustomExpansionTile extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final String? contentText;
  final IconData? leadingIcon;
  final Color backgroundColor;
  final double titleFontSize;
  final FontWeight titleFontWeight;
  final Color titleColor;
  final TextStyle? titleStyle;
  final double contentFontSize;
  final FontWeight contentFontWeight;
  final Color contentColor;
  final double subtitleFontSize;
  final FontWeight subtitleFontWeight;
  final Color subtitleColor;
  final TextAlign? contentTextAlign;
  final TextDecoration? contentTextDecoration;
  final bool isHtml;

  const CustomExpansionTile({
    super.key,
    this.title,
    this.subtitle,
    this.contentText,
    this.leadingIcon = Icons.info,
    this.backgroundColor = Colors.white,
    this.titleFontSize = 16,
    this.titleFontWeight = FontWeight.w500,
    this.titleColor = Colors.black,
    this.contentFontSize = 14,
    this.contentFontWeight = FontWeight.normal,
    this.contentColor = Colors.black,
    this.subtitleFontSize = 14,
    this.subtitleFontWeight = FontWeight.bold,
    this.subtitleColor = Colors.black,
    this.contentTextAlign,
    this.contentTextDecoration,
    this.titleStyle,
    this.isHtml = false,
  });

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      backgroundColor: backgroundColor,
      collapsedBackgroundColor: backgroundColor,
      leading: Icon(leadingIcon),
      title: Row(
        children: [
          BuildTextWidget(
            title ?? "Instructions", // Default title if not provided
            fontSize: titleFontSize,
            fontWeight: titleFontWeight,
            color: titleColor,
          ),
        ],
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (subtitle != null)
                Column(
                  children: [
                    BuildTextWidget(
                      subtitle!,
                      fontSize: subtitleFontSize,
                      fontWeight: subtitleFontWeight,
                      color: subtitleColor,
                      decoration: TextDecoration.underline,
                    ),
                    const Gap(12)
                  ],
                ),
              if (contentText != null)
                isHtml
                    ? Html(data: contentText)
                    : BuildTextWidget(
                        contentText!,
                        fontSize: contentFontSize,
                        fontWeight: contentFontWeight,
                        color: contentColor,
                        textAlign: contentTextAlign ?? TextAlign.start,
                        decoration: contentTextDecoration,
                      ),
            ],
          ),
        ),
      ],
    );
  }
}
