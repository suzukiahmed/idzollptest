import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/countown_timer.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_details_scn_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_res_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/deal_accept_res_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/deal_accept_status_enum.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/screens/my_cards/view/my_cards_screen.dart';
import 'package:idzo_lite/app/screens/orders/view/order_details_scrn.dart';
import 'package:idzo_lite/app/screens/orders/view/webview_screen.dart';
import 'package:idzo_lite/app/screens/payments/view/payments_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'card_deal_details_view_mdl.g.dart';

@riverpod
class CardDealDetailsViewMdl extends _$CardDealDetailsViewMdl {
  @override
  CardDealDetailsScnMdl build() {
    return CardDealDetailsScnMdl(
        gstNameCopied: false,
        linksExpanded: false,
        gstNumberCopied: false,
        dealAcceptResponse: null,
        dealAcceptStatus: DealAcceptStatusEnum.notInitiated);
  }

  copyGstName() {
    state = state.copyWith(gstNameCopied: true);

    Future.delayed(Duration(seconds: 1), () {
      state = state.copyWith(gstNameCopied: false);
    });
  }

  copyGstNumber() {
    state = state.copyWith(gstNumberCopied: true);
    Future.delayed(Duration(seconds: 1), () {
      state = state.copyWith(gstNumberCopied: false);
    });
  }

  toggleLinksExpanded() {
    state = state.copyWith(linksExpanded: !state.linksExpanded);
  }

