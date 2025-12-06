import 'dart:developer';

import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/notification/view/notification_screen.dart';
import 'package:idzo_lite/app/core/utils/helpers/does_asset_exist.dart';
import 'package:idzo_lite/app/core/utils/helpers/launch_url.dart';
import 'package:idzo_lite/app/screens/card_deals/view/card_deal_detail_scrn.dart';
import 'package:idzo_lite/app/screens/card_deals/view_mdl/card_deal_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_network_image.dart';
import 'package:wiredash/wiredash.dart';

class DealsScreen extends ConsumerStatefulWidget {
  const DealsScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DealsScreenState();
}

class _DealsScreenState extends ConsumerState<DealsScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(cardDealViewMdlProvider.notifier).fetchDeals();
  }

  Widget _buildFilterOption(
      String title, IconData icon, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 18,
                color:
                    isSelected ? AppColors.primaryColor : Colors.grey.shade600,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected
                        ? AppColors.primaryColor
                        : Colors.grey.shade700,
                  ),
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 12,
                  color: AppColors.primaryColor,
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    var grids = (size.width / 150).floor();
    final watch = ref.watch(cardDealViewMdlProvider);
    final read = ref.read(cardDealViewMdlProvider.notifier);

    var constraints = BoxConstraints(
      maxWidth: size.width,
      maxHeight: size.height,
    );

    return Scaffold(
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            final userWatch = ref.watch(userViewMdlProvider);
            log("User Info: ${userWatch.userDetails}");
            if (userWatch.userDetails != null) {
              Wiredash.of(context).modifyMetaData(
                (metaData) => metaData
                  ..custom['username'] = userWatch.userDetails?.username
                  ..custom['phone'] = userWatch.userDetails?.phone
                  ..custom['totalEarnings'] =
                      userWatch.userDetails?.totalEarnings
                  ..custom['totalEarningsFy'] =
                      userWatch.userDetails?.totalEarningsFY
                  ..custom['tdsActive'] = userWatch.userDetails?.tdsActive
                  ..custom['name'] =
                      "${userWatch.userDetails?.firstName} ${userWatch.userDetails?.lastName}"
                  ..custom['email'] = userWatch.userDetails?.email,
              );
            }
            Wiredash.of(context).show();
          },
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          elevation: 4,
          hoverElevation: 6,
          highlightElevation: 8,
          heroTag: 'feedback_fab',
          tooltip: 'Share your feedback',
          label: const Text(
            'Feedback',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          icon: const FaIcon(
            FontAwesomeIcons.solidCommentDots,
            size: 20,
          ),
        ),
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              showModalBottomSheet(
                backgroundColor: Colors.transparent,
                elevation: 0,
                isScrollControlled: true,
                useSafeArea: true,
                context: context,
                builder: (BuildContext context) {
                  return Padding(
                    padding: constraints.maxWidth < 600
                        ? const EdgeInsets.all(0)
                        : const EdgeInsets.only(top: 20, bottom: 20),
                    child: ClipRRect(
                      borderRadius: constraints.maxWidth > 600
                          ? const BorderRadius.all(Radius.circular(20))
                          : BorderRadius.zero,
                      child: Scaffold(
                        backgroundColor: Colors.white,
                        appBar: AppBar(
                          title: const Text(
                            "Filter Deals",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          actions: [
                            Container(
                              margin: const EdgeInsets.only(right: 16),
                              child: TextButton(
                                style: ButtonStyle(
                                  backgroundColor: WidgetStateProperty.all(
                                      AppColors.primaryColor.withOpacity(0.1)),
                                  foregroundColor: WidgetStateProperty.all(
                                      AppColors.primaryColor),
                                  padding: WidgetStateProperty.all(
                                      const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8)),
                                  shape: WidgetStateProperty.all(
                                    RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                onPressed: () {
                                  read.clearFilters();
                                  Navigator.pop(context);
                                },
                                child: const Text(
                                  "Clear All",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            )
                          ],
                          elevation: 0,
                          backgroundColor: Colors.white,
                          iconTheme: const IconThemeData(
                              color: AppColors.primaryColor),
                          surfaceTintColor: Colors.transparent,
                        ),
                        body: SafeArea(
                          child: Container(
                            color: Colors.grey.shade50,
                            height: MediaQuery.of(context).size.height,
                            child: Row(
                              children: [
                                // Left side filter options
                                Container(
                                  width: 140,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    border: Border(
                                      right: BorderSide(
                                        color: Colors.grey.shade200,
                                        width: 1,
                                      ),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryColor
                                              .withOpacity(0.05),
                                          border: Border(
                                            bottom: BorderSide(
                                              color: Colors.grey.shade200,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        width: 140,
                                        height: 50,
                                        child: const Text(
                                          "Filter Options",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.black87,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      Consumer(
                                        builder: (context, ref, _) {
                                          final model = ref
                                              .watch(cardDealViewMdlProvider);
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              _buildFilterOption(
                                                "Bank Cards",
                                                Icons.credit_card,
                                                model.filter1Color !=
                                                    Colors.white,
                                                () => read
                                                    .changeFilterScreen("bank"),
                                              ),
                                              _buildFilterOption(
                                                "Stores",
                                                Icons.store,
                                                model.filter2Color !=
                                                    Colors.white,
                                                () => read.changeFilterScreen(
                                                    "store"),
                                              ),
                                              _buildFilterOption(
                                                "Sort By",
                                                Icons.sort,
                                                model.filter3Color !=
                                                    Colors.white,
                                                () => read
                                                    .changeFilterScreen("sort"),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                // Right side filter content
                                Expanded(
                                  child: Container(
                                    color: Colors.white,
                                    child: Consumer(
                                      builder: (context, ref, _) {
                                        final model =
                                            ref.watch(cardDealViewMdlProvider);

                                        if (model.filterScreen == "bank") {
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade50,
                                                  border: Border(
                                                    bottom: BorderSide(
                                                      color:
                                                          Colors.grey.shade200,
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons.credit_card,
                                                      color: AppColors
                                                          .primaryColor,
                                                      size: 20,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text(
                                                      "Select Bank Cards",
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: ListView.builder(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  itemCount: model.cards.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        color: model.isCheckedCard[
                                                                index]
                                                            ? AppColors
                                                                .primaryColor
                                                                .withOpacity(
                                                                    0.05)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                      child: ListTile(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 4,
                                                        ),
                                                        leading:
                                                            Transform.scale(
                                                          scale: 1.1,
                                                          child: Checkbox(
                                                            value: model
                                                                    .isCheckedCard[
                                                                index],
                                                            onChanged:
                                                                (checked) {
                                                              if (checked !=
                                                                  null) {
                                                                read.updateCardCheckbox(
                                                                    index,
                                                                    checked);
                                                              }
                                                            },
                                                            activeColor: AppColors
                                                                .primaryColor,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4),
                                                            ),
                                                          ),
                                                        ),
                                                        title: Text(
                                                          model.cards[index],
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                model.isCheckedCard[
                                                                        index]
                                                                    ? FontWeight
                                                                        .w500
                                                                    : FontWeight
                                                                        .w400,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        } else if (model.filterScreen ==
                                            "store") {
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade50,
                                                  border: Border(
                                                    bottom: BorderSide(
                                                      color:
                                                          Colors.grey.shade200,
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons.store,
                                                      color: AppColors
                                                          .primaryColor,
                                                      size: 20,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text(
                                                      "Select Stores",
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: ListView.builder(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  itemCount:
                                                      model.stores.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        color: model.isCheckedStore[
                                                                index]
                                                            ? AppColors
                                                                .primaryColor
                                                                .withOpacity(
                                                                    0.05)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                      child: ListTile(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 4,
                                                        ),
                                                        leading:
                                                            Transform.scale(
                                                          scale: 1.1,
                                                          child: Checkbox(
                                                            value: model
                                                                    .isCheckedStore[
                                                                index],
                                                            onChanged:
                                                                (checked) {
                                                              if (checked !=
                                                                  null) {
                                                                read.updateStoreCheckbox(
                                                                    index,
                                                                    checked);
                                                              }
                                                            },
                                                            activeColor: AppColors
                                                                .primaryColor,
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4),
                                                            ),
                                                          ),
                                                        ),
                                                        title: Text(
                                                          model.stores[index],
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                model.isCheckedStore[
                                                                        index]
                                                                    ? FontWeight
                                                                        .w500
                                                                    : FontWeight
                                                                        .w400,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        } else if (model.filterScreen ==
                                            "sort") {
                                          return Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade50,
                                                  border: Border(
                                                    bottom: BorderSide(
                                                      color:
                                                          Colors.grey.shade200,
                                                      width: 1,
                                                    ),
                                                  ),
                                                ),
                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons.sort,
                                                      color: AppColors
                                                          .primaryColor,
                                                      size: 20,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text(
                                                      "Sort Options",
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.black87,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                child: ListView.builder(
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 8),
                                                  itemCount:
                                                      model.sortOptions.length,
                                                  itemBuilder:
                                                      (context, sortIndex) {
                                                    final isSelected =
                                                        model.checkedSort ==
                                                            sortIndex;
                                                    return Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 2,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        color: isSelected
                                                            ? AppColors
                                                                .primaryColor
                                                                .withOpacity(
                                                                    0.05)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                      child: ListTile(
                                                        contentPadding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 12,
                                                          vertical: 4,
                                                        ),
                                                        leading:
                                                            Transform.scale(
                                                          scale: 1.1,
                                                          child: Radio<int>(
                                                            value: sortIndex,
                                                            groupValue: model
                                                                .checkedSort,
                                                            onChanged: (value) {
                                                              if (value !=
                                                                  null) {
                                                                read.updateSortOption(
                                                                    value);
                                                              }
                                                            },
                                                            activeColor: AppColors
                                                                .primaryColor,
                                                          ),
                                                        ),
                                                        title: Text(
                                                          model.sortOptions[
                                                              sortIndex],
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                isSelected
                                                                    ? FontWeight
                                                                        .w500
                                                                    : FontWeight
                                                                        .w400,
                                                            color:
                                                                Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          );
                                        }

                                        // Default state - show instruction
                                        return Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.filter_list,
                                                size: 48,
                                                color: Colors.grey.shade400,
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                "Select a filter option",
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: Colors.grey.shade600,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                "Choose from the options on the left\nto filter your deals",
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey.shade500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        floatingActionButton: Container(
                          margin: const EdgeInsets.all(16),
                          child: SizedBox(
                            width: double.infinity,
                            child: FloatingActionButton.extended(
                              backgroundColor: AppColors.primaryColor,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                              },
                              label: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4),
                                child: Text(
                                  "Apply Filters",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.check,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        floatingActionButtonLocation:
                            FloatingActionButtonLocation.centerDocked,
                      ),
                    ),
                  );
                },
              );
            },
            icon: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.tune,
                    color: AppColors.primaryColor,
                    size: 20,
                  ),
                ),
                // Active filter indicator
                Consumer(
                  builder: (context, ref, _) {
                    final model = ref.watch(cardDealViewMdlProvider);
                    final hasActiveFilters =
                        model.isCheckedCard.any((checked) => checked) ||
                            model.isCheckedStore.any((checked) => checked) ||
                            model.checkedSort != 0;

                    if (!hasActiveFilters) return const SizedBox.shrink();

                    return Positioned(
                      top: 0,
                      right: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          title: const BuildTextWidget("IDZO", fontSize: 20),
          actions: [
            TextButton(
                onPressed: () {
                  snackbar(
                    context,
                    "Leaderboard feature coming soon!",
                    snackType: SnackbarType.info,
                  );
                },
                child: BuildTextWidget(
                  "Leaderboard",
                  color: AppColors.primaryColor,
                )),
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
              onPressed: () {
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (context) {
                  return const NotificationScreen();
                }));
              },
            ),
          ],
          centerTitle: true,
        ),
        body: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 10),
                InkWell(
                  onTap: () async {
                    launcUrlFunc('https://youtu.be/d_LOctEC2No');
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BuildTextWidget("Earn from credit card"),
                      SizedBox(width: 10),
                      FaIcon(
                        FontAwesomeIcons.youtube,
                        color: AppColors.red100,
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                InkWell(
                  onTap: () async {
                    launcUrlFunc('https://youtu.be/3-5G2uF4Mu8?feature=shared');
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BuildTextWidget("हिंदी"),
                      SizedBox(width: 10),
                      FaIcon(
                        FontAwesomeIcons.youtube,
                        color: AppColors.red100,
                      ),
                    ],
                  ),
                ),
                const Spacer(
                  flex: 15,
                ),
              ],
            ),
            Expanded(
              child: watch.cardDeal == null
                  ? const Center(child: CircularProgressIndicator())
                  : watch.cardDeal!.data?.data.isEmpty ?? true
                      ? _buildEmptyState(read)
                      : SizedBox(
                          height: double.maxFinite,
                          width: double.maxFinite,
                          child: RefreshIndicator(
                            onRefresh: () => read.fetchDeals(refresh: true),
                            child: DynamicHeightGridView(
                              crossAxisCount: grids,
                              shrinkWrap: true,
                              // physics: const NeverScrollableScrollPhysics(),
                              itemCount: watch.cardDeal!.data!.data.length,
                              builder: (context, index) {
                                final product =
                                    watch.cardDeal?.data!.data[index];

                                final left = (product!.quantity) -
                                    (product.currentQuantity ?? 0);

                                var leftText = "";
                                if (left <= 5) {
                                  leftText = "$left left!";
                                }
                                var tag =
                                    "tag_${(product.service.toLowerCase()).replaceAll(' ', '_')}";
                                if (tag[tag.length - 1] == '_') {
                                  tag = tag.substring(0, tag.length - 1);
                                }
                                List colors =
                                    (product.color.toString()).split(',');
                                for (int i = 0; i < colors.length; i++) {
                                  if (colors[i] == '') {
                                    colors.remove(colors[i]);
                                  }
                                }
                                int colorIndex = 0;

                                for (int i = 0; i < colors.length; i++) {
                                  if (i > 1) {
                                    colorIndex += 1;
                                  }
                                }
                                return SizedBox(
                                  width: 150,
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 10,
                                    ),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(15),
                                      onTap: () {
                                        Navigator.of(context)
                                            .push(MaterialPageRoute(
                                          builder: (context) {
                                            return CardDealDetailScrn(
                                                cardDealModel: product);
                                          },
                                        ));
                                      },
                                      child: Card(
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(15)),
                                        margin: const EdgeInsets.symmetric(
                                            horizontal: 3, vertical: 3),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 0, vertical: 10),
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Row(
                                                children: [
                                                  SizedBox(
                                                    child: Column(
                                                      children: [
                                                        BuildTextWidget(
                                                          leftText,
                                                          color: Colors.red,
                                                          fontSize: 10,
                                                        ),
                                                        SizedBox(
                                                          width: 70,
                                                          height: 90,
                                                          child: CarouselSlider(
                                                            options: CarouselOptions(
                                                                viewportFraction:
                                                                    1,
                                                                pageSnapping:
                                                                    true,
                                                                autoPlay: true,
                                                                padEnds: false),
                                                            items:
                                                                [1, 2].map((i) {
                                                              return Builder(
                                                                builder:
                                                                    (BuildContext
                                                                        context) {
                                                                  return Column(
                                                                    children: [
                                                                      Center(
                                                                        child:
                                                                            Padding(
                                                                          padding:
                                                                              const EdgeInsets.only(
                                                                            left:
                                                                                8.0,
                                                                            right:
                                                                                8,
                                                                          ),
                                                                          child:
                                                                              Center(
                                                                            child:
                                                                                BuildNetworkImage(
                                                                              imageUrl: "https://idzo.in/app/uploads/deals/${product.id}/photo.jpg",
                                                                              fit: BoxFit.contain,
                                                                              height: 70,
                                                                              width: 50,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      colors.contains(
                                                                              "Any Colour:fffff2")
                                                                          ? Padding(
                                                                              padding: const EdgeInsets.only(right: 2),
                                                                              child: CircleAvatar(
                                                                                radius: 5,
                                                                                child: Container(
                                                                                  decoration: const BoxDecoration(
                                                                                    shape: BoxShape.circle,
                                                                                    gradient: LinearGradient(
                                                                                      begin: Alignment.topRight,
                                                                                      end: Alignment.bottomLeft,
                                                                                      colors: [
                                                                                        Colors.blue,
                                                                                        Colors.red,
                                                                                        Colors.green
                                                                                      ],
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            )
                                                                          : Center(
                                                                              child: Row(
                                                                                mainAxisSize: MainAxisSize.min,
                                                                                children: [
                                                                                  Row(
                                                                                    mainAxisSize: MainAxisSize.min,
                                                                                    children: colors.take(2).map<Widget>((color) {
                                                                                      String singleColor = color.toString();
                                                                                      singleColor = singleColor.toUpperCase().replaceAll("#", "");
                                                                                      singleColor = "FF${singleColor.substring(singleColor.length - 6)}";
                                                                                      var hexColor = int.parse(singleColor, radix: 16);

                                                                                      return Padding(
                                                                                        padding: const EdgeInsets.only(right: 2),
                                                                                        child: CircleAvatar(
                                                                                          radius: 5,
                                                                                          backgroundColor: Colors.black,
                                                                                          child: CircleAvatar(
                                                                                            radius: 3.5,
                                                                                            backgroundColor: Color(hexColor),
                                                                                          ),
                                                                                        ),
                                                                                      );
                                                                                    }).toList(),
                                                                                  ),
                                                                                  if (colorIndex != 0)
                                                                                    Padding(
                                                                                      padding: const EdgeInsets.only(bottom: 6),
                                                                                      child: Text(
                                                                                        '+ $colorIndex',
                                                                                        style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold),
                                                                                      ),
                                                                                    ),
                                                                                ],
                                                                              ),
                                                                            ),
                                                                    ],
                                                                  );
                                                                },
                                                              );
                                                            }).toList(),
                                                          ),
                                                        ),
                                                        if (product.gst == true)
                                                          const BuildTextWidget(
                                                            "GST",
                                                            fontSize: 12,
                                                            color:
                                                                AppColors.green,
                                                            fontWeight:
                                                                FontWeight.w600,
                                                          ),
                                                      ],
                                                    ),
                                                  ),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      const Text(
                                                        "Earn",
                                                        style: TextStyle(
                                                            fontSize: 10),
                                                      ),
                                                      Text(
                                                        "₹${product.commission}",
                                                        style: GoogleFonts.poppins(
                                                            color: const Color(
                                                                0xFFa5d27d),
                                                            fontSize: 15,
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                      const SizedBox(
                                                        width: 75,
                                                        child: Divider(
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 45,
                                                        height: 15,
                                                        child: FutureBuilder(
                                                            future: doesAssetExist(
                                                                'asset/images/logos/$tag.svg'),
                                                            builder: (context,
                                                                snapshot) {
                                                              if (snapshot
                                                                      .data ==
                                                                  true) {
                                                                return SvgPicture
                                                                    .asset(
                                                                  'asset/images/logos/$tag.svg',
                                                                  fit: BoxFit
                                                                      .contain,
                                                                );
                                                              }
                                                              return Text(
                                                                product.service
                                                                    .toString(),
                                                                style: const TextStyle(
                                                                    color: Colors
                                                                        .green,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    fontStyle:
                                                                        FontStyle
                                                                            .italic,
                                                                    fontSize:
                                                                        10),
                                                              );
                                                            }),
                                                      ),
                                                      SizedBox(
                                                        width: 75,
                                                        child: RichText(
                                                          maxLines: 2,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          text: TextSpan(
                                                            text:
                                                                "on ${product.card}",
                                                            style: const TextStyle(
                                                                color: AppColors
                                                                    .primaryColor,
                                                                fontFamily:
                                                                    'Poppins',
                                                                fontSize: 10),
                                                            children: const <TextSpan>[],
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(
                                                        width: 75,
                                                        child: Divider(
                                                          color: Colors.grey,
                                                        ),
                                                      ),
                                                      Text(
                                                        "Order price",
                                                        style:
                                                            GoogleFonts.poppins(
                                                                fontSize: 10),
                                                      ),
                                                      Text(
                                                        "₹${product.price}",
                                                        style: const TextStyle(
                                                            fontSize: 15),
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              ),
                                              const Divider(
                                                color: Colors.grey,
                                              ),
                                              SizedBox(
                                                width: 170,
                                                child: Text(
                                                  product.name,
                                                  maxLines: 2,
                                                  overflow: TextOverflow.fade,
                                                  textAlign: TextAlign.center,
                                                  style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.grey),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
            ),
          ],
        ));
  }

  Widget _buildEmptyState(CardDealViewMdl read) {
    return RefreshIndicator(
      onRefresh: () => read.fetchDeals(refresh: true),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          alignment: Alignment.center,
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Empty state icon
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Icon(
                    Icons.credit_card_off,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                ),
                const SizedBox(height: 24),

                // Empty state title
                BuildTextWidget(
                  'No Card Deals Available',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Refresh button
                CustomElevatedButton(
                  text: 'Refresh',
                  onPressed: () => read.fetchDeals(refresh: true),
                  buttonColor: AppColors.primaryColor,
                  textColor: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
