import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

class BuildStepWidget extends StatelessWidget {
  final String title;
  final String date;
  final bool isCompleted;
  final int stepNumber;
  final Widget? content;
  final bool isLast;
  final double contentHeight; // Default height for content
  final Function()? onTap;

  const BuildStepWidget({
    Key? key,
    required this.title,
    required this.date,
    required this.isCompleted,
    required this.stepNumber,
    this.content,
    this.contentHeight = 50.0, // Allow customization of content height
    this.isLast = false,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? const Color(0xFF4CAF50)
                    : const Color(0xFF9E9E9E),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12,
                    )
                  : Center(
                      child: BuildTextWidget(
                        stepNumber.toString(),
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            if (!isLast)
              Padding(
                padding: const EdgeInsets.only(bottom: 5.0),
                child: Container(
                  width: 1.5,
                  height: content != null ? contentHeight : 40,
                  color: const Color(0xFFE0E0E0),
                  margin: const EdgeInsets.only(top: 8),
                ),
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // const SizedBox(height: 2),
              Row(
                children: [
                  BuildTextWidget(
                    title,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  if (date.isNotEmpty) ...[
                    Gap(10),
                    BuildTextWidget(
                      date,
                      fontSize: 10,
                      color: Colors.black54,
                    ),
                  ],
                ],
              ),
              if (content != null) ...[
                const SizedBox(height: 8),
                InkWell(
                  onTap: onTap,
                  child: SizedBox(
                    height: contentHeight, // Use the specified height
                    width: double.infinity,
                    child: content!,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
