import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

class NotificationSettingsScrn extends ConsumerStatefulWidget {
  const NotificationSettingsScrn({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _NotificationSettingsScrnState();
}

class _NotificationSettingsScrnState
    extends ConsumerState<NotificationSettingsScrn> {
  // Settings toggles state
  bool buyerRequestsOtp = true;
  bool paymentRelease = false;
  bool orderTimeLeft = true;
  bool dealNotifications = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mainScaffoldBg,
      appBar: AppBar(
        backgroundColor: AppColors.light100,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const BuildTextWidget(
          "Notification Preferences",
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.blackText,
        ),
        centerTitle: true,
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 12),
        decoration: const BoxDecoration(
          color: AppColors.light100,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
              child: BuildTextWidget(
                'Customize your notification preferences',
                fontSize: 14,
                color: AppColors.dark25,
                fontWeight: FontWeight.w400,
              ),
            ),
            const Divider(height: 1, color: AppColors.borderGrey),
            Expanded(
              child: ListView(
                children: [
                  _buildNotificationListTile(
                    title: 'Buyer requests for OTP',
                    subtitle:
                        'Get notified when buyers request verification codes',
                    icon: Icons.verified_user_outlined,
                    switchValue: buyerRequestsOtp,
                    onChanged: (bool value) {
                      setState(() {
                        buyerRequestsOtp = value;
                      });
                    },
                  ),
                  _buildNotificationListTile(
                    title: 'Payment release',
                    subtitle: 'Receive notification when payments are released',
                    icon: Icons.payment_outlined,
                    switchValue: paymentRelease,
                    onChanged: (bool value) {
                      setState(() {
                        paymentRelease = value;
                      });
                    },
                  ),
                  _buildNotificationListTile(
                    title: 'Order time left',
                    subtitle: 'Get reminders about approaching deadlines',
                    icon: Icons.timer_outlined,
                    switchValue: orderTimeLeft,
                    onChanged: (bool value) {
                      setState(() {
                        orderTimeLeft = value;
                      });
                    },
                  ),
                  _buildNotificationListTile(
                    title: 'Deal notifications',
                    subtitle: 'Stay updated with promotions and special offers',
                    icon: Icons.local_offer_outlined,
                    switchValue: dealNotifications,
                    onChanged: (bool value) {
                      setState(() {
                        dealNotifications = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationListTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool switchValue,
    required ValueChanged<bool> onChanged,
  }) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: switchValue
              ? AppColors.lightBlue.withOpacity(0.15)
              : Colors.transparent,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 8,
            ),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: switchValue ? AppColors.lightBlue : AppColors.light60,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: switchValue ? AppColors.primaryColor : AppColors.light20,
                size: 20,
              ),
            ),
            title: BuildTextWidget(
              title,
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppColors.blackText,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: BuildTextWidget(
                subtitle,
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.dark25,
              ),
            ),
            trailing: Transform.scale(
              scale: 0.8,
              child: _buildCustomSwitch(
                value: switchValue,
                onChanged: onChanged,
              ),
            ),
          ),
        ),
        const Divider(
          height: 1,
          indent: 20,
          endIndent: 20,
          color: AppColors.borderGrey,
        )
      ],
    );
  }

  Widget _buildCustomSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        width: 50,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value
              ? AppColors.primaryColor
              : AppColors.light20.withOpacity(0.4),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.light100,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
