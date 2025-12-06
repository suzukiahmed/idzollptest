import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_scrn_mdl.freezed.dart';

@freezed
class SettingsScrnMdl with _$SettingsScrnMdl {
  factory SettingsScrnMdl({
    required bool logoutLoading,
  }) = _SettingsScrnMdl;
}
