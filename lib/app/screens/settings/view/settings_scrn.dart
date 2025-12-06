import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/help/view/screen_help.dart';
import 'package:idzo_lite/app/screens/main_screen/view_model/main_scrn_view_mdl.dart';
import 'package:idzo_lite/app/screens/my_cards/view/my_cards_screen.dart';
import 'package:idzo_lite/app/screens/notification_settings/view/notification_settings_scrn.dart';
import 'package:idzo_lite/app/screens/payments/view/payments_screen.dart';
import 'package:idzo_lite/app/screens/profile/view/profile_screen.dart';
import 'package:idzo_lite/app/screens/settings/view_mdl/settings_scrn_view_mdl.dart';
import 'package:idzo_lite/app/services/user_service.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_bottom_sheet.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:wiredash/wiredash.dart';

class SettingsScrn extends ConsumerStatefulWidget {
  const SettingsScrn({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SettingsScrnState();
}

class _SettingsScrnState extends ConsumerState<SettingsScrn> {
  @override
  Widget build(BuildContext context) {
    final userWatch = ref.watch(userViewMdlProvider);
    final read = ref.read(mainScrnViewMdlProvider.notifier);
    log("User Details: ${userWatch.userDetails?.toJson()}");
    final screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        title: ListTile(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          },
          contentPadding: const EdgeInsets.only(left: 0),
          leading: SvgPicture.asset(
            'asset/images/icons/profile_icon.svg',
            height: 24,
            width: 24,
          ),
          title: BuildTextWidget(
            userWatch.userDetails!.username.toString(),
            color: AppColors.light100,
            fontSize: 16,
            textAlign: TextAlign.start,
          ),
          subtitle: Row(
            children: [
              BuildTextWidget(
                "${userWatch.userDetails!.firstName} ${userWatch.userDetails!.lastName}",
                color: AppColors.light100.withAlpha((255 * .8).toInt()),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0),
                child: CircleAvatar(
                  radius: 2,
                  backgroundColor: AppColors.light100,
                ),
              ),
              if (userWatch.userDetails?.phone != 'null')
                BuildTextWidget(
                  userWatch.userDetails!.phone.toString(),
                  color: AppColors.light100.withAlpha((255 * .8).toInt()),
                ),
            ],
          ),
          trailing: const Icon(
            Icons.arrow_forward_ios,
            color: Colors.white,
          ),
        ),
      ),
      backgroundColor: AppColors.light100,
      body: Column(
        children: [
          // _profileTopRow(),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12.0),
            child: Row(
              children: [
                Gap(
                  20,
                ),
                BuildTextWidget(
                  "Account",
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
          ),
          _settingsListTile(
            onTap: () {
              read.updateBottomNavIndex(1);
            },
            title: 'Orders',
            icon: Icons.shopping_cart_checkout,
          ),
          _settingsListTile(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationSettingsScrn(),
                ),
              );
            },
            title: 'Notification Preferences',
            icon: Icons.notifications_active_outlined,
          ),
          // _settingsListTile(
          //   onTap: () {
          //     Navigator.of(context).push(MaterialPageRoute(builder: (context) {
          //       return const MyCardsScreen();
          //     }));
          //   },
          //   title: 'My Cards',
          //   icon: Icons.credit_card,
          // ),
          _settingsListTile(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PaymentsScreen(),
                ),
              );
            },
            title: 'Payments, PAN & TDS',
            icon: FontAwesomeIcons.indianRupeeSign,
          ),
          // _settingsListTile(
          //   onTap: () {},
          //   title: 'PAN & TDS Deduction',
          //   icon: FontAwesomeIcons.idCard,
          // ),
          _settingsListTile(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const ScreenHelp(),
                ),
              );
            },
            title: 'Help',
            icon: Icons.help_outline,
          ),
          _settingsListTile(
            onTap: () async {
              await Wiredash.of(context).show();
            },
            title: 'Feedback',
            icon: Icons.feedback_outlined,
          ),
          _settingsListTile(
            onTap: () {
              buildBottomsheet(
                context,
                size: screenSize,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Gap(20),
                    // Warning icon with circle background
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.red100.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.red100,
                        size: 40,
                      ),
                    ),
                    const Gap(24),
                    const BuildTextWidget(
                      "Logout",
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark100,
                    ),
                    const Gap(12),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 30.0),
                      child: BuildTextWidget(
                        "Are you sure you want to logout? You will need to login again to access your account.",
                        fontSize: 16,
                        textAlign: TextAlign.center,
                        color: AppColors.grey40,
                      ),
                    ),
                    const Gap(32),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Consumer(builder: (context, ref, _) {
                              final watch =
                                  ref.watch(settingsScrnViewMdlProvider);
                              final read = ref
                                  .read(settingsScrnViewMdlProvider.notifier);
                              return CustomElevatedButton(
                                onPressed: () {
                                  read.logout(context);
                                },
                                buttonColor: AppColors.red100,
                                isLoading: watch.logoutLoading,
                                text: "Logout",
                                textColor: Colors.white,
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    const Gap(12),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const BuildTextWidget(
                        "Cancel",
                        fontSize: 16,
                        color: AppColors.dark75,
                      ),
                    ),
                    const Gap(16),
                  ],
                ),
              );
            },
            title: 'Logout',
            icon: Icons.logout,
            iconColor: AppColors.red100,
            titleColor: AppColors.red100,
            showTrailing: false,
          ),
        ],
      ),
    );
  }

  // Container _profileTopRow() {
  //   return Container(
  //     color: AppColors.primaryColor,
  //     child: ListTile(
  //       onTap: () {
  //         Navigator.of(context).push(
  //           MaterialPageRoute(
  //             builder: (context) => const ProfileScreen(),
  //           ),
  //         );
  //       },
  //       contentPadding: const EdgeInsets.only(
  //         left: 20,
  //       ),
  //       leading: SvgPicture.asset(
  //         'asset/images/icons/profile_icon.svg',
  //         height: 24,
  //         width: 24,
  //       ),
  //       title: const BuildTextWidget(
  //         'Name',
  //         color: AppColors.light100,
  //         fontSize: 16,
  //         textAlign: TextAlign.start,
  //       ),
  //       subtitle: Row(
  //         children: [
  //           BuildTextWidget(
  //             "FirstName",
  //             color: AppColors.light100.withAlpha((255 * .8).toInt()),
  //           ),
  //           const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 4.0),
  //             child: CircleAvatar(
  //               radius: 2,
  //               backgroundColor: AppColors.light100,
  //             ),
  //           ),
  //           BuildTextWidget(
  //             "8891341933",
  //             color: AppColors.light100.withAlpha((255 * .8).toInt()),
  //           ),
  //         ],
  //       ),
  //       trailing: IconButton(
  //         icon: const Icon(
  //           Icons.arrow_forward_ios,
  //           color: Colors.white,
  //         ),
  //         onPressed: () {},
  //       ),
  //     ),
  //   );
  // }

  Widget _settingsListTile(
      {required VoidCallback onTap,
      required String title,
      required IconData icon,
      Color titleColor = AppColors.dark100,
      Color iconColor = AppColors.dark100,
      bool showTrailing = true}) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.only(left: 20, right: 15),
          leading: Icon(
            icon,
            color: iconColor,
          ),
          title: BuildTextWidget(
            title,
            color: titleColor,
            textAlign: TextAlign.start,
          ),
          trailing: showTrailing ? const Icon(Icons.arrow_forward_ios) : null,
        ),
        const Divider(
          color: AppColors.borderGrey,
          height: 1,
        ),
      ],
    );
  }
}
