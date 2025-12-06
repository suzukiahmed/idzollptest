import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/model/forgot_password_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/forgot_password_send_otp_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/forgot_password_verify_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view/forgot_password_enter_otp_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'forgot_password_view_model.g.dart';

@riverpod
class ForgotPasswordViewModel extends _$ForgotPasswordViewModel {
  @override
  ForgotPasswordScrnMdl build() {
    return ForgotPasswordScrnMdl(
      otpSending: false,
      otpVerifying: false,
      sendOtpResponse: null,
      passwordResetting: false,
      verifyOtpResponse: null,
    );
  }

  void sendOtp(BuildContext context, {required String email}) async {
    state = state.copyWith(otpSending: true);

    await ApiService.post(
            endpoint: 'api/forgot-password',
            isFormData: true,
            successStatus: 200,
            body: {
              "email": email,
            },
            fromJson: ForgotPasswordSendOtpData.fromJson)
        .then((val) {
      state = state.copyWith(otpSending: false);

      state = state.copyWith(
        sendOtpResponse: val,
      );

      if (val.isSuccessful) {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => ForgotPasswordEnterOtpScreen(email: email),
        ));
      } else {
        snackbar(
          context,
          val.message,
        );
      }
    });
  }

  void verifyOtp({
    required String email,
    required String otp,
  }) async {
    state = state.copyWith(otpVerifying: true);

    await ApiService.post(
            endpoint: 'api/verify-password-reset-otp',
            isFormData: true,
            successStatus: 200,
            body: {
              "email": email,
              "otp": otp,
            },
            fromJson: ForgotPasswordVerifyData.fromJson)
        .then((val) {
      state = state.copyWith(otpVerifying: false);
      state = state.copyWith(
        verifyOtpResponse: val,
      );
    });
  }

  void resetPassword(
    BuildContext context, {
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    state = state.copyWith(passwordResetting: true);
    await ApiService.post(
        endpoint: 'api/reset-password',
        isFormData: true,
        successStatus: 200,
        body: {
          "email": email,
          "otp": otp,
          "password": newPassword,
          "password_confirmation": newPassword
        },
        fromJson: (json) => json).then((val) {
      state = state.copyWith(passwordResetting: false);
      if (val.isSuccessful) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      } else {
        snackbar(context, val.message, snackType: SnackbarType.error);
      }
    });
  }
}
