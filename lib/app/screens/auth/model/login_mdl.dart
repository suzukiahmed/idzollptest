import 'package:freezed_annotation/freezed_annotation.dart';
part 'login_mdl.freezed.dart';

@freezed
class LoginMdl with _$LoginMdl {
  factory LoginMdl({
    required bool loginLoading,
    required bool showPassword,
    @Default(false) bool googleAuthLoading,
  }) = _LoginMdl;
}
