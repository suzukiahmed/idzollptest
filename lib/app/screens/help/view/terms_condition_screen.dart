import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';

class TermsAndConditionScreen extends StatefulWidget {
  const TermsAndConditionScreen({super.key});

  @override
  State<TermsAndConditionScreen> createState() =>
      _TermsAndConditionScreenState();
}

class _TermsAndConditionScreenState extends State<TermsAndConditionScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: buildAppBar(context, title: "Terms and Conditions"),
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

                // Terms & Conditions Content
                _buildTermsSection(
                  icon: FontAwesomeIcons.fileContract,
                  title: "Terms & Conditions",
                  content:
                      "Only use our app after reading all of our terms & privacy policies. Also you (a user of IDZO app) agree to all these Terms of Service and all other applicable terms, policies, and documentation (collectively Business Terms) by downloading or using this app, software, features, services, website and other api services.\n\nThis app is exclusively made for Indians, and it is obligatory to follow all Indian court rules while using the app.\n\nOur aim to bring up this app (IDZO) is to make all your online purchases more secure, more profitable , and to make you updated in fastest way.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.circleInfo,
                  title: "Introduction",
                  content:
                      "IDZO is a marketplace to trade (Buy and Sell) gift cards ,vouchers and to cash out your credit cards without any complications and with assured payment setup. A seller can sell his gift cards or coupons if he found any match to him and a Buyer can accept requests from sellers for either gifting or his shopping.Similarly a credit card holder can use his card if found any matching offer in the app . In any of cases if you didn't find any match and if there is any urgency for you then you can contact us directly, please note that very low commissions can be given in those cases. You may not always find matches because there won't be any benefit for our buyers for that specific card at the time in any shopping websites. Also if we missed anything, you can inform us about any offers through our telegram group.\n\nAlso please note that there will always be a price deduction with respect to market price passed on to the buyer to make his purchase beneficial.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.userGear,
                  title: "Accounts and Profile",
                  content:
                      "i) All registered users on our platform shall be responsible for all the activities done under the named \"User Account\". Information provided like usernames, passwords, wallet access etc., shall be your responsibility and should be maintained with confidentiality. Any breach of this information or loss of this information and therefore the activities, IDZO shall not take any responsibility until the time it is informed to us to de-activate the account.\n\nii) If, in any conditions, you are not able to edit your account details you can contact our customer support.\n\nIn most of the cases you will be allowed to view or edit your personal information online if any of the provided information was wrong. If you gets disabled from editing any of your important personal details shared with us and if you became aware that the information is incorrect, please do contact us immediately through any of the online channels.",
                  width: width,
                ),

                _buildWarningSection(
                  title: "IDZO has rights to suspend/block an account if:",
                  content:
                      "• Violates our Technology policy\n• Violates our Information policy\n• Complaint from fellow IDZO members and found liable\n• If there are frequent disputes raised from any user\n\nIn any of the cases above, IDZO has the right to terminate/suspend the user account",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.gift,
                  title: "Gift Vouchers/Coupons",
                  content:
                      "i) All information related to the gift cards and coupons must be checked for accuracy by yourself before accepting any requests. Information such as terms of usage, specified usage if not mentioned, IDZO shall not take responsibility to rectify this information. Once the voucher codes, gift card codes are provided, instead you can contact our team for clarifications. When any user is trying to use the code and as promised in the post, if the gift card or voucher does not have the required balance or terms of usage specified is improper, it shall be considered as serious information violation and the account of these users shall be suspended.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.creditCard,
                  title: "Payments",
                  content:
                      "Your money is most secured in our accounts and you will get it just after completing the orders.\n\nAll your payments or refunds will be credited to your bank account added in IDZO app in payments section.\n\nPan card is necessary to make few transactions.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.shield,
                  title: "Security and Privacy",
                  content: "",
                  width: width,
                  isHeader: true,
                ),

                _buildSubSection(
                  title: "Temporary/Permanent Banning",
                  content:
                      "If we believe that you have violated any of the conditions as mentioned under these Terms or our Privacy Policy, we reserve the right to suspend your access to the app and/or delete your Account without prior notice to you. If we have reason to believe that there is suspicious or unusual activity being carried out through your account, we may temporarily or permanently ban your access to the app services. You may reach out to the our support team to assist you with any query or question arising as a result of the afore-mentioned suspension/ deletion to resolve the same.\n\nYou may end your legal agreement with IDZO at any time by deactivating your account and discontinuing the use of the app services.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.microchip,
                  title: "Technology",
                  content:
                      "IDZO operates only on android mobile platforms as of now.\n\nAll information related to IDZO like designs, colours, logos and other content belongs to IDZO and no one else have the right to copy or reproduce in part or in full. Use of automation like spiders, robots, crawlers to capture and use the data available on IDZO for further processing, unless permitted by IDZO is in violation of our terms and conditions. Attempts to copy user information, create external links, creating unauthorised access, carry out fraudulent financial activity or damage our platform is also in violation of our terms and conditions. Any such violations or attempts to violate will be considered serious and necessary legal action shall be taken against them.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.fileText,
                  title: "Content",
                  content:
                      "IDZO is a community and users are responsible to provide most accurate and diligent content to other community members. Any content that is abusive, sexual in nature, harmful, dangerous, violent, in-appropriate graphic content, harmful to minors, race, religion, gender, spam, misleading, against copyrights, threats and harassment is considered as serious violation. IDZO cannot control and would not take the responsibility if any such content is found under any \"User Account\". All such users who post inaccurate or violating content shall be terminated and blacklisted from our platform. Content on any other third-party platforms such as other websites, blogs, video blogs, etc., which violates our content policies shall also be a considered as an offence and would be followed by a legal action against the source of such information.",
                  width: width,
                ),

                _buildTermsSection(
                  icon: FontAwesomeIcons.scaleBalanced,
                  title: "Disputes",
                  content:
                      "In consideration for IDZO granting you access to and use of the app services, you agree that in case of any dispute between the buyer and seller arises, IDZO shall not be a party to the same. While IDZO is not obligated to mediate disputes, we will assist users in communicating with each other regarding a dispute .\n\nWe will mention all the details properly for all orders requested & if you felt that we missed anything or did any mistakes kindly report it to us. Also for gift cards or coupons the details should be written properly by sellers & sellers should bear the loss if got any disputes based on the detail that you didn't mentioned in listing. And users must bear loss if failed to follow any of the instructions mentioned in the details of the order or usage conditions of any coupons or Gift cards, Even though IDZO & it's customer support working hard to resolve all issues & make an hassle free transactions between our app users and buyers.\n\nYou are solely responsible for all the information you input in your Account. We (IDZO) shall not be responsible for any loses for you due to incorrect inputs in and outside the app. In case, if we failed to update delivered in the app even after delivery ,you can contact us after 2 days from marking out for delivery to solve issue. If in case we were not able to find your order, We shall investigate the case and if it is found that the order was indeed placed by you with your card and with the recipient's correct delivery address then you will be refunded the money within fifteen (15) working days from the date of receipt of your email. If we were not completely satisfied or found any issues with your order even after a deep study ,We may initiate physical investigations with your cooperation with a specific fee to solve issue for you.",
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
            FontAwesomeIcons.fileContract,
            color: Colors.white,
            size: 48,
          ),
          const Gap(16),
          BuildTextWidget(
            "Terms & Conditions",
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "Please read carefully before using IDZO",
            fontSize: 14,
            color: Colors.white.withOpacity(0.9),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTermsSection({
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

  Widget _buildSubSection({
    required String title,
    required String content,
    required double width,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16, left: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BuildTextWidget(
            title,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlue,
            textAlign: TextAlign.start,
          ),
          const Gap(12),
          BuildTextWidget(
            content,
            fontSize: 14,
            color: AppColors.dark75,
            textAlign: TextAlign.start,
            height: 1.6,
          ),
        ],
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
            FontAwesomeIcons.handshake,
            color: AppColors.textBlue,
            size: 32,
          ),
          const Gap(12),
          BuildTextWidget(
            "Thank you for reading our Terms & Conditions",
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.textBlue,
            textAlign: TextAlign.center,
          ),
          const Gap(8),
          BuildTextWidget(
            "By using IDZO, you agree to these terms and conditions",
            fontSize: 14,
            color: AppColors.dark75,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
