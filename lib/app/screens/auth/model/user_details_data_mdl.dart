import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/screens/auth/model/user_details_mdl.dart';
part 'user_details_data_mdl.freezed.dart';

@freezed
class UserDetailsDataMdl with _$UserDetailsDataMdl {
  factory UserDetailsDataMdl(
      {UserDetailsMdl? userDetails,
      String? token,
      @Default(false) bool isLoggedIn}) = _UserDetailsDataMdl;
}
