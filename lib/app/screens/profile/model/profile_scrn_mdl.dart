import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';

import 'package:idzo_lite/app/screens/auth/model/user_details_data_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_details_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_res_mdl.dart';

part 'profile_scrn_mdl.freezed.dart';

@freezed
class ProfileScrnMdl with _$ProfileScrnMdl {
  factory ProfileScrnMdl({
    required NetworkResponse<UserResMdl>? profileRes,
    @Default(false) bool userDetailsUpdating,
  }) = _ProfileScrnMdl;
}
