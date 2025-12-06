import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: buildAppBar(context, title: "Account Deletion"),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: width * 0.05,
              vertical: 20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                _buildHeaderSection(width),
                const Gap(30),

                // Account Deletion Content
                _buildDeletionSection(
                  icon: FontAwesomeIcons.userMinus,
                  title: "Account Deletion",
                  content:
                      "We understand that sometimes you may want to delete your IDZO account. This section explains the process, what happens to your data, and important considerations before proceeding with account deletion.",
                  width: width,
                ),

                _buildDeletionSection(
                  icon: FontAwesomeIcons.trash,
                  title: "Deleting Your IDZO Account",
                  content:
                      "You can delete your account at any time (including if you want to revoke your consent to our use of your information pursuant to applicable law) just by contacting us through any social media platforms ,and will not be able to delete if there is any pending transactions or pending disputes with your account. When you delete your IDZO account, your incompleted orders are deleted from our servers as well as any of your other information we no longer need to operate and provide our Services. Deleting your account will, for example, delete your account info and profile photo and payment details. Be mindful that if you only delete IDZO app from your device without contacting customer support, your information will be stored with us for a longer period. Please remember that when you delete your account, it does not affect your information related to the orders , disputes or the information other users or our partners have relating to you.",
                  width: width,
                ),

                _buildWarningSection(
                  title: "Important Notice",
                  content:
                      "• Account deletion cannot be undone\n• Pending transactions must be completed first\n• Dispute resolutions must be finalized\n• Some information may be retained for legal compliance\n• Simply uninstalling the app does not delete your account",
                  width: width,
                ),

                _buildDeletionSection(
                  icon: FontAwesomeIcons.headset,
                  title: "Contact Support",
                  content:
                      "To proceed with account deletion, please contact our support team at:\n\nsupport@idzo.in\n\nOur team will guide you through the process and ensure all requirements are met before proceeding with the deletion.",
                  width: width,
                ),

                // Bottom spacing
                const Gap(40),

                // Footer
                _buildFooterSection(width),

                const Gap(30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(double width) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.red, Colors.redAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            FontAwesomeIcons.userXmark,
            color: Colors.white,
            size: 48,
          ),
          const Gap(16),
          BuildTextWidget(
            "Account Deletion",
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "Permanently remove your IDZO account",
            fontSize: 14,
            color: Colors.white.withOpacity(0.9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDeletionSection({
    required IconData icon,
    required String title,
    required String content,
    required double width,
    bool isHeader = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.textBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: FaIcon(
                    icon,
                    color: AppColors.textBlue,
                    size: 20,
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: BuildTextWidget(
                    title,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBlue,
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
            if (!isHeader && content.isNotEmpty) ...[
              const Gap(16),
              BuildTextWidget(
                content,
                fontSize: 14,
                color: AppColors.dark75,
                textAlign: TextAlign.start,
                height: 1.6,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWarningSection({
    required String title,
    required String content,
    required double width,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const FaIcon(
                    FontAwesomeIcons.triangleExclamation,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
                const Gap(16),
                Expanded(
                  child: BuildTextWidget(
                    title,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.red[700]!,
                    textAlign: TextAlign.start,
                  ),
                ),
              ],
            ),
            const Gap(16),
            BuildTextWidget(
              content,
              fontSize: 14,
              color: Colors.red[600]!,
              textAlign: TextAlign.start,
              height: 1.6,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooterSection(double width) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.textBlue.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.textBlue.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Icon(
            FontAwesomeIcons.circleInfo,
            color: AppColors.textBlue,
            size: 32,
          ),
          const Gap(12),
          BuildTextWidget(
            "Need Help?",
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlue,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "Contact our support team for assistance with account deletion",
            fontSize: 14,
            color: AppColors.dark75,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
