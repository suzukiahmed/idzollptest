import 'dart:developer';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/history/model/history_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/history/model/user_history_res_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'history_view_mdl.g.dart';

// @Riverpod(keepAlive: true)
@riverpod
class HistoryViewMdl extends _$HistoryViewMdl {
  @override
  HistoryScrnMdl build() {
    return HistoryScrnMdl(
      exportLoading: false,
    );
  }

  void fetchUserHistory() async {
    try {
      state = state.copyWith(
        userHistoryRes: await ApiService.get(
          endpoint: 'api/user/user-history',
          fromJson: UserHistoryResMdl.fromJson,
          headers: {
            'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
          },
        ),
      );
    } catch (e) {
      log('Error fetching user history: $e', level: 3);
    }
  }
}
