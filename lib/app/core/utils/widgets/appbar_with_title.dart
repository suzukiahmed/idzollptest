import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

AppBar buildAppBar(
  BuildContext context, {
  required String title,
  Color? bg,
  bool backIcon = false,
  List<Widget>? actions,
}) {
  return AppBar(
    backgroundColor: bg ?? AppColors.light100,
    title: BuildTextWidget(title, fontWeight: FontWeight.bold, fontSize: 19),
    leading: backIcon == false
        ? null
        : IconButton(
            onPressed: () {
              if (!context.mounted) return;
              if (Navigator.canPop(context) &&
                  ModalRoute.of(context)?.isCurrent == true) {
                // ApiHelper.cancelRequest();
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.arrow_back),
          ),
    actions: actions,
  );
}
