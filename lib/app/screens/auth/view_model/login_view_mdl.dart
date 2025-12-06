import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/auth/model/login_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/login_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view/splash_screen.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/firebase_options.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'login_view_mdl.g.dart';

@riverpod
class LoginViewMdl extends _$LoginViewMdl {
  @override
  LoginMdl build() {
    return LoginMdl(
      loginLoading: false,
      showPassword: false,
    );
  }

  void togglePasswordVisibility() {
    state = state.copyWith(showPassword: !state.showPassword);
  }

  void login(
    BuildContext context, {
    required String email,
    required String password,
  }) async {
    state = state.copyWith(loginLoading: true);
    final read = ref.read(userViewMdlProvider.notifier);

    await ApiService.post<LoginResMdl>(
            endpoint: "api/login",
            successStatus: 200,
            fromJson: LoginResMdl.fromJson,
            body: {
              'email': email,
              'password': password,
            },
            isFormData: true)
        .then((value) {
      if (value.isSuccessful == true) {
        read.saveUserDetails(value);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => SplashScreen()),
          (route) => false,
        );
      } else {
        snackbar(
          context,
          value.message,
          snackType: SnackbarType.error,
        );
      }
    });

    state = state.copyWith(loginLoading: false);
  }

  void signInWithGoogle(
    BuildContext context,
  ) async {
    try {
      state = state.copyWith(googleAuthLoading: true);

      String fcmToken = kIsWeb
          ? "no token (web)"
          : (Platform.isAndroid
              ? (await FirebaseMessaging.instance.getToken() ?? '')
              : await FirebaseMessaging.instance.getAPNSToken() ?? '');

      // Use the singleton instance and authenticate method
      var googleUser = await GoogleSignIn.instance.authenticate(
        scopeHint: ['email'],
      );

      // Get authentication tokens

      final authClient = GoogleSignIn.instance.authorizationClient;
      var authorization = await authClient.authorizationForScopes(['email']);

      authorization = await authClient.authorizeScopes(['email']);

      final accessToken = googleUser.authentication.idToken;

      final read = ref.read(userViewMdlProvider.notifier);
      if (accessToken != null) {
        await ApiService.post(
          endpoint: "api/google-login",
          successStatus: 200,
          body: {
            "type": "google",
            "platform": kIsWeb
                ? "web"
                : Platform.isAndroid
                    ? "android"
                    : "ios",
            "accessToken": accessToken,
            "firebase_token": fcmToken
          },
          isFormData: false,
          fromJson: LoginResMdl.fromJson,
        ).then((value) {
          if (value.isSuccessful == true) {
            read.saveUserDetails(value);
            if (context.mounted) {
              snackbar(context, "Login Successful",
                  snackType: SnackbarType.success);
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const MainScreen()),
                (route) => false,
              );
            }
          } else {
            if (context.mounted) {
              snackbar(
                context,
                value.message,
                snackType: SnackbarType.error,
              );
            }
          }
        });
      }
    } on GoogleSignInException catch (e) {
      log('Google Sign-In Error: ${e.code} - ${e.description}');
      if (context.mounted) {
        snackbar(
          context,
          'Failed to sign in with Google: ${e.description ?? e.code.toString()}',
          snackType: SnackbarType.error,
        );
      }
    } catch (error) {
      log('Google Sign-In Error: $error');
      if (context.mounted) {
        snackbar(
          context,
          'Failed to sign in with Google',
          snackType: SnackbarType.error,
        );
      }
    } finally {
      state = state.copyWith(googleAuthLoading: false);
    }
  }
}

  // Future signInWithGoogle(BuildContext context) async {
  //   final fcmToken =
  //       kIsWeb ? "no token (web)" : await FirebaseMessaging.instance.getToken();
  //   final GoogleSignIn googleSignIn = kIsWeb
  //       ? GoogleSignIn(
  //           clientId:
  //               '324650561122-kadt20aegs2vr7sspkb0kafsimvabc6o.apps.googleusercontent.com')
  //       : GoogleSignIn();
  //   final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
  //   final GoogleSignInAuthentication? googleAuth =
  //       await googleUser?.authentication;
  //   const platform = kIsWeb ? "web" : "android";
  //   if (googleAuth?.accessToken != null) {
  //     var payloadData = payloadDefault();

  //     payloadData.addAll({
  //       "command": "socialLogin",
  //       "type": "google",
  //       "platform": platform,
  //       "accessToken": googleAuth?.accessToken ?? '',
  //       "firebase_token": fcmToken ?? '',
  //     });
  //     httpRequest(payloadData, onSuccess: (data) async {
  //       final result = json.decode(data['result']);
  //       await storage.write(key: 'username', value: result['username']);
  //       await storage.write(key: 'authId', value: result['authId']);
  //       username = await storage.read(key: 'username');

  //       authId = await storage.read(key: 'authId');
  //       isLogged.value = true;
  //       if (data['message'] == "signin") {
  //         pushNamedAndRemoveUntil(RouteNameConstants.googleContactScreen);
  //       } else {
  //         pushNamedAndRemoveUntil(RouteNameConstants.screenPopUp);
  //       }
  //     });
  //   }
  // }

