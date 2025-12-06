import 'package:freezed_annotation/freezed_annotation.dart';

part 'register_scrn_mdl.freezed.dart';

@freezed
abstract class RegisterScrnMdl with _$RegisterScrnMdl {
  factory RegisterScrnMdl({
    required bool isLoading,
  }) = _RegisterScrnMdl;
}
