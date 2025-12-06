import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/auth/model/user_res_mdl.dart';
part 'splash_screen_mdl.freezed.dart';


@freezed
class SplashScreenMdl with _$SplashScreenMdl {
  factory SplashScreenMdl({
    NetworkResponse<UserResMdl>? userResponse,
  }) = _SplashScreenMdl;
}
