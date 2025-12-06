import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/model/splash_screen_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'splash_view_mdl.g.dart';

@Riverpod(keepAlive: true)
class SplashViewMdl extends _$SplashViewMdl {
  @override
  SplashScreenMdl build() {
    return SplashScreenMdl();
  }

  Future<bool> fetchUserDetails(
    BuildContext context, {
    required Function() onSuccessLogged,
    required Function() onSuccessNotLogged,
  }) async {
    final read = ref.read(userViewMdlProvider.notifier);
    await read.fetchToken();
    final watch = ref.watch(userViewMdlProvider);

    if (watch.token == null) {
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const MainScreen()));
      return true;
    }
    var userResponse = await ApiService.get(
      endpoint: '/api/user',
      headers: {
        'Authorization': 'Bearer ${watch.token}',
      },
      fromJson: UserResMdl.fromJson,
    );

    state = state.copyWith(
      userResponse: userResponse,
    );

    if (userResponse.isSuccessful == true) {
      read.saveUserDetailsInSplashScrn(userResponse.rawResponse!);
      log("Email Verification Status: ${userResponse.data!.data!.user!.emailVerification}");
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (context) => MainScreen(
                emailVerified:
                    userResponse.data!.data!.user!.emailVerification ==
                        'verified',
              )));

      return true;
    } else {
      snackbar(context, 'Error Fetching User Details');
    }
    return true;

    // If not successful, don't navigate - let the UI show the error
  }

  void resetState() {
    state = SplashScreenMdl();
  }
}
