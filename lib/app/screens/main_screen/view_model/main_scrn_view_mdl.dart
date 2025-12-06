import 'package:idzo_lite/app/screens/main_screen/model/main_scrn_mdl.dart';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod/riverpod.dart';

part 'main_scrn_view_mdl.g.dart';

@riverpod
class MainScrnViewMdl extends _$MainScrnViewMdl {
  @override
  MainScrnMdl build() {
    return MainScrnMdl(bottomNavIndex: 0);
  }

  updateBottomNavIndex(int index) async {
    state = state.copyWith(bottomNavIndex: index);
  }
}
