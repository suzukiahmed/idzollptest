import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: buildAppBar(context, title: "Privacy Policy"),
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

                // Privacy Policy Content
                _buildPrivacySection(
                  icon: FontAwesomeIcons.shield,
                  title: "Privacy Policy",
                  content:
                      "Our updated Privacy Policy provide more information on how we process your data, and our commitment to privacy in the best way.\n\nIDZO must receive or collect some information to operate, provide, improve, understand, customize, support, and market our Services, including when you install, access, or use our Services.\n\nThe types of information we receive and collect depend on how you use our Services. We require certain information to deliver our Services and without this we will not be able to provide our Services to you. For example, you must provide your mobile phone number to create an account to use our Services.",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.user,
                  title: "Information You Provide",
                  content:
                      "i) Your Account Informations You must provide your mobile phone number and basic information (including a profile name of your choice) to create a account in IDZO. If you don't provide us with this information, you will not be able to create an account to use our Services. You can add other information to your account, such as a profile picture, Payment details, and number of each type of credit cards you having.\n\nii) Customer Support And Other Communications When you contact us for customer support or otherwise communicate with us, you may provide us with information related to your use of our Services, including number of orders done successfully or reciepts of your payments or your user name, any other information you deem helpful, and how to contact you (e.g., an email address). For example, you may send us an email with information relating to app performance or other issues.",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.chartLine,
                  title: "Automatically Collected Information",
                  content:
                      "i) Usage And Log Information We collect information about your activity on our Services, like service-related, diagnostic, and performance information. This includes information about your activity (including how you use our Services, your Services settings, how you interact with others using our Services (including when you interact with a business), and the time, frequency, and duration of your activities and interactions), log files, and diagnostic, crash, website, and performance logs and reports. This also includes information about when you registered to use our Services; the services you use like our ,giftcards or credit card deals ,coupon deals, affiliate program, payments or business features ; profile photo, ; whether you are online, when you last used our Services ; and when you last updated your profile details or payment details information.\n\nii) Device And Connection Information We collect device and connection-specific information when you install, access, or use our Services. This may includes information such as hardware model, operating system information, battery level, signal strength, app version, browser information, mobile network, connection information (including phone number, mobile operator or ISP), language and time zone, IP address and device operations information\n\niii) Cookies We use cookies to operate and provide our Services, including to provide our Services that are web-based, improve your experiences, understand how our Services are being used, and customize them. For example, we use cookies to provide our Services for web and desktop and other web-based services. We may also use cookies to understand which of our Help Center articles are most popular and to show you relevant content related to our Services. Additionally, we may use cookies to remember your choices, like your language preferences, to provide a safer experience, and otherwise to customize our Services for you.",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.database,
                  title: "WHAT DO WE DO WITH THE DATA COLLECTED?",
                  content:
                      "We collect data through the forms during the time of registration, selling process and buying process or during any other deals. Also automatically collect the backend information as specified above during your visit to IDZO app. We use this data to do the following:\n\n- Identify users\n- Show relevant content\n- Monitor usage\n- Show personal information\n- Analyze patterns for our internal research\n- Maintain relevance for disputes/ claims raised\n- For our internal purposes\n\nNote: Automatic information gathering happens through cookies stored on your device, if you decline the option of saving a cookie or denied usage permissions, we may not be able to give you the complete privilege of our service.\n\n- Use of Secure Socket layer\n- Encryption of data over the internet\n- Hashing of passwords\n- Few other security measures which may not be described",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.shareNodes,
                  title: "Third-Party Information",
                  content:
                      "i) Information Others Provide About You We receive information about you from our giftcards or coupons related partners when you make deals with them . For example, when you sell a coupon , they may provide your user id, payment details , and other informations just as you may provide theirs while you buying a coupon or gift card . They may also send you negotiating messages if you send them any. We require each of these users and our partners to have lawful rights to collect, use, and share your information before providing any information to us.\n\nii) User Reports Just as you can report our partners , our partners or third parties may also choose to report to us your interactions with them or others on our Services; for example, to report possible violations of our Terms or policies. When a report is made, we collect information on both the reporting user and reported partner, & vice versa .",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.gear,
                  title: "Managing And Retaining Your Information",
                  content:
                      "You can access or port your information using our in-app Request Account Info feature (available under Settings > Account > edit ).\n\nWe store information for as long as necessary for the purposes identified in this Privacy Policy, including to provide our Services or for other legitimate purposes, such as complying with legal obligations, enforcing and preventing violations of our Terms, or protecting or defending our rights, property, and users. The storage periods are determined on a case-by-case basis that depends on factors like the nature of the information, why it is collected and processed, relevant legal or operational retention needs, and legal obligations.\n\nIf you would like to further manage, change, limit, or delete your information, you can do that through the following tools:\n\ni) Services Settings You can change your Services settings to manage certain information available to other users. You can manage your payment\n\nii) Deleting Your IDZO Account You can delete your account at any time (including if you want to revoke your consent to our use of your information pursuant to applicable law) just by contacting us through any social media platforms ,and will not be able to delete if there is any pending transactions or pending disputes with your account. When you delete your IDZO account, your incompleted orders are deleted from our servers as well as any of your other information we no longer need to operate and provide our Services. Deleting your account will, for example, delete your account info and profile photo and payment details. Be mindful that if you only delete IDZO app from your device without contacting customer support, your information will be stored with us for a longer period. Please remember that when you delete your account, it does not affect your information related to the orders , disputes or the information other users or our partners have relating to you.",
                  width: width,
                ),

                _buildPrivacySection(
                  icon: FontAwesomeIcons.fileSignature,
                  title: "POLICY CHANGE",
                  content:
                      "IDZO shall change the policies from time to time considering the change in technology and to comply with the local laws. We will not communicate the changes to its users, however it the responsibility of the platform user to read, understand and comply with the updated policies.",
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
          colors: [AppColors.textBlue, AppColors.azure],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textBlue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            FontAwesomeIcons.shieldHalved,
            color: Colors.white,
            size: 48,
          ),
          const Gap(16),
          BuildTextWidget(
            "Privacy Policy",
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "Your privacy and data protection matters to us",
            fontSize: 14,
            color: Colors.white.withOpacity(0.9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacySection({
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
            FontAwesomeIcons.userShield,
            color: AppColors.textBlue,
            size: 32,
          ),
          const Gap(12),
          BuildTextWidget(
            "Thank you for reading our Privacy Policy",
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlue,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "Your trust and privacy are important to us",
            fontSize: 14,
            color: AppColors.dark75,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
