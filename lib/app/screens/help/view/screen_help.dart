import 'package:flutter/material.dart';

import 'package:idzo_lite/app/screens/help/view/account_deletion_scrn.dart';
import 'package:idzo_lite/app/screens/help/view/contact_us_scrn.dart';
import 'package:idzo_lite/app/screens/help/view/faq_screen.dart';
import 'package:idzo_lite/app/screens/help/view/privacy_policy_scrn.dart';
import 'package:idzo_lite/app/screens/help/view/terms_condition_screen.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:gap/gap.dart';

class ScreenHelp extends StatelessWidget {
  Future<void> _launchUrl(url) async {
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }

  const ScreenHelp({super.key});

  @override
  Widget build(BuildContext context) {
    return FrameworkLayout(
      appbarTitle: "Help",
      showAppbar: true,
      screenApiCall: false,
      body: (s, p) => Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Gap(8),
          _buildHelpListTile(
            context: context,
            title: 'Privacy Policy',
            icon: Icons.privacy_tip_outlined,
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const PrivacyPolicy()));
            },
          ),
          _buildHelpListTile(
            context: context,
            title: 'Terms & Conditions',
            icon: Icons.description_outlined,
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const TermsAndConditionScreen()));
            },
          ),
          _buildHelpListTile(
            context: context,
            title: 'Account Deletion',
            icon: Icons.person_remove_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AccountDeletionScreen(),
                ),
              );
            },
          ),
          _buildHelpListTile(
            context: context,
            title: 'F.A.Q.s',
            icon: Icons.question_answer_outlined,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const FAQScreen(),
                ),
              );
            },
          ),
          _buildHelpListTile(
            context: context,
            title: 'Contact Us',
            icon: Icons.support_agent_outlined,
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => const ContactUsScrn()));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHelpListTile({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    Color iconColor = AppColors.primaryColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ListTile(
            onTap: onTap,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: CircleAvatar(
              backgroundColor: AppColors.lightBlue,
              radius: 20,
              child: Icon(
                icon,
                color: iconColor,
                size: 22,
              ),
            ),
            title: BuildTextWidget(
              title,
              fontSize: 16,
              textAlign: TextAlign.start,
              fontWeight: FontWeight.w500,
              color: AppColors.dark75,
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.dark50,
            ),
          ),
        ],
      ),
    );
  }
}
