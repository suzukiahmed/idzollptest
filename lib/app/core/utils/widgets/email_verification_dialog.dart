import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/constants/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_outlined_button.dart';

class EmailVerificationDialog extends StatelessWidget {
  final VoidCallback onVerifyPressed;
  final VoidCallback onLaterPressed;

  const EmailVerificationDialog({
    super.key,
    required this.onVerifyPressed,
    required this.onLaterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(40),
              ),
              child: const Icon(
                Icons.mark_email_unread_outlined,
                size: 40,
                color: AppColors.primaryColor,
              ),
            ),
            const Gap(24),

            // Title
            const BuildTextWidget(
              'Verify Your Email',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.blackText,
              textAlign: TextAlign.center,
            ),
            const Gap(12),

            // Description
            const BuildTextWidget(
              'Please verify your email address to access all features and ensure account security.',
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.dark25,
              textAlign: TextAlign.center,
            ),
            const Gap(32),

            // Verify Button
            CustomButton(
              title: 'Verify Now',
              onPressed: onVerifyPressed,
              isFullWidth: true,
              backgroundColor: AppColors.primaryColor,
            ),
            const Gap(12),

            // Later Button
            SizedBox(
              width: double.infinity,
              child: CustomOutlinedButton(
                title: 'Later',
                onPressed: onLaterPressed,
                isActive: false,
                inactiveTitleColor: AppColors.primaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
