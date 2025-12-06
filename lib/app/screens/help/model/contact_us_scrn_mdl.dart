import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';

part 'contact_us_scrn_mdl.freezed.dart';

@freezed
abstract class ContactUsScrnMdl with _$ContactUsScrnMdl {
  factory ContactUsScrnMdl({
    NetworkResponse<Map<String, dynamic>>? contactUsRes,
  }) = _ContactUsScrnMdl;
}
