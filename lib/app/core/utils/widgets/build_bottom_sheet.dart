import 'package:flutter/material.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:gap/gap.dart';

Future buildBottomsheet(BuildContext context,
    {required Size size,
    required Widget child,
    bool drag = true,
    Color? bgColor}) {
  return showModalBottomSheet(
      context: context,
      isScrollControlled: true,

      // backgroundColor: themeController.scaffoldBg,
      backgroundColor: AppColors.light100,
      enableDrag: drag,
      builder: (
        context,
      ) {
        return Container(
          width: size.width,
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
            color: AppColors.light100,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Gap(10),
              Container(
                height: 5,
                width: 36,
                decoration: BoxDecoration(
                  color: const Color(0xff3c3c434d),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const Gap(24),
              child,
            ],
          ),
        );
      });
}
