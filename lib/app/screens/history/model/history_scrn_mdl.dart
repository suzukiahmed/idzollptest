import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/history/model/user_history_res_mdl.dart';

part 'history_scrn_mdl.freezed.dart';

@freezed
class HistoryScrnMdl with _$HistoryScrnMdl {
  factory HistoryScrnMdl({
    required bool exportLoading,
    NetworkResponse<UserHistoryResMdl>? userHistoryRes,
  }) = _HistoryScrnMdl;
}
