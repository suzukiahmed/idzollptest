import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/auth/model/forgot_password_send_otp_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/forgot_password_verify_res_mdl.dart';
part 'forgot_password_scrn_mdl.freezed.dart';

@freezed
abstract class ForgotPasswordScrnMdl with _$ForgotPasswordScrnMdl {
  factory ForgotPasswordScrnMdl({
    bool? otpSending,
    bool? otpVerifying,
    required bool passwordResetting,
    NetworkResponse<ForgotPasswordSendOtpData>? sendOtpResponse,
    NetworkResponse<ForgotPasswordVerifyData>? verifyOtpResponse,
  }) = _ForgotPasswordScrnMdl;
}
