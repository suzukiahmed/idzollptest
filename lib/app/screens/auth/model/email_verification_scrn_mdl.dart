import 'package:freezed_annotation/freezed_annotation.dart';

part 'email_verification_scrn_mdl.freezed.dart';

@freezed
abstract class EmailVerificationScrnMdl with _$EmailVerificationScrnMdl {
  factory EmailVerificationScrnMdl({
    @Default(false) bool sendEmailLoading,
    @Default(false) bool resendEmailLoading,
    @Default(false) bool verifyEmailLoading,
  }) = _EmailVerificationScrnMdl;
}
