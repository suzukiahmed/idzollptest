import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/model/user_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/screens/profile/model/profile_scrn_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'profile_scrn_view_mdl.g.dart';

@Riverpod(keepAlive: true)
class ProfileScrnViewMdl extends _$ProfileScrnViewMdl {
  @override
  ProfileScrnMdl build() {
    return ProfileScrnMdl(profileRes: null);
  }

  void fetchUserDetails(
    BuildContext context, {
    bool refresh = false,
  }) async {
    final watch = ref.watch(userViewMdlProvider);
    if (refresh == true) {
      state = state.copyWith(profileRes: null);
    }
    state = state.copyWith(
      profileRes: await ApiService.get(
        endpoint: '/api/user',
        headers: {
          'Authorization': 'Bearer ${watch.token}',
        },
        fromJson: UserResMdl.fromJson,
      ),
    );
  }

  void updateUserDetails(
    BuildContext context, {
    required String firstName,
    required String lastName,
    required String phone,
    required Function() onSuccess,
  }) {
    final watch = ref.watch(userViewMdlProvider);
    state = state.copyWith(userDetailsUpdating: true);

    ApiService.post(
      endpoint: '/api/user/user',
      headers: {
        'Authorization': 'Bearer ${watch.token}',
      },
      isFormData: true,
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
      },
      fromJson: (json) => json,
    ).then((value) {
      state = state.copyWith(userDetailsUpdating: false);
      snackbar(context, "Profile Updated Successfully");
      Navigator.pop(context);
      fetchUserDetails(context, refresh: true);
      onSuccess();
    });
  }
}
