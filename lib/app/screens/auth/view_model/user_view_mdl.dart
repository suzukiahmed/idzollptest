import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/constants/storage_keys.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/auth/model/login_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/register_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_details_data_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_details_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/user_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view/splash_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
part 'user_view_mdl.g.dart';

@Riverpod(keepAlive: true)
class UserViewMdl extends _$UserViewMdl {
  @override
  UserDetailsDataMdl build() {
    return UserDetailsDataMdl(
      userDetails: null,
      token: null,
    );
  }

  saveUserDetails(NetworkResponse<LoginResMdl> value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      userDetails: UserDetailsMdl.fromJson(value.rawResponse!),
      token: value.data!.data!.token,
      isLoggedIn: true,
    );

    prefs.setString(
        StorageKeys.username, value.data!.data!.user!.username.toString());
    prefs.setString(StorageKeys.token, value.data!.data!.token.toString());

    prefs.setString(
      StorageKeys.accountType,
      value.data!.data!.user!.admin == true
          ? "admin"
          : value.data!.data!.user!.buyer == true
              ? "buyer"
              : "client",
    );
  }

  saveUserDetailsRegister(
      NetworkResponse<RegisterResMdl> value, BuildContext context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      token: value.data!.data!.token,
      isLoggedIn: true,
    );

    prefs.setString(
        StorageKeys.username, value.data!.data!.user!.username.toString());
    prefs.setString(StorageKeys.token, value.data!.data!.token.toString());

    prefs.setString(
      StorageKeys.accountType,
      value.data!.data!.user!.admin == true
          ? "admin"
          : value.data!.data!.user!.buyer == true
              ? "buyer"
              : "client",
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const SplashScreen()),
      (route) => false,
    );
  }

  void clearLoginData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove(StorageKeys.username);
    prefs.remove(StorageKeys.token);
    prefs.remove(StorageKeys.accountType);
    state = state.copyWith(
      token: null,
      isLoggedIn: false,
    );
  }

  saveUserDetailsInSplashScrn(Map<String, dynamic> userDetails) {
    state = state.copyWith(
      userDetails: UserDetailsMdl.fromJson(userDetails),
    );
  }

  Future<bool> fetchToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? token = prefs.getString(StorageKeys.token);
    if (token != null) {
      state = state.copyWith(token: token, isLoggedIn: true);
    } else {
      state = state.copyWith(token: null, isLoggedIn: false);
    }
    return true;
  }

  // Future<void> fetchUserDetails() async {
  //   final userDetails = state.userDetails;
  //   if (userDetails != null) {
  //     state = state.copyWith(userDetails: userDetails);
  //   } else {
  //     // Handle case where user details are not available
  //     // state = state.copyWith(
  //     //     userDetails: );
  //   }
  // }
}
