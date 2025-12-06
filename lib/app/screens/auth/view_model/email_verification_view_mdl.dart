import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/model/email_verification_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view/splash_screen.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'email_verification_view_mdl.g.dart';

@riverpod
class EmailVerificationViewMdl extends _$EmailVerificationViewMdl {
  @override
  EmailVerificationScrnMdl build() {
    return EmailVerificationScrnMdl();
  }

// Send and resend OTP for email verification
  void sendOtp(BuildContext context, {bool resendOtp = false}) async {
    if (resendOtp == true) {
      state = state.copyWith(resendEmailLoading: true);
    } else {
      state = state.copyWith(sendEmailLoading: true);
    }
    await ApiService.post(
        endpoint: "api/resend-verification-email",
        fromJson: (json) => json,
        isFormData: true,
        successStatus: 200,
        body: {
          "email": ref.watch(userViewMdlProvider).userDetails!.email!,
        }).then((value) {
      if (resendOtp == true) {
        state = state.copyWith(resendEmailLoading: false);
        snackbar(
          context,
          "OTP has been resent to your email.",
          snackType: SnackbarType.success,
        );
      } else {
        state = state.copyWith(sendEmailLoading: false);
      }
    });
  }

  void submitOtp(BuildContext context, {required String otp}) async {
    await ApiService.post(
      endpoint: "api/verify-email",
      fromJson: (json) => json,
      isFormData: true,
      successStatus: 200,
      body: {
        "email": ref.watch(userViewMdlProvider).userDetails!.email!,
        "otp": otp,
      },
    ).then(
      (value) {
        state = state.copyWith(verifyEmailLoading: false);
        snackbar(
          context,
          "Email Verified Successfully",
          snackType: SnackbarType.success,
        );
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false,
        );
      },
    );
  }
}
