import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/leaderboard/model/leaderboard_res_mdl.dart';

class LeaderboardController extends ChangeNotifier {
  NetworkResponse<LeaderboardResMdl>? leaderboardResponse;
  void fetchLeaderboard() async {
    // leaderboardResponse = await ApiService.makeAdminRequest(
    //   endpoint: 'bbd_diwali_rewards.php',
    //   method: "POST",
    //   fromJson: LeaderboardResMdl.fromJson,
    //   body: {
    //     "username": username ?? "",
    //   },
    //   isFormData: true,
    // );
    notifyListeners();
  }
}
