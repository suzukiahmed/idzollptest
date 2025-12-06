import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_selectable_text.dart';
import 'package:idzo_lite/app/screens/auth/view/legacy_login_scrn.dart';

import 'package:idzo_lite/app/screens/auth/view/main_login_scrn.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/card_deal_res_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/model/carddeal_list_model.dart';
import 'package:idzo_lite/app/screens/card_deals/model/deal_accept_status_enum.dart';
import 'package:idzo_lite/app/screens/card_deals/view_mdl/card_deal_details_view_mdl.dart';
import 'package:idzo_lite/app/screens/card_deals/provider/flipkart_stock_provider.dart';
import 'package:idzo_lite/app/screens/card_deals/widgets/flipkart_stock_widget.dart';

import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/helpers/launch_url.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_network_image.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_svg_picture.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_expansion%20_tile.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher_string.dart';

class CardDealDetailScrn extends ConsumerStatefulWidget {
  const CardDealDetailScrn({super.key, required this.cardDealModel});
  // final String id;]
  final CardDealModel cardDealModel;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CardDealDetailScrnState();
}

class _CardDealDetailScrnState extends ConsumerState<CardDealDetailScrn> {
  @override
  void initState() {
    super.initState();
    // Check Flipkart stock if the service is Flipkart
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.cardDealModel.service.toLowerCase() == 'flipkart') {
        ref.read(flipkartStockProvider.notifier).checkStock(
              productUrl: widget.cardDealModel.links,
              productName: widget.cardDealModel.name,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    Color secondaryContainerColor = AppColors.textBlue;
    final watch = ref.watch(cardDealDetailsViewMdlProvider);
    final read = ref.read(cardDealDetailsViewMdlProvider.notifier);

    // final product = dbGet(widget.id, 'Deals');

    return Scaffold(
        body: FrameworkLayout(
            screenApiCall: false,
            apiCall: () {},
            showAppbar: false,
            scrollableBody: true,
            body: (s, p) {
              return SafeArea(
                child: Scaffold(
                  appBar: AppBar(
                    actions: [
                      IconButton(
                        onPressed: () async {
                          final dealName = widget.cardDealModel.name;
                          final cardInfo = widget.cardDealModel.card;
                          final orderPrice = widget.cardDealModel.price;
                          final commission = widget.cardDealModel.commission;
                          final links = widget.cardDealModel.links;

                          // Create formatted message with better readability
                          var text = "🚨 *DEAL ERROR REPORT* 🚨%0A"
                              "-------------------------%0A"
                              "Deal ID: ${widget.cardDealModel.id}%0A"
                              "Product: $dealName%0A"
                              "Card: $cardInfo%0A"
                              "Order price: ₹$orderPrice%0A"
                              "Commission: ₹$commission%0A"
                              "Link: $links%0A"
                              "-------------------------%0A"
                              "Please describe the error below:%0A";

                          try {
                            await launcUrlFunc(
                                "whatsapp://send/?phone=918086062343&text=$text");
                          } catch (e) {
                            snackbar(
                              context,
                              "Unable to open WhatsApp. Please make sure WhatsApp is installed.",
                            );
                          }
                        },
                        icon: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                              border: Border.all(color: AppColors.red80),
                              borderRadius: BorderRadius.circular(8),
                              color: AppColors.red20.withOpacity(0.2)),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.report_problem_outlined,
                                color: AppColors.red80,
                                size: 16,
                              ),
                              Gap(6),
                              BuildTextWidget(
                                "Report Issue",
                                color: AppColors.red80,
                                fontWeight: FontWeight.w500,
                              ),
                              Gap(6),
                              FaIcon(
                                FontAwesomeIcons.whatsapp,
                                color: Colors.green,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          Share.share("""
              Checkout this IDZO deal
                ${widget.cardDealModel.card}
                ${widget.cardDealModel.name}
              Commission:${widget.cardDealModel.commission}
              Order Price:${widget.cardDealModel.price}
              Link: ${widget.cardDealModel.links}
              """);
                        },
                        icon: const FaIcon(
                          FontAwesomeIcons.shareNodes,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  body: Column(
                    children: [
                      earnCommissionCard(
                        commission: widget.cardDealModel.commission.toString(),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0),
                                color: Colors.white,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Gap(16),
                                    productPrimaryDetailsCard(
                                      size,
                                      widget.cardDealModel,
                                    ),
                                    // Show Flipkart stock status if service is Flipkart
                                    if (widget.cardDealModel.service
                                            .toLowerCase() ==
                                        'flipkart')
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Gap(12),
                                          const FlipkartStockStatusWidget(),
                                        ],
                                      ),
                                    const Gap(16),
                                    customPriceTagRow(
                                      AppColors.lightBlue,
                                      secondaryContainerColor,
                                      "Actual Price",
                                      widget.cardDealModel.actualPrice
                                          .toString(),
                                      "Order Price",
                                      widget.cardDealModel.price.toString(),
                                    ),
                                    const Gap(16),
                                    cardDetailsAndPincodeCard(
                                        widget.cardDealModel),
                                    const Gap(25),
                                    const Row(
                                      children: [BuildTextWidget("Color:")],
                                    ),
                                    const Gap(19),
                                    productColorsWidgetList(
                                      widget.cardDealModel.color,
                                    ),
                                    const Gap(16),
                                    _gstDetailsCard(
                                      widget.cardDealModel,
                                    ),
                                    if (widget.cardDealModel.extraInstructions
                                        .isNotEmpty)
                                      extraNoteCard(
                                        extraNote: widget
                                            .cardDealModel.extraInstructions,
                                      ),
                                    const Gap(32),
                                    SizedBox(
                                      width: double.infinity,
                                      child: Builder(builder: (context) {
                                        final width =
                                            MediaQuery.sizeOf(context).width;
                                        final product = widget.cardDealModel;
                                        List<CardDealListModel> gridItems = [
                                          CardDealListModel(
                                            operator: '-',
                                            isActive: product.type == 'cashback'
                                                ? null
                                                : false,
                                            title: "you'll spend",
                                            titleValue:
                                                product.price.toString(),
                                            subtitle1: 'Actual price',
                                            subtitle1Value:
                                                "₹${product.actualPrice}",
                                            subtitle2: "discount",
                                            subtitle2Value:
                                                "₹${product.actualPrice - product.price}",
                                            icon: Icon(
                                              Icons.arrow_circle_up,
                                              color: Colors.red[700],
                                              size: 32,
                                            ),
                                          ),
                                          CardDealListModel(
                                            operator: '+',
                                            title: "You'll receive from IDZO",
                                            titleValue: (product.price -
                                                    int.parse(
                                                        product.cashback) +
                                                    product.commission)
                                                .toString(),
                                            subtitle1: 'cashback',
                                            subtitle1Value:
                                                "₹${product.cashback}",
                                            subtitle2: "Commission",
                                            subtitle2Value:
                                                "₹${product.commission}",
                                            icon: Icon(
                                              Icons.arrow_circle_down,
                                              color: Colors.green[700],
                                              size: 32,
                                            ),
                                          ),
                                          CardDealListModel(
                                            operator: '+',
                                            title: "total you'll receive",
                                            titleValue: (product.price -
                                                    int.parse(
                                                        product.cashback) +
                                                    product.commission +
                                                    int.parse(product.cashback))
                                                .toString(),
                                            subtitle1: 'from IDZO',
                                            subtitle1Value: (product.price -
                                                    int.parse(
                                                        product.cashback) +
                                                    product.commission)
                                                .toString(),
                                            subtitle2: "cashback",
                                            subtitle2Value:
                                                "₹${product.cashback}",
                                            icon: Icon(
                                              Icons.arrow_circle_down,
                                              color: Colors.green[700],
                                              size: 32,
                                            ),
                                          ),
                                          CardDealListModel(
                                            operator: "",
                                            title: "total earnings",
                                            titleValue:
                                                product.commission.toString(),
                                            subtitle1: 'Commission',
                                            subtitle1Value:
                                                "₹${product.commission}",
                                            icon: Icon(
                                              Icons
                                                  .account_balance_wallet_outlined,
                                              color: Colors.blue[700],
                                              size: 32,
                                            ),
                                          ),
                                        ];
                                        List<CardDealListModel>
                                            activeGridItems = [
                                          CardDealListModel(
                                            operator: '+',
                                            title: "Total you'll receive ",
                                            titleValue: (product.price +
                                                    product.commission)
                                                .toString(),
                                            subtitle1: 'spend',
                                            subtitle1Value: "₹${product.price}",
                                            subtitle2: "Commission",
                                            subtitle2Value:
                                                "₹${product.commission}",
                                            icon: Icon(
                                              Icons.arrow_circle_down,
                                              color: Colors.green[700],
                                              size: 32,
                                            ),
                                          ),
                                          CardDealListModel(
                                            operator: "",
                                            title: "total earnings",
                                            titleValue:
                                                product.commission.toString(),
                                            subtitle1: 'Commission',
                                            subtitle1Value:
                                                "₹${product.commission}",
                                            icon: Icon(
                                              Icons
                                                  .account_balance_wallet_outlined,
                                              color: Colors.blue[700],
                                              size: 32,
                                            ),
                                          ),
                                        ];

                                        return DynamicHeightGridView(
                                          shrinkWrap: true,
                                          itemCount: product.type == 'cashback'
                                              ? gridItems.length
                                              : activeGridItems.length,
                                          crossAxisCount: (width / 180).floor(),
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          builder: (context, index) {
                                            return Card(
                                              color: AppColors.light100,
                                              elevation: 1,
                                              child: SizedBox(
                                                // height: 180,
                                                width: 160,
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    //product['price']-product['cashback']+product['commission]
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              8.0),
                                                      child: Row(
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .spaceBetween,
                                                        children: [
                                                          if (product.type ==
                                                                  'cashback' &&
                                                              index == 1)
                                                            Row(
                                                              children: [
                                                                Column(
                                                                  crossAxisAlignment:
                                                                      CrossAxisAlignment
                                                                          .start,
                                                                  children: [
                                                                    BuildTextWidget(
                                                                      "Spend",
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .normal,
                                                                      color: AppColors
                                                                          .dark75,
                                                                      fontSize:
                                                                          8,
                                                                    ),
                                                                    BuildTextWidget(
                                                                      product
                                                                          .price
                                                                          .toString(),
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .normal,
                                                                      color: AppColors
                                                                          .dark75,
                                                                      fontSize:
                                                                          8,
                                                                    ),
                                                                  ],
                                                                ),
                                                                Center(
                                                                  child: BuildTextWidget(
                                                                      '-',
                                                                      // product['type'] ==
                                                                      //         'cashback'
                                                                      //     ? gridItems[index]
                                                                      //         .operator
                                                                      //     : activeGridItems[
                                                                      //             index]
                                                                      //         .operator,
                                                                      color: Colors
                                                                          .black,
                                                                      fontSize:
                                                                          10),
                                                                ),
                                                              ],
                                                            ),

                                                          // product['type'] ==
                                                          //         'cashback'?
                                                          Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              BuildTextWidget(
                                                                product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? gridItems[
                                                                            index]
                                                                        .subtitle1
                                                                    : activeGridItems[
                                                                            index]
                                                                        .subtitle1,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                color: AppColors
                                                                    .dark75,
                                                                fontSize: product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? 8
                                                                    : 12,
                                                              ),
                                                              BuildTextWidget(
                                                                product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? gridItems[
                                                                            index]
                                                                        .subtitle1Value
                                                                    : activeGridItems[
                                                                            index]
                                                                        .subtitle1Value,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .normal,
                                                                color: AppColors
                                                                    .dark75,
                                                                fontSize: product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? 8
                                                                    : 12,
                                                              ),
                                                            ],
                                                          ),
                                                          Center(
                                                            child: BuildTextWidget(
                                                                product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? gridItems[
                                                                            index]
                                                                        .operator
                                                                    : activeGridItems[
                                                                            index]
                                                                        .operator,
                                                                color: AppColors
                                                                    .dark75,
                                                                fontSize: product
                                                                            .type ==
                                                                        'cashback'
                                                                    ? 8
                                                                    : 12),
                                                          ),

                                                          if (product.type ==
                                                                  'cashback'
                                                              ? gridItems[index]
                                                                      .subtitle2 !=
                                                                  null
                                                              : activeGridItems[
                                                                          index]
                                                                      .subtitle2 !=
                                                                  null)
                                                            Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                BuildTextWidget(
                                                                  product.type ==
                                                                          'cashback'
                                                                      ? gridItems[
                                                                              index]
                                                                          .subtitle2!
                                                                      : activeGridItems[
                                                                              index]
                                                                          .subtitle2!,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                  color: AppColors
                                                                      .dark75,
                                                                  fontSize:
                                                                      product.type ==
                                                                              'cashback'
                                                                          ? 8
                                                                          : 12,
                                                                ),
                                                                BuildTextWidget(
                                                                  product.type ==
                                                                          'cashback'
                                                                      ? gridItems[
                                                                              index]
                                                                          .subtitle2Value!
                                                                      : activeGridItems[
                                                                              index]
                                                                          .subtitle2Value!,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                  color: AppColors
                                                                      .dark75,
                                                                  fontSize:
                                                                      product.type ==
                                                                              'cashback'
                                                                          ? 8
                                                                          : 12,
                                                                ),
                                                              ],
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          EdgeInsets.all(8),
                                                      child: const Divider(),
                                                    ),
                                                    Row(
                                                      children: [
                                                        SizedBox(
                                                          child: Column(
                                                            children: [
                                                              // Padding(
                                                              //   padding: const EdgeInsets.only(
                                                              //     top: 15,
                                                              //     right: 8.0,
                                                              //     bottom: 8.0,
                                                              //   ),
                                                              //   child:
                                                              // ),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(8),
                                                                child: SizedBox(
                                                                  width: 100,
                                                                  height: 40,
                                                                  child:
                                                                      BuildTextWidget(
                                                                    product.type ==
                                                                            'cashback'
                                                                        ? gridItems[index]
                                                                            .title
                                                                        : activeGridItems[index]
                                                                            .title,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .normal,
                                                                    color: AppColors
                                                                        .dark75,
                                                                    fontSize:
                                                                        14,
                                                                  ),
                                                                ),
                                                              ),

                                                              // const SizedBox(height: 20),
                                                              Padding(
                                                                padding:
                                                                    EdgeInsets
                                                                        .all(8),
                                                                child:
                                                                    BuildTextWidget(
                                                                  product.type ==
                                                                          'cashback'
                                                                      ? gridItems[
                                                                              index]
                                                                          .titleValue
                                                                      : activeGridItems[
                                                                              index]
                                                                          .titleValue,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  color: Colors
                                                                      .black,
                                                                  fontSize: 26,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        product.type ==
                                                                'cashback'
                                                            ? gridItems[index]
                                                                .icon
                                                            : activeGridItems[
                                                                    index]
                                                                .icon,
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ),
                              const Gap(8),

                              const CustomExpansionTile(
                                  subtitle:
                                      "Please read the below lines carefully",
                                  contentText:
                                      "P.S:- Each links are different colors we needed, sochoose any of them Our payment policy is within 3 working days after delivery, You must order this product from flipkart only You should place this order within 3 hrs of accepting the deal to be valid Never reorder an order that has been cancelled or you can do it after a confirmation from idzo team about the deal. Very important Don't order more than 2 orders using Flipkart axis credit card in a month. All other credit cards are safe to orders maximum times,"),
                              const Gap(8),
                              productLinkArea(
                                widget.cardDealModel,
                              ),
                              const Gap(8),
                              const CustomExpansionTile(
                                  subtitle:
                                      "Please read the below lines carefully",
                                  contentText:
                                      "P.S:- Each links are different colors we needed, sochoose any of them Our payment policy is within 3 working days after delivery, You must order this product from flipkart only You should place this order within 3 hrs of accepting the deal to be valid Never reorder an order that has been cancelled or you can do it after a confirmation from idzo team about the deal. Very important Don't order more than 2 orders using Flipkart axis credit card in a month. All other credit cards are safe to orders maximum times,"),
                              const Gap(8),
                              CustomExpansionTile(
                                title: 'Offer Details',
                                contentText: widget
                                    .cardDealModel.offerDetails?.offerDetails,
                                leadingIcon: Icons.sell,
                              ),
                              // const Gap(8),
                              // CustomExpansionTile(
                              //   title: 'Address',
                              //   contentText: widget.cardDealModel.,
                              //   leadingIcon: Icons.pin_drop_outlined,
                              // ),
                              const Gap(100)
                            ],
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: watch.dealAcceptStatus ==
                                    DealAcceptStatusEnum.loading ||
                                watch.dealAcceptStatus ==
                                    DealAcceptStatusEnum.accepted
                            ? null
                            : () async {
                                if (ref.watch(userViewMdlProvider).token ==
                                    null) {
                                  Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const ScreenLegacyLogin()));
                                  return;
                                }
                                // Call the accept deal function which will show the dialog after success
                                await read.acceptDeal(
                                  context,
                                  cardDealModel: widget.cardDealModel,
                                );
                              },
                        child: Container(
                          height: 56,
                          width: double.infinity,
                          color: watch.dealAcceptStatus ==
                                  DealAcceptStatusEnum.loading
                              ? AppColors.primaryColor.withOpacity(0.6)
                              : watch.dealAcceptStatus ==
                                      DealAcceptStatusEnum.accepted
                                  ? AppColors.green
                                  : AppColors.primaryColor,
                          child: Center(
                            child: watch.dealAcceptStatus ==
                                    DealAcceptStatusEnum.loading
                                ? const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                      Gap(10),
                                      BuildTextWidget(
                                        "Accepting...",
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ],
                                  )
                                : watch.dealAcceptStatus ==
                                        DealAcceptStatusEnum.accepted
                                    ? const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.check_circle_outline,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          Gap(10),
                                          BuildTextWidget(
                                            "Deal Accepted",
                                            color: Colors.white,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ],
                                      )
                                    : const BuildTextWidget(
                                        "ACCEPT",
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }));
  }

  Widget _gstDetailsCard(CardDealModel data) {
    final watch = ref.watch(cardDealDetailsViewMdlProvider);
    final read = ref.read(cardDealDetailsViewMdlProvider.notifier);
    return data.gst
        ? Container(
            // padding: const EdgeInsets.symmetric(horizontal: 16),
            color: AppColors.light100,
            width: double.infinity,
            child: Column(
              children: [
                Row(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: BuildTextWidget(
                        "GST Details",
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: AppColors.light100,
                    border: Border.all(color: AppColors.borderGrey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Gap(10),
                      _buildAddressRow(
                        "GST Name:",
                        data.gstName,
                        selectedColor: watch.gstNameCopied
                            ? AppColors.primaryColor
                                .withAlpha((0.1 * 255).toInt())
                            : Colors.transparent,
                        onTap: () {
                          read.copyGstName();
                        },
                      ),
                      _buildAddressRow(
                        "GST Number",
                        data.gstNumber,
                        showDivider: false,
                        selectedColor: watch.gstNumberCopied
                            ? AppColors.primaryColor
                                .withAlpha((0.1 * 255).toInt())
                            : Colors.transparent,
                        onTap: () {
                          read.copyGstNumber();
                        },
                      ),
                      const Gap(10),
                    ],
                  ),
                ),
              ],
            ),
          )
        : const SizedBox();
  }

  Widget _buildAddressRow(String label, String? value,
      {bool showDivider = true,
      Color selectedColor = Colors.transparent,
      Function()? onTap}) {
    return Column(
      children: [
        Container(
          color: selectedColor,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  flex: 2,
                  child: BuildTextWidget(
                    label,
                    textAlign: TextAlign.start,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                Expanded(
                  flex: 5,
                  child: BuildTextWidget(
                    value.toString(),
                    fontSize: 14,
                    textAlign: TextAlign.start,
                    color: AppColors.grey40,
                  ),
                ),
                InkWell(
                  child: const Icon(Icons.copy,
                      size: 18, color: AppColors.primaryColor),
                  onTap: () {
                    if (onTap != null) {
                      onTap();
                    }
                    Clipboard.setData(
                      ClipboardData(
                        text: value.toString(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Column(
            children: [
              const Divider(
                color: AppColors.borderGrey,
                height: 1,
              ),
            ],
          ),
      ],
    );
  }

  Container productLinkArea(CardDealModel data) {
    final watch = ref.watch(cardDealDetailsViewMdlProvider);
    final read = ref.read(cardDealDetailsViewMdlProvider.notifier);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      color: Colors.white,
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: BuildTextWidget(
              "Product Link",
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          Container(
            color: AppColors.light40,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: BuildTextWidget(
                      watch.linksExpanded ? data.links : "Link 1",
                      color: AppColors.primaryColor,
                      textAlign: TextAlign.start,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      read.toggleLinksExpanded();
                    },
                    icon: Icon(
                      watch.linksExpanded
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                  // BuildSelectableText(
                  //   data.links,
                  //   textAlign: TextAlign.start,
                  //   maxLines: 2,
                  //   decoration: TextDecoration.underline,
                  //   textOverflow: TextOverflow.ellipsis,
                  // ),
                ],
              ),
            ),
          ),
          const Gap(12),
          // SizedBox(
          //   width: double.infinity,
          //   child: Visibility(
          //     visible: watch.linksExpanded,
          //     child: ListView(
          //       physics: NeverScrollableScrollPhysics(),
          //       shrinkWrap: true,
          //       children: [
          //         _buildAddressRow("Link1", data.link1,
          //             valueColor: AppColors.primaryColor),
          //         _buildAddressRow("Link2", data.link2,
          //             valueColor: AppColors.primaryColor),
          //         _buildAddressRow("Link3", data.link3,
          //             valueColor: AppColors.primaryColor),
          //         _buildAddressRow("Link4", data.link4,
          //             valueColor: AppColors.primaryColor),
          //         _buildAddressRow("Link5", data.link5,
          //             valueColor: AppColors.primaryColor),
          //         _buildAddressRow("Link6", data.link6,
          //             valueColor: AppColors.primaryColor),
          //       ],
          //     ),
          //   ),
          // ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: CustomElevatedButton(
                  text: "COPY LINK",
                  onPressed: () {
                    Clipboard.setData(
                      ClipboardData(text: data.links),
                    );
                  },
                  color: AppColors.primaryColor,
                  buttonColor: AppColors.lightBlue2,
                  elevation: 0,
                  icon: const Icon(
                    Icons.content_copy,
                    size: 22,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              const Gap(12),
              Expanded(
                child: CustomElevatedButton(
                  text: "Check Stock",
                  onPressed: () async {
                    await launchUrlString(data.links);
                  },
                  buttonColor: AppColors.primaryColor,
                  elevation: .5,
                  icon: const Icon(
                    Icons.open_in_new,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const Gap(12)
        ],
      ),
    );
  }

  Widget productColorsWidgetList(String color) {
    List<String> colors = (color.toString()).split(',');
    for (int i = 0; i < colors.length; i++) {
      if (colors[i] == '') {
        colors.remove(colors[i]);
      }
    }

    return colors.contains("Any Colour:fffff2")
        ? Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.borderGrey,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 28,
                    width: 28,
                    decoration: BoxDecoration(
                      gradient: const SweepGradient(
                        colors: [Colors.blue, Colors.red, Colors.green],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Gap(8),
                  const BuildTextWidget(
                    "Any Colour",
                    color: AppColors.blackText,
                  )
                ],
              ),
            ),
          )
        : Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            runAlignment: WrapAlignment.start,
            children: List.generate(
              colors.length,
              (index) {
                String singleColor = colors[index];
                // var colourName = singleColor.substring(0, singleColor.length - 7);
                singleColor = singleColor.toUpperCase().replaceAll("#", "");

                singleColor =
                    "FF${singleColor.substring(singleColor.length - 6)}";
                String colorName =
                    colors[index].substring(0, colors[index].length - 8);

                var hexColor = int.parse(singleColor, radix: 16);
                return Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.borderGrey,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 28,
                          width: 28,
                          decoration: BoxDecoration(
                            color: Color(hexColor),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const Gap(8),
                        BuildTextWidget(
                          colorName,
                          color: AppColors.blackText,
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          );
    //  colors.contains(
    //                                                             "Any Colour:fffff2")
    //                                                         ? Padding(
    //                                                             padding:
    //                                                                 const EdgeInsets
    //                                                                     .only(
    //                                                                     right:
    //                                                                         2),
    //                                                             child:
    //                                                                 CircleAvatar(
    //                                                               radius: 5,
    //                                                               child:
    //                                                                   Container(
    //                                                                 decoration:
    //                                                                     const BoxDecoration(
    //                                                                         shape:
    //                                                                             BoxShape.circle,
    //                                                                         gradient: LinearGradient(
    //                                                                           begin: Alignment.topRight,
    //                                                                           end: Alignment.bottomLeft,
    //                                                                           colors: [
    //                                                                             Colors.blue,
    //                                                                             Colors.red,
    //                                                                             Colors.green
    //                                                                           ],
    //                                                                         )),
    //                                                               ),
    //                                                             ),
    //                                                           )
    //                                                         :
  }

  Container extraNoteCard({
    String? extraNote,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.infoYellow,
      ),
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8.0,
          vertical: 16,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.sticky_note_2,
                ),
                Gap(8),
                BuildTextWidget(
                  "Extra Note",
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
            const Gap(8),
            BuildTextWidget(
              extraNote.toString(),
              textAlign: TextAlign.start,
            ),
          ],
        ),
      ),
    );
  }

  Container cardDetailsAndPincodeCard(CardDealModel data) {
    return Container(
      // height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColors.borderGrey,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Icon(
                  Icons.credit_card,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Gap(10),
                  const BuildTextWidget(
                    "Card To use",
                    fontSize: 12,
                  ),
                  const Gap(4),
                  BuildTextWidget(
                    data.card,
                    fontSize: 12,
                    color: AppColors.darkBlue,
                  ),
                ],
              )
            ],
          ),
          Column(
            children: [
              const Divider(
                color: AppColors.borderGrey,
              ),
              Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(
                      13.5,
                      13.5,
                      8,
                      13.5,
                    ),
                    child: BuildTextWidget(
                      "Pin Code:",
                    ),
                  ),
                  BuildSelectableText(
                    data.address?.pincode ?? '',
                    color: AppColors.darkBlue,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: data.address?.pincode ?? ''));
                    },
                    icon: const Icon(
                      Icons.content_copy,
                      size: 20,
                    ),
                  ),
                  const Gap(16),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  Row customPriceTagRow(
      Color primaryContainerColor,
      Color secondaryContainerColor,
      String title1,
      String price1,
      String title2,
      String price2) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: primaryContainerColor,
              borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(8), topLeft: Radius.circular(8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BuildTextWidget(
                  title1,
                  fontSize: 12,
                ),
                const Gap(2),
                BuildTextWidget(
                  "₹$price1",
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: secondaryContainerColor,
              borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(8),
                  bottomRight: Radius.circular(8)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BuildTextWidget(
                  title2,
                  fontSize: 12,
                  color: Colors.white,
                ),
                const Gap(2),
                BuildTextWidget(
                  '₹$price2',
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Row productPrimaryDetailsCard(Size size, CardDealModel data) {
    var tag = "tag_${(data.service.toLowerCase()).replaceAll(' ', '_')}";
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(8),
        SizedBox(
          height: 95,
          width: size.width - 77 - 40,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                  height: 18,
                  width: 73,
                  child: BuildSvgPicture(
                      assetPath: "asset/images/logos/$tag.svg",
                      placeholder: Text(
                        data.service.toString(),
                        style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                            fontSize: 10),
                      ))),
              const Gap(10),
              BuildTextWidget(
                data.name,
                fontWeight: FontWeight.w400,
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
        Column(
          children: [
            BuildNetworkImage(
              imageUrl:
                  "https://idzo.in/app/uploads/deals/${data.id}/photo.jpg",
              fit: BoxFit.contain,
              height: 77,
              width: 77,
            ),
          ],
        ),
      ],
    );
  }

  Container earnCommissionCard({
    required String commission,
  }) {
    return Container(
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
            "Earn ₹$commission commission.",
            color: AppColors.textBlue,
          )
        ],
      ),
    );
  }
}

// Helper model class for card information
class _CardInfoModel {
  final String operator;
  final String title;
  final String titleValue;
  final String subtitle1;
  final String subtitle1Value;
  final String? subtitle2;
  final String? subtitle2Value;
  final Icon icon;

  _CardInfoModel({
    required this.operator,
    required this.title,
    required this.titleValue,
    required this.subtitle1,
    required this.subtitle1Value,
    this.subtitle2,
    this.subtitle2Value,
    required this.icon,
  });
}
