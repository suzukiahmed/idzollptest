import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idzo_lite/app/screens/auth/view/legacy_login_scrn.dart';

import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/view/card_deals_scrn.dart';
import 'package:idzo_lite/app/screens/history/view/history_screen.dart';
import 'package:idzo_lite/app/screens/auth/view/main_login_scrn.dart';
import 'package:idzo_lite/app/screens/auth/view/email_verification_screen.dart';
import 'package:idzo_lite/app/screens/main_screen/view_model/main_scrn_view_mdl.dart';
import 'package:idzo_lite/app/screens/orders/view/orders_listing_screen.dart';
import 'package:idzo_lite/app/screens/settings/view/settings_scrn.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/email_verification_dialog.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({
    super.key,
    this.emailVerified,
  });
  final bool? emailVerified;
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  final List<Widget> _screens = const [
    DealsScreen(),
    OrdersListingScreen(),
    HistoryScreen(),
    SettingsScrn()
  ];

  @override
  void initState() {
    super.initState();
    // Show email verification dialog if email is not verified
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.emailVerified == false) {
        _showEmailVerificationDialog();
      }
    });
  }

  void _showEmailVerificationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => EmailVerificationDialog(
        onVerifyPressed: () {
          Navigator.of(context).pop(); // Close dialog
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const EmailVerificationScreen(),
            ),
          );
        },
        onLaterPressed: () {
          Navigator.of(context).pop(); // Close dialog
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(mainScrnViewMdlProvider);
    final read = ref.read(mainScrnViewMdlProvider.notifier);
    final userWatch = ref.watch(userViewMdlProvider);
    return Scaffold(
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: watch.bottomNavIndex,
        onTap: (value) {
          if (userWatch.isLoggedIn == true) {
            read.updateBottomNavIndex(value);
          } else {
            if (value != 0) {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => const ScreenLegacyLogin(),
              ));
            }
          }
        },
        selectedIconTheme: const IconThemeData(color: AppColors.primaryColor),
        unselectedIconTheme: const IconThemeData(
          color: AppColors.inactiveIconColor,
        ),
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.inactiveIconColor,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        backgroundColor: const Color(0xffEAF4FC),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(
              Icons.credit_card,
            ),
            label: 'Cards',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.shopping_cart_checkout,
            ),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.history_toggle_off_outlined,
            ),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(
              Icons.settings,
            ),
            label: 'Settings',
          ),
        ],
      ),
      body: _screens[watch.bottomNavIndex],
    );
  }
}
