import 'package:freezed_annotation/freezed_annotation.dart';

part 'main_scrn_mdl.freezed.dart';

@freezed
class MainScrnMdl with _$MainScrnMdl {
  factory MainScrnMdl({
    required int bottomNavIndex,
  }) = _MainScrnMdl;
}
