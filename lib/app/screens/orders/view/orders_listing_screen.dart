import 'package:dynamic_height_grid_view/dynamic_height_grid_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/helpers/debouncer.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_network_image.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_svg_picture.dart';
import 'package:idzo_lite/app/core/utils/widgets/countown_timer.dart';
import 'package:idzo_lite/app/screens/main_screen/view_model/main_scrn_view_mdl.dart';
import 'package:idzo_lite/app/screens/notification/view/notification_screen.dart';
import 'package:idzo_lite/app/screens/orders/model/order_listing_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_scrn_mdl.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:idzo_lite/app/screens/orders/view/order_details_scrn.dart';
import 'package:idzo_lite/app/screens/orders/view_model/order_scrn_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/screens/orders/view/bulk_archive_result_dialog.dart';
import 'package:url_launcher/url_launcher.dart';

class OrdersListingScreen extends ConsumerStatefulWidget {
  const OrdersListingScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _OrdersListingScreenState();
}

class _OrdersListingScreenState extends ConsumerState<OrdersListingScreen> {
  final ScrollController _scrollController = ScrollController();
  double _previousScrollPosition = 0.0;
  bool isScrolling = false;
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final read = ref.read(orderScrnViewMdlProvider.notifier);
    _scrollController.addListener(() {
      // Add a debounce for scroll events
      if (!isScrolling) {
        isScrolling = true;

        // Check if we're at the bottom of the list for pagination
        if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent) {
          // Load more data when at the bottom
          read.fetchOrders(context, loadMore: true);
        }

        // Only update UI state when the scroll has gone a significant distance
        if ((_scrollController.position.pixels - _previousScrollPosition)
                .abs() >
            10) {
          if (_scrollController.position.pixels > _previousScrollPosition) {
            // Scrolling down
            if (mounted) {
              read.toggleSortActive(false);
            }
          } else if (_scrollController.position.pixels <
              _previousScrollPosition) {
            // Scrolling up
            if (mounted) {
              read.toggleSortActive(false);
            }
          }
          _previousScrollPosition = _scrollController.position.pixels;
        }

        // Reset the debounce flag after a short delay
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            isScrolling = false;
          }
        });
      }
    });
    read.fetchOrders(context);
  }

  @override
  void dispose() {
    _scrollController.removeListener(() {});
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.read(orderScrnViewMdlProvider.notifier);
    final watch = ref.watch(orderScrnViewMdlProvider);
    return Scaffold(
      appBar: AppBar(
        // leading: const Icon(Icons.tune),
        title: const BuildTextWidget("Orders", fontSize: 20),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const NotificationScreen(),
                ),
              );
            },
          ),
        ],
        centerTitle: true,
      ),
      body: Column(
        children: [
          _searchContainer(read, watch, context),
          Expanded(
            child: FrameworkLayout(
              showAppbar: false,
              scrollableBody: false,
              emptyApiListData:
                  watch.orderListingResponse?.data?.data.isEmpty ?? false,
              emptyApiListAddContent:
                  "No orders found. Try placing an order to see it here.",
              apiData: watch.orderListingResponse,
              enablePullToRefresh: true,
              onRefresh: () => read.fetchOrders(context, isRefresh: true),
              pagination: () => read.fetchOrders(context, loadMore: true),
              customEmptyWidget: _buildEmptyState(read, context),
              body: (s, p) => _buildOrdersList(watch, context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchContainer(
      OrderScrnViewMdl read, OrderScrnMdl watch, BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Search orders...",
                        hintStyle: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                        ),
                        prefixIcon: Container(
                          padding: const EdgeInsets.all(12),
                          child: const Icon(
                            Icons.search_rounded,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                        ),
                        suffixIcon: Container(
                          margin: const EdgeInsets.only(right: 4),
                          child: IconButton(
                            onPressed: () async {
                              read.toggleSortActive(true, iconTap: true);
                            },
                            icon: AnimatedRotation(
                              turns: watch.sortActive ? 0.5 : 0,
                              duration: const Duration(milliseconds: 300),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: watch.sortActive
                                      ? AppColors.primaryColor
                                      : AppColors.light40,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.tune_rounded,
                                  color: watch.sortActive
                                      ? Colors.white
                                      : AppColors.grey40,
                                  size: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderSide: BorderSide.none,
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: Colors.grey[200]!,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(
                            color: AppColors.primaryColor,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(16.0),
                        ),
                      ),
                      onChanged: (value) {
                        Debouncer debouncer = Debouncer(milliseconds: 1500);
                        debouncer.run(() {
                          read.fetchOrders(
                            context,
                            searchValue: value,
                          );
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: watch.bulkMoveToArchiveLoading
                        ? null
                        : () {
                            // Add archive functionality here
                            read.bulkMoveToArchive(context, onSuccess: () {
                              // Show dialogue with the response data
                              final response = ref
                                  .read(orderScrnViewMdlProvider)
                                  .bulkMoveToArchiveResponse;
                              if (response != null &&
                                  response.isSuccessful &&
                                  response.data != null) {
                                BulkArchiveResultDialog.show(
                                  context: context,
                                  response: response.data!,
                                );
                              } else if (response != null &&
                                  !response.isSuccessful) {
                                // Show error dialog when API call fails
                                BulkArchiveResultDialog.showError(
                                  context: context,
                                  title: "Archive Failed",
                                  message: response.message.isNotEmpty
                                      ? response.message
                                      : "Failed to archive orders. Please try again.",
                                );
                              }
                            });
                          },
                    icon: watch.bulkMoveToArchiveLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primaryColor,
                              ),
                            ),
                          )
                        : const Icon(
                            Icons.archive_outlined,
                            color: AppColors.primaryColor,
                            size: 20,
                          ),
                    tooltip: "Archive",
                  ),
                ),
              ],
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            height: watch.sortActive ? null : 0,
            child: watch.sortActive
                ? Container(
                    margin: const EdgeInsets.only(top: 12),
                    child: _sortContainer(watch, context, read),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _sortContainer(
      OrderScrnMdl watch, BuildContext context, OrderScrnViewMdl read) {
    return Container(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width - 32,
        maxHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(
                  Icons.sort_rounded,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                const Text(
                  "Sort Options",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryColor,
                  ),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => read.toggleSortActive(false),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: Colors.grey[200],
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: watch.sortOptions.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey[100],
                indent: 16,
                endIndent: 16,
              ),
              itemBuilder: (context, index) {
                final isSelected = watch.selectedSortOption.contains(
                  watch.sortOptions[index],
                );
                return InkWell(
                  onTap: () {
                    read.sort(watch.sortOptions[index]);
                    read.fetchOrders(context, refresh: true);
                    // Auto-close sort after selection
                    Future.delayed(const Duration(milliseconds: 300), () {
                      read.toggleSortActive(false);
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primaryColor
                                : Colors.transparent,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : Colors.grey[400]!,
                              width: 2,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: isSelected
                              ? const Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 12,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            watch.sortOptions[index],
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : Colors.grey[700],
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.keyboard_arrow_right_rounded,
                            color: AppColors.primaryColor,
                            size: 18,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool otpvalidation(String value) {
    if (value.length > 3 && value.length < 9) {
      return true;
    }
    return false;
  }

  bool isTrackingIdValid(String dropdownValue, String? value) {
    bool isNumeric(String val) {
      return double.tryParse(val) != null;
    }

    bool isFirst4alpha(String val) {
      var first4 = val.substring(0, 4);
      return (RegExp(r'^[A-Z]+$').hasMatch(first4));
    }

    bool isLast10num(String val) {
      var last10 = val.substring(val.length - 10);
      return (RegExp(r'^[0-9]+$').hasMatch(last10));
    }

    if (value == null || value.isEmpty) {
      return false;
    }

    if (dropdownValue == "Ekart") {
      // Ekart tracking ID validation criteria
      if (value.length != 14 ||
          !value.startsWith("FMPP") ||
          !isFirst4alpha(value) ||
          !isLast10num(value)) {
        return false;
      }
    } else if (dropdownValue == "Ecom Express") {
      // Ecom Express tracking ID validation criteria
      if (!isNumeric(value) || value.length < 9) {
        return false;
      }
    } else if (dropdownValue == "Delhivery") {
      // Delhivery tracking ID validation criteria
      if (!isNumeric(value) || value.length < 10) {
        return false;
      }
    } else if (dropdownValue == "Amazon Shipping") {
      // Amazon Shipping tracking ID validation criteria
      if (!isNumeric(value)) {
        return false;
      }
    } else if (dropdownValue == "Blue Dart") {
      // Blue Dart tracking ID validation criteria
      if (!isNumeric(value) || value.length != 11) {
        return false;
      }
    } else if (dropdownValue == "Other") {
      if (value == '') {
        return false;
      }
      // No specific validation for "Other" option
    }

    return true;
  }

  Widget orderStatus({required String title, required String price}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 5,
          ),
          child: BuildTextWidget(title,
              fontSize: 12,
              color: AppColors.dark25,
              textAlign: TextAlign.start),
        ),
        Container(
          width: 85,
          decoration: BoxDecoration(
              border: Border.all(
                color: AppColors.dark25,
              ),
              borderRadius: BorderRadius.circular(8)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 15),
            child: BuildTextWidget(price,
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 12),
          ),
        )
      ],
    );
  }

  // Custom empty state widget
  Widget _buildEmptyState(OrderScrnViewMdl read, BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const Gap(24),
            const BuildTextWidget(
              "No Orders Yet",
              fontSize: 24,
              fontWeight: FontWeight.bold,
              textAlign: TextAlign.center,
            ),
            const Gap(12),
            BuildTextWidget(
              "Accept new orders!",
              fontSize: 16,
              color: Colors.grey[600] ?? Colors.grey,
              textAlign: TextAlign.center,
            ),
            const Gap(40),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to deals or home screen
                final read = ref.read(mainScrnViewMdlProvider.notifier);
                read.updateBottomNavIndex(0);
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text("Accept New Deal"),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const Gap(16),
            TextButton(
              onPressed: () {
                read.fetchOrders(context, isRefresh: true);
              },
              child: const Text(
                "Refresh",
                style: TextStyle(
                  color: AppColors.primaryColor,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Build orders list with proper null safety and error handling
  Widget _buildOrdersList(OrderScrnMdl watch, BuildContext context) {
    final orderData = watch.orderListingResponse?.data?.data;

    // Additional null safety check
    if (orderData == null || orderData.isEmpty) {
      return const SizedBox.shrink();
    }

    return Form(
      key: _formKey,
      child: DynamicHeightGridView(
        crossAxisCount: 1,
        shrinkWrap: true,
        // physics: const NeverScrollableScrollPhysics(),
        itemCount: orderData.length,
        builder: (context, index) {
          // Additional safety check for individual items
          if (index >= orderData.length) {
            return const SizedBox.shrink();
          }

          final order = orderData[index];

          // Get tag for the service with null safety
          var tag =
              "tag_${(order.service?.toString().toLowerCase() ?? 'unknown').replaceAll(' ', '_')}";
          if (tag.endsWith('_')) {
            tag = tag.substring(0, tag.length - 1);
          }

          // adapt reference UI: richer card layout using our model fields
          final status = order.status?.toString() ?? 'Unknown';
          final createdTime = order.createdTime?.toString() ?? '';
          final courier = order.courier ?? '';
          // compute display values from numeric model fields
          final commissionDisplay =
              (order.commission != 0.0) ? order.commission.toString() : '-';
          final amountReceive = (order.toReceive != 0)
              ? order.toReceive.toString()
              : ((order.orderPrice != 0.0) ? order.orderPrice.toString() : '');

          return Padding(
            padding:
                EdgeInsets.only(bottom: orderData.length == index ? 3000 : 6),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => OrderDetailsScrn(
                      id: order.id,
                    ),
                  ),
                );
              },
              child: Card(
                margin:
                    const EdgeInsets.only(left: 8, right: 8, top: 6, bottom: 6),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          // service/tag icon area (placeholder svg from assets)
                          SizedBox(
                            width: 55,
                            child: Column(
                              children: [
                                // image for service tag if available in assets, fallback to text
                                // use asset name based on order.service if present
                                if ((order.service ?? '').isNotEmpty)
                                  SizedBox(
                                    width: 45,

                                    height: 15,
                                    child: BuildSvgPicture(
                                      assetPath:
                                          'asset/images/logos/tag_${(order.service.toString().toLowerCase().replaceAll(' ', '_')).replaceAll(' ', '_')}.svg',
                                      placeholder: Text(
                                        order.service ?? '',
                                        style: const TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold,
                                          fontStyle: FontStyle.italic,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                    // child: SvgPicture.asset(
                                    //   'asset/images/logos/tag_${(order.service.toString().toLowerCase().replaceAll(' ', '_')).replaceAll(' ', '_')}.svg',
                                    //   package: null,
                                    //   errorBuilder: (context, err, stack) => Text(
                                    //     order.service ?? '',
                                    //     style: const TextStyle(
                                    //       color: Colors.green,
                                    //       fontWeight: FontWeight.bold,
                                    //       fontStyle: FontStyle.italic,
                                    //       fontSize: 10,
                                    //     ),
                                    //   ),
                                    // ),
                                  )
                                else
                                  const SizedBox.shrink()
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                orderStatus(
                                    title: "Commission",
                                    price: commissionDisplay),
                                orderStatus(
                                    title: "Amount to receive",
                                    price: '₹$amountReceive'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // middle content
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: BuildNetworkImage(
                            imageUrl:
                                "https://idzo.in/app/uploads/deals/${order.dealId ?? ''}/photo.jpg",
                            height: 40,
                            width: 50,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: AppColors.primaryColor),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 6),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(
                                            radius: 7,
                                            backgroundColor: (status ==
                                                        'Incorrect Delivery Details' ||
                                                    status ==
                                                        'Incorrect Shipment' ||
                                                    status ==
                                                        'Marked delivered incorrectly' ||
                                                    status == "Timed Out")
                                                ? Colors.red
                                                : Colors.green,
                                            child: CircleAvatar(
                                              radius: 6,
                                              child: Icon(
                                                Icons.more_horiz_outlined,
                                                color: (status == 'Incorrect Delivery Details' ||
                                                        status ==
                                                            'Incorrect Shipment' ||
                                                        status ==
                                                            'Marked delivered incorrectly' ||
                                                        status == "Timed Out" ||
                                                        status
                                                            .toLowerCase()
                                                            .contains(
                                                                'incorrect'))
                                                    ? Colors.red
                                                    : null,
                                                size: 10,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          BuildTextWidget(
                                            status == 'Scanned'
                                                ? 'Out For Delivery'
                                                : status,
                                            color: (status == 'Incorrect Delivery Details' ||
                                                    status ==
                                                        'Incorrect Shipment' ||
                                                    status ==
                                                        'Marked delivered incorrectly' ||
                                                    status == "Timed Out" ||
                                                    status
                                                        .contains('Incorrect'))
                                                ? Colors.red
                                                : Colors.green,
                                            fontWeight: FontWeight.w500,
                                            fontSize: 12,
                                          ),
                                          if (status == "Initiated")
                                            Builder(
                                              builder: (context) {
                                                // Safely parse the created time and handle timezone correctly
                                                final createdTimeString = watch
                                                    .orderListingResponse
                                                    ?.data
                                                    ?.data[index]
                                                    .createdTime;
                                                int timeLeft;

                                                // if (createdTimeString != null && createdTimeString.isNotEmpty) {
                                                // Parse ISO 8601 string like "2025-10-30T12:01:00.000000Z"
                                                final createdDate =
                                                    DateTime.parse(
                                                            createdTimeString!)
                                                        .toLocal();

                                                final currentDate =
                                                    DateTime.now();
                                                final difference = currentDate
                                                    .difference(createdDate);

                                                // 40 minutes = 40 * 60 seconds
                                                timeLeft = 40 * 60 -
                                                    difference.inSeconds;

                                                return Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    const Gap(5),
                                                    const BuildTextWidget(
                                                        "Time Left :",
                                                        fontSize: 10,
                                                        color: AppColors
                                                            .primaryColor),
                                                    CountdownTimer(
                                                      initialSeconds: timeLeft,
                                                      timerEntTitle:
                                                          "Timed Out",
                                                      color: AppColors
                                                          .primaryColor,
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ],
                                                );
                                              },
                                            )
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Gap(10),
                                  if (status == 'Scanned' &&
                                      (order.otp == null || order.otp == ''))
                                    const Icon(Icons.info, color: Colors.red)
                                ],
                              ),
                              const SizedBox(height: 8),
                              SelectableText(
                                order.name ?? '',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.credit_score_rounded,
                                      size: 12),
                                  const SizedBox(width: 4),
                                  BuildTextWidget(order.card ?? '',
                                      color: Colors.blue, fontSize: 10),
                                ],
                              ),
                              BuildTextWidget(
                                "Ordered on ${createdTime.replaceRange(10, null, '')}",
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                        )
                      ],
                    ),

                    if (status == "Ordered")
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Tracking ID input field
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: SizedBox(
                                          height: 35,
                                          child: TextFormField(
                                            validator: (value) {
                                              if (!isTrackingIdValid(
                                                  order.selectedCourier ??
                                                      watch.couriers.first,
                                                  value)) {
                                                return 'Invalid Tracking ID';
                                              }
                                              return null;
                                            },
                                            initialValue:
                                                order.enteredTrackingId,
                                            onChanged: (value) {
                                              final read = ref.read(
                                                orderScrnViewMdlProvider
                                                    .notifier,
                                              );
                                              read.updateTrackingId(
                                                  index, value);
                                            },
                                            decoration: InputDecoration(
                                              hintText: order.trackingId ??
                                                  "Enter tracking ID",
                                              hintStyle:
                                                  const TextStyle(fontSize: 11),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                borderSide: const BorderSide(
                                                    color: AppColors.grey40),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                borderSide: const BorderSide(
                                                    color:
                                                        AppColors.primaryColor),
                                              ),
                                              contentPadding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 8),
                                            ),
                                            style:
                                                const TextStyle(fontSize: 11),
                                            key: ValueKey('tracking_id_$index'),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Save button
                                      Container(
                                        height: 35,
                                        child: ElevatedButton(
                                          onPressed: watch.orderUpdating
                                              ? null
                                              : () {
                                                  if (_formKey.currentState!
                                                      .validate()) {
                                                    final read = ref.read(
                                                        orderScrnViewMdlProvider
                                                            .notifier);
                                                    final trackingId = order
                                                            .enteredTrackingId ??
                                                        '';
                                                    final selectedCourier =
                                                        order.selectedCourier ??
                                                            watch
                                                                .couriers.first;

                                                    if (trackingId.isEmpty) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                              "Please enter tracking ID"),
                                                          backgroundColor:
                                                              Colors.red,
                                                        ),
                                                      );
                                                      return;
                                                    }

                                                    // Validate custom courier name if "Other" is selected
                                                    if (selectedCourier ==
                                                        "Other") {
                                                      final courierName = order
                                                              .enteredCourierName ??
                                                          '';
                                                      if (courierName.isEmpty) {
                                                        ScaffoldMessenger.of(
                                                                context)
                                                            .showSnackBar(
                                                          const SnackBar(
                                                            content: Text(
                                                                "Please enter courier name"),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                        return;
                                                      }
                                                    }

                                                    read.markShipped(
                                                      context,
                                                      index: index,
                                                      courierName: order
                                                                  .selectedCourier ==
                                                              'Other'
                                                          ? order
                                                              .enteredCourierName
                                                          : null,
                                                      trackingId: trackingId,
                                                    );
                                                  }
                                                  ;
                                                },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                AppColors.primaryColor,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                          ),
                                          child: watch.orderUpdating
                                              ? const SizedBox(
                                                  width: 12,
                                                  height: 12,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : const Text(
                                                  'Save',
                                                  style: TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  // Courier selection dropdown
                                  Container(
                                    height: 35,
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    decoration: BoxDecoration(
                                      border:
                                          Border.all(color: AppColors.grey40),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: order.selectedCourier ??
                                            watch.couriers.first,
                                        hint: const Text(
                                          "Select Courier",
                                          style: TextStyle(fontSize: 11),
                                        ),
                                        isExpanded: true,
                                        style: const TextStyle(
                                            fontSize: 11, color: Colors.black),
                                        items: watch.couriers
                                            .map((String courier) {
                                          return DropdownMenuItem<String>(
                                            value: courier,
                                            child: Text(
                                              courier,
                                              style:
                                                  const TextStyle(fontSize: 11),
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (String? newValue) {
                                          if (newValue != null) {
                                            final read = ref.read(
                                                orderScrnViewMdlProvider
                                                    .notifier);
                                            read.updateCourierType(
                                                index, newValue);
                                          }
                                        },
                                      ),
                                    ),
                                  ),

                                  // Custom courier name field (only show when "Other" is selected)
                                  if ((order.selectedCourier ??
                                          watch.couriers.first) ==
                                      "Other") ...[
                                    const SizedBox(height: 8),
                                    SizedBox(
                                      height: 35,
                                      child: TextFormField(
                                        initialValue: order.enteredCourierName,
                                        onChanged: (value) {
                                          final read = ref.read(
                                              orderScrnViewMdlProvider
                                                  .notifier);
                                          read.updateCourierName(index, value);
                                        },
                                        decoration: InputDecoration(
                                          hintText: "Enter courier name",
                                          hintStyle:
                                              const TextStyle(fontSize: 11),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            borderSide: const BorderSide(
                                                color: AppColors.grey40),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            borderSide: const BorderSide(
                                                color: AppColors.primaryColor),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 8),
                                        ),
                                        style: const TextStyle(fontSize: 11),
                                        key: ValueKey('courier_name_$index'),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ), // bottom actions

                    if (status == "Shipped")
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 35,
                                      child: TextFormField(
                                        initialValue: order.enteredOtp,
                                        keyboardType: TextInputType.number,
                                        onChanged: (value) {
                                          final read = ref.read(
                                              orderScrnViewMdlProvider
                                                  .notifier);
                                          read.updateOtpValue(index, value);
                                        },
                                        decoration: InputDecoration(
                                          hintText: order.otp ?? "Enter OTP",
                                          hintStyle:
                                              const TextStyle(fontSize: 11),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            borderSide: const BorderSide(
                                                color: AppColors.grey40),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            borderSide: const BorderSide(
                                                color: AppColors.primaryColor),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 8),
                                        ),
                                        style: const TextStyle(fontSize: 11),
                                        key: ValueKey('otp$index'),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  // Save button
                                  Container(
                                    height: 35,
                                    child: ElevatedButton(
                                      onPressed: watch.orderUpdating
                                          ? null
                                          : () {
                                              final read = ref.read(
                                                  orderScrnViewMdlProvider
                                                      .notifier);
                                              read.updateOtpAndMarkOFD(context,
                                                  index: index);
                                            },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryColor,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                      ),
                                      child: watch.orderUpdating
                                          ? const SizedBox(
                                              width: 12,
                                              height: 12,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Text(
                                              'Save',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ), // bottom actions

                    Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BuildTextWidget(
                                  statusIndexLabel(status, order),
                                  fontSize: 10,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (status == 'Out for Delivery' ||
                            status == 'Delivery under confirmation')
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              height: 35,
                              child: ElevatedButton(
                                onPressed: () {
                                  final read = ref
                                      .read(orderScrnViewMdlProvider.notifier);
                                  read.markDelivered(context, index: index);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: watch.orderUpdating
                                    ? const SizedBox(
                                        width: 12,
                                        height: 12,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text(
                                        'Mark Delivered',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        if (status == 'Shipped' ||
                            status == 'Out for Delivery' ||
                            status == 'Delivered' ||
                            status == 'Incorrect Delivery Details')
                          Padding(
                            padding: const EdgeInsets.only(
                              right: 8,
                            ),
                            child: InkWell(
                              onTap: () async {
                                await Clipboard.setData(ClipboardData(
                                    text: order.trackingId.toString()));
                                var url =
                                    Uri.parse('https://www.bluedart.com/');
                                if (!await launchUrl(url,
                                    mode: LaunchMode.inAppWebView)) {
                                  throw 'link copied to clipboard';
                                }
                              },
                              child: const Card(
                                color: AppColors.primaryColor,
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    'Track',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (order.status == 'Timed Out')
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: InkWell(
                              onTap: () async {
                                final read =
                                    ref.read(orderScrnViewMdlProvider.notifier);
                                read.deleteOrder(context, index: index);
                              },
                              child: Card(
                                color: AppColors.red100,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 6,
                                  ),
                                  child: watch.orderUpdating
                                      ? const SizedBox(
                                          height: 5,
                                          width: 5,
                                          child: CircularProgressIndicator(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        )
                                      : const Text(
                                          'Cancel',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                          ),
                                        ),
                                ),
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String statusIndexLabel(String status, OrderModel order) {
    // Simple label logic adapted from reference: show id/tracking depending on status
    try {
      final s = status.toLowerCase();
      if (s == 'initiated' || s == 'timed out') {
        return 'Idzo Id: ${order.id}';
      } else if (s == 'ordered') {
        return 'Order Id: ${order.orderId}';
      } else if (s == 'shipped' ||
          s == 'out for delivery' ||
          s == 'delivered' ||
          s == 'payment released') {
        return 'Tracking Id: ${order.trackingId}';
      }
      // if (s.contains('initiated') || s.contains('timed out')) {
      //   return 'Idzo Id: ${order.id}';
      // }
      // if (s.contains('ordered')) {
      //   return 'Order Id: ${order.orderId}';
      // }
      // if (order.trackingId != null) {
      //   // return 'Tracking Id: ${order.trackingId}';
      // }
      return 'Order Id: ${order.orderId}';
      // return 'Idzo Id: ${order.id}';
    } catch (e) {
      return 'Idzo Id: ${order.id}';
    }
  }
}
