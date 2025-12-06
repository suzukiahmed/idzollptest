import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/auth/view/splash_screen.dart';
import 'package:idzo_lite/app/screens/auth/view_model/login_view_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/screens/settings/model/settings_scrn_mdl.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'settings_scrn_view_mdl.g.dart';

@riverpod
class SettingsScrnViewMdl extends _$SettingsScrnViewMdl {
  @override
  SettingsScrnMdl build() {
    return SettingsScrnMdl(
      logoutLoading: false,
    );
  }

  void logout(BuildContext context) async {
    // final watch = ref.watch(loginViewMdlProvider);
    final read = ref.read(userViewMdlProvider.notifier);
    final watch = ref.watch(userViewMdlProvider);

    await ApiService.post(
      endpoint: "api/logout",
      successStatus: 200,
      fromJson: (json) => json,
      headers: {
        "Authorization": "Bearer ${watch.token}",
      },
    ).then((value) {
      if (value.isSuccessful == true) {
        FirebaseAuth.instance.signOut();

        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false,
        );
        read.clearLoginData();
      } else {
        snackbar(
          context,
          value.message,
          snackType: SnackbarType.error,
        );
      }
    });
  }
}
