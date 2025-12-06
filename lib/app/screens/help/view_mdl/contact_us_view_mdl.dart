import 'dart:developer';

import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/help/model/contact_us_scrn_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'contact_us_view_mdl.g.dart';

@riverpod
class ContactUsViewMdl extends _$ContactUsViewMdl {
  @override
  ContactUsScrnMdl build() {
    return ContactUsScrnMdl(
      contactUsRes: null,
    );
  }

  void fetchContactUs() async {
    var contactUsData = await ApiService.post(
      endpoint: "api/user/public-data",
      successStatus: 200,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      fromJson: (json) => json,
    );

    state = state.copyWith(
      contactUsRes: contactUsData,
    );
  }
}