  Future<void> acceptDeal(
    BuildContext context, {
    required CardDealModel cardDealModel,
  }) async {
    final userWatch = ref.watch(userViewMdlProvider);
    state = state.copyWith(
        dealAcceptStatus: DealAcceptStatusEnum.loading,
        dealAcceptResponse: null);
    var acceptData = await ApiService.post(
        endpoint: 'api/user/deals/${cardDealModel.id}/accept',
        fromJson: DealAcceptData.fromJson,
        headers: {"Authorization": "Bearer ${userWatch.token}"});
    state = state.copyWith(dealAcceptResponse: acceptData);
    if (state.dealAcceptResponse?.isSuccessful == true) {
      state = state.copyWith(dealAcceptStatus: DealAcceptStatusEnum.accepted);
      snackbar(context, 'Deal accepted successfully!');
      await showOrderConfirmationDialog(context, cardDealModel);
    } else {
      if (state.dealAcceptResponse!.statusCode == 403 ||
          state.dealAcceptResponse?.statusCode == 404 ||
          state.dealAcceptResponse!.message ==
              "Payment details not found. Please add your payment details to continue accepting deals.") {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const PaymentsScreen(),
          ),
        );
      }
      snackbar(
        context,
        state.dealAcceptResponse?.message ?? 'Failed to accept deal',
        snackType: SnackbarType.error,
      );
      state = state.copyWith(
        dealAcceptStatus: DealAcceptStatusEnum.notInitiated,
        dealAcceptResponse: null,
      );
    }
  }

  Future<void> showOrderConfirmationDialog(
      BuildContext context, CardDealModel cardDealModel) async {
    await showDialog(
      barrierDismissible: false, // Make dialog non-closable
      context: context,
      useSafeArea: true,
      builder: (context) => Consumer(builder: (context, refererence, child) {
        final watch = refererence.watch(cardDealDetailsViewMdlProvider);
        return WillPopScope(
          onWillPop: () async =>
              false, // Prevent back button from closing dialog
          child: Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      top: 9, left: 16, right: 9, bottom: 7),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const BuildTextWidget(
                        "Confirm Order",
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const MainScreen(),
                            ),
                            (route) => false,
                          );
                        },
                        child: const CircleAvatar(
                          backgroundColor: AppColors.borderGrey,
                          radius: 17,
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    // var createdDate = DateTime.parse(
                    //   watch.dealAcceptResponse!.data!.order!.createdTime!,
                    // );

                    final timeleft = 40 * 60 -
                        DateTime.now()
                            .difference(watch.dealAcceptResponse!.data!.order!
                                .createdDateTime!)
                            .inSeconds;
                    return Column(
                      children: [
                        // Product details can be added here using cardDealModel
                        const Gap(16),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  height: 50,
                                  decoration: const BoxDecoration(
                                    color: AppColors.lightGreen,
                                    borderRadius: BorderRadius.only(
                                        bottomLeft: Radius.circular(8),
                                        topLeft: Radius.circular(8)),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      BuildTextWidget(
                                        "Order Price",
                                        fontSize: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Container(
                                  height: 50,
                                  decoration: const BoxDecoration(
                                    color: AppColors.green,
                                    borderRadius: BorderRadius.only(
                                        bottomRight: Radius.circular(8),
                                        topRight: Radius.circular(8)),
                                  ),
                                  child: const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      BuildTextWidget(
                                        "Amount to receive",
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Gap(12),
                        Container(
                          color: AppColors.lightBlue,
                          height: 36,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.account_balance_wallet,
                                color: AppColors.textBlue,
                                size: 18,
                              ),
                              const Gap(10),
                              BuildTextWidget(
                                "Earn ₹${cardDealModel.commission} commission.",
                                color: AppColors.textBlue,
                              )
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: AppColors.borderGrey,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Gap(10),
                              Row(
                                children: [
                                  Gap(10),
                                  BuildTextWidget(
                                    "Idzo Id: ",
                                    color: AppColors.grey40,
                                  ),
                                  BuildTextWidget(
                                    watch.dealAcceptResponse!.data!.order!.id,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                              Divider(
                                height: 20,
                              ),
                              Row(
                                children: [
                                  Gap(10),
                                  BuildTextWidget(
                                    "Time Left: ",
                                    color: AppColors.grey40,
                                  ),
                                  CountdownTimer(
                                    initialSeconds: timeleft,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ],
                              ),
                              const Divider(
                                height: 20,
                              ),
                              const Gap(6),
                              if (timeleft > 0)
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const BuildTextWidget(
                                        "Enter Details Manually"),
                                    const Gap(12),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: CustomElevatedButton(
                                                  text: "Enter Details",
                                                  onPressed: () {
                                                    print("Working Navigation");
                                                    Navigator.of(context)
                                                        .pushReplacement(
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                            OrderDetailsScrn(
                                                          id: watch
                                                              .dealAcceptResponse!
                                                              .data!
                                                              .order!
                                                              .id,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Gap(12),
                                          const Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                  child: Divider(
                                                height: 25,
                                              )),
                                              Gap(12),
                                              BuildTextWidget("Or"),
                                              Gap(12),
                                              Expanded(child: Divider()),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: CustomElevatedButton(
                                                  text: "Order Now",
                                                  onPressed: () {
                                                    Navigator.of(context)
                                                        .pushReplacement(
                                                            MaterialPageRoute(
                                                                builder:
                                                                    (context) {
                                                      bool gstBool = watch
                                                              .dealAcceptResponse!
                                                              .data!
                                                              .order!
                                                              .gst ==
                                                          ',';
                                                      String userName = watch
                                                          .dealAcceptResponse!
                                                          .data!
                                                          .order
                                                          .userName
                                                          .toString();

                                                      String addressName = watch
                                                                  .dealAcceptResponse!
                                                                  .data!
                                                                  .order!
                                                                  .addressName
                                                                  .toString() ==
                                                              'your name '
                                                          ? 'name'
                                                          : watch
                                                              .dealAcceptResponse!
                                                              .data!
                                                              .order!
                                                              .addressName
                                                              .toString()
                                                              .replaceAll(
                                                                  ' ', '');

                                                      bool? nameLeftPosition =
                                                          addressName.contains(
                                                                      'name') ==
                                                                  false
                                                              ? null
                                                              : addressName
                                                                      .substring(
                                                                          0, 4)
                                                                      .contains(
                                                                          'name')
                                                                  ? true
                                                                  : false;

                                                      String addressNameUi =
                                                          nameLeftPosition ==
                                                                  null
                                                              ? addressName
                                                              : nameLeftPosition ==
                                                                      true
                                                                  ? "$userName ${addressName.replaceAll('name', '')}"
                                                                  : '$addressName $userName';

                                                      String finalAddressName =
                                                          addressNameUi
                                                              .replaceAll(
                                                                  'name', '');
                                                      String gstName = "";
                                                      String gstNumber = "";
                                                      if (gstBool) {
                                                        gstName = watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order!
                                                            .gst
                                                            .toString()
                                                            .split(',')[0];
                                                        gstNumber = watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order!
                                                            .gst
                                                            .toString()
                                                            .split(',')[1];
                                                      }
                                                      return AndroidWebViewScreen(
                                                        id: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order!
                                                            .id,
                                                        gst: cardDealModel.gst,
                                                        title:
                                                            cardDealModel.name,
                                                        link: Uri.parse(
                                                            cardDealModel
                                                                .links),
                                                        productTitle:
                                                            cardDealModel.name
                                                                .toString(),
                                                        actualPrice:
                                                            cardDealModel
                                                                .actualPrice
                                                                .toString(),
                                                        orderPrice:
                                                            cardDealModel.price
                                                                .toString(),
                                                        commission:
                                                            cardDealModel
                                                                .commission
                                                                .toString(),
                                                        cashBack: cardDealModel
                                                                    .cashback ==
                                                                'null'
                                                            ? '0'
                                                            : cardDealModel
                                                                .cashback
                                                                .toString(),
                                                        expectedDeliveryTime: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order!
                                                            .id,
                                                        pincode: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order!
                                                            .pincode,
                                                        gstName: cardDealModel
                                                            .gstName,
                                                        gstNo: cardDealModel
                                                            .gstNumber,
                                                        landMark: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order
                                                            .addressLandmark,
                                                        line1: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order
                                                            .addressLine1,
                                                        line2: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order
                                                            .addressLine2,
                                                        name: finalAddressName,
                                                        phoneNumber: watch
                                                            .dealAcceptResponse!
                                                            .data!
                                                            .order
                                                            .addressPhone,
                                                      );
                                                    }));
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          const Gap(16)
                                        ],
                                      ),
                                    )
                                  ],
                                )
                            ],
                          ),
                        )
                      ],
                    );
                  },
                )
              ],
            ),
          ),
        );
      }),
    );
  }
}
