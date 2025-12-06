import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/bulk_move_to_archive_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_listing_res_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_scrn_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'order_scrn_view_mdl.g.dart';

@riverpod
class OrderScrnViewMdl extends _$OrderScrnViewMdl {
  @override
  OrderScrnMdl build() {
    return OrderScrnMdl(
      ordersList: [],
      orderUpdating: false,
      orderListingResponse: null,
      selectedSortOption: [
        "Latest",
        "Commission",
      ],
      sortOptions: [
        "Latest",
        "Oldest",
      ],
      sortActive: false,
      statuses: [
        'Timed Out',
        'Initiated',
        'Incorrect Order Id',
        'Ordered',
        'Incorrect Shipment',
        'Shipped',
        'Incorrect Delivery Details',
        'Out for Delivery',
        'Delivered',
        'Payment Released',
        "Scanned"
      ],
      couriers: [
        "Ekart",
        "Ecom Express",
        "Delhivery",
        "Amazon Shipping",
        "Blue Dart",
        "ShadowFax",
        "Other",
      ],
      currentPage: 1,
      perPage: 10,
      isLoadingMore: false,
      hasMoreData: true,
      currentSort: "Latest",
      sortDirection: "desc",
    );
  }

  void toggleSortActive(
    bool value, {
    bool iconTap = false,
  }) {
    state = state.copyWith(
      sortActive: iconTap ? !state.sortActive : value,
    );
  }

  void updateOtpValue(int index, String value) {
    // Update the OTP value for the specific order
    final updatedResponse = state.orderListingResponse;
    if (updatedResponse?.data?.data != null &&
        index < updatedResponse!.data!.data.length) {
      updatedResponse.data!.data[index].enteredOtp = value;
      state = state.copyWith(orderListingResponse: updatedResponse);
    }
  }

  void updateCourierType(int index, String value) {
    // Update the courier type for the specific order
    final updatedResponse = state.orderListingResponse;
    if (updatedResponse?.data?.data != null &&
        index < updatedResponse!.data!.data.length) {
      updatedResponse.data!.data[index].selectedCourier = value;
      state = state.copyWith(orderListingResponse: updatedResponse);
    }
  }

  void updateTrackingId(int index, String value) {
    // Update the tracking ID for the specific order
    final updatedResponse = state.orderListingResponse;
    if (updatedResponse?.data?.data != null &&
        index < updatedResponse!.data!.data.length) {
      updatedResponse.data!.data[index].enteredTrackingId = value;
      state = state.copyWith(orderListingResponse: updatedResponse);
    }
  }

  void updateCourierName(int index, String value) {
    // Update the custom courier name for the specific order
    final updatedResponse = state.orderListingResponse;
    if (updatedResponse?.data?.data != null &&
        index < updatedResponse!.data!.data.length) {
      updatedResponse.data!.data[index].enteredCourierName = value;
      state = state.copyWith(orderListingResponse: updatedResponse);
    }
  }

  void markShipped(
    BuildContext context, {
    int index = 0,
    required String trackingId,
    String? courierName,
  }) async {
    state = state.copyWith(orderUpdating: true);

    Map<String, dynamic> queryParameters = {
      "trackingId": trackingId,
      "courier": courierName ??
          (state.orderListingResponse!.data!.data[index].selectedCourier ??
              "Ekart"),
      "status": "Shipped"
    };

    // Add custom courier name if courier is "Other"
    final selectedCourier =
        state.orderListingResponse!.data!.data[index].selectedCourier;
    if (selectedCourier == "Other") {
      final courierName =
          state.orderListingResponse!.data!.data[index].enteredCourierName;
      if (courierName != null && courierName.isNotEmpty) {
        queryParameters["courierName"] = courierName;
      }
    }

    // Simulate API call
    final response = await ApiService.put(
      endpoint:
          'api/user/orders/${state.orderListingResponse!.data!.data[index].id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrders(context, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(orderUpdating: false);
  }

  void sort(String value) {
    log("working");
    String newSortDirection = "desc";

    // Toggle direction if same sort option is selected
    if (state.currentSort == value) {
      newSortDirection = state.sortDirection == "desc" ? "asc" : "desc";
    } else {
      // For "Latest" default to desc, for "Oldest" default to asc
      newSortDirection = value == "Oldest" ? "asc" : "desc";
    }

    state = state.copyWith(
      currentSort: value,
      sortDirection: newSortDirection,
    );

    // Update selected sort option list for UI
    List<String> sortList = [value];
    state = state.copyWith(
      selectedSortOption: sortList,
    );

    // Fetch orders with new sort - need to provide context
    // This will be called from UI where context is available
  }

  void scrollListener(ScrollController _scrollController) {
    // Track the previous scroll position to determine scroll direction
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // Load more data when the user scrolls to the bottom
      // ref.read(orderScrnViewM
      // dlProvider.notifier).fetchOrders(context);
    }
    double _previousScrollPosition = 0.0;

    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      // Load more data when the user scrolls to the bottom
      // ref.read(orderScrnViewMdlProvider.notifier).fetchOrders(context);
    }

    // Detect scroll direction
    if (_scrollController.position.pixels > _previousScrollPosition) {
      // Scrolling down
      toggleSortActive(false);

      // Perform your function for scrolling down
    } else if (_scrollController.position.pixels < _previousScrollPosition) {
      // Scrolling up
      toggleSortActive(false);
      // Perform your function for scrolling up
    }

    // Update the previous scroll position
    _previousScrollPosition = _scrollController.position.pixels;
  }

  fetchOrders(
    BuildContext context, {
    bool isRefresh = false,
    bool loadMore = false,
    bool refresh = false,
    String searchValue = "",
  }) async {
    // Handle refresh parameter
    if (refresh || isRefresh) {
      state = state.copyWith(
        orderListingResponse: null,
        ordersList: [],
        currentPage: 1,
        hasMoreData: true,
      );
    }

    if (loadMore && !state.hasMoreData) return;

    if (loadMore) {
      state = state.copyWith(isLoadingMore: true);
    }

    final page = loadMore ? state.currentPage + 1 : state.currentPage;

    try {
      // Prepare query parameters
      Map<String, String> queryParameters = {
        'page': page.toString(),
        'per_page': state.perPage.toString(),
        'search': searchValue,
      };

      // Add sort parameters only if not using default (ascending order)
      if (state.sortDirection != "asc") {
        queryParameters['sort_by'] = 'createdTime';
        queryParameters['sort_direction'] = state.sortDirection;
      } else {
        queryParameters['sort_by'] = 'createdTime';
        queryParameters['sort_direction'] = state.sortDirection;
      }

      final watch = ref.watch(userViewMdlProvider);
      final newData = await ApiService.get(
        endpoint: 'api/user/my-orders',
        queryParameters: queryParameters,
        headers: {
          'Authorization': 'Bearer ${watch.token}',
        },
        fromJson: OrderListingResMdl.fromJson,
      );

      // Handle successful response with null safety
      if (newData.isSuccessful == true && newData.data != null) {
        if (loadMore &&
            state.orderListingResponse?.data != null &&
            newData.data != null) {
          // Append new data to existing data
          final existingData = state.orderListingResponse!.data!;
          final newOrdersData = newData.data!.data;

          final combinedData = OrderListingResMdl(
            success: newData.data!.success,
            message: newData.data!.message,
            data: [...existingData.data, ...newOrdersData],
            pagination: newData.data!.pagination,
          );

          // Create a new NetworkResponse with combined data
          final combinedResponse = NetworkResponse.success(
            combinedData,
            message: newData.message,
            statusCode: newData.statusCode,
            rawResponse: newData.rawResponse,
            metadata: newData.metadata,
          );

          state = state.copyWith(
            orderListingResponse: combinedResponse,
            currentPage: page,
            isLoadingMore: false,
            hasMoreData: newData.data!.pagination.currentPage <
                newData.data!.pagination.lastPage,
          );
        } else {
          // Fresh data or first load
          state = state.copyWith(
            orderListingResponse: newData,
            currentPage: page,
            isLoadingMore: false,
            hasMoreData: newData.data?.pagination.currentPage != null
                ? newData.data!.pagination.currentPage <
                    newData.data!.pagination.lastPage
                : false,
          );
        }
      } else {
        // Handle API errors or unsuccessful responses
        if (loadMore) {
          state = state.copyWith(isLoadingMore: false);
        }
      }
    } catch (e) {
      log('Error fetching orders: $e');
      if (loadMore) {
        state = state.copyWith(isLoadingMore: false);
      }
      // You might want to show an error message to the user here
    }
  }

  bool isFirst4alpha(String val) {
    var first4 = val.substring(0, 4);
    return (RegExp(r'^[A-Z]+$').hasMatch(first4));
  }

  bool isLast10num(String val) {
    var last10 = val.substring(val.length - 10);
    return (RegExp(r'^[0-9]+$').hasMatch(last10));
  }

  bool isTrackingIdValid(String dropdownValue, String? value) {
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

  String capitalize(String value) {
    return "${value[0].toUpperCase()}${value.substring(1).toLowerCase()}";
  }

  bool isNumeric(String val) {
    return double.tryParse(val) != null;
  }

  void markDelivered(
    BuildContext context, {
    required int index,
  }) async {
    state = state.copyWith(orderUpdating: true);
    Map<String, dynamic> queryParameters = {
      "status": "Delivery under confirmation",
      // "deliveredTime": DateTime.now().toIso8601String()
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint:
          'api/user/orders/${state.orderListingResponse?.data?.data[index].id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrders(context, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(orderUpdating: false);
  }

  void updateOtpAndMarkOFD(BuildContext context, {required int index}) async {
    final order = state.orderListingResponse?.data?.data[index];
    if (order == null) return;

    final enteredOtp = order.enteredOtp;
    if (enteredOtp == null || enteredOtp.length < 4 || !isNumeric(enteredOtp)) {
      snackbar(
        context,
        "Please enter a valid OTP.",
        snackType: SnackbarType.error,
      );
      return;
    }
    state = state.copyWith(orderUpdating: true);
    Map<String, dynamic> queryParameters = {
      "status": "Out for Delivery",
      "OTP": state.orderListingResponse?.data?.data[index].enteredOtp
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint:
          'api/user/orders/${state.orderListingResponse?.data?.data[index].id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrders(context, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(orderUpdating: false);

    // Proceed to mark as Out for Delivery
  }

  void bulkMoveToArchive(BuildContext context,
      {required Function onSuccess}) async {
    state = state.copyWith(bulkMoveToArchiveLoading: true);

    final response = await ApiService.post(
      successStatus: 200,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      endpoint: "/api/user/orders/bulk-move-to-archive",
      fromJson: BulkMoveToArchiveResMdl.fromJson,
    );
    state = state.copyWith(
        bulkMoveToArchiveLoading: false, bulkMoveToArchiveResponse: response);
    if (response.isSuccessful) {
      onSuccess();
      fetchOrders(context, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(orderUpdating: false);
  }

  //initiated
  void deleteOrder(BuildContext context, {required int index}) async {
    state = state.copyWith(orderUpdating: true);
    final result = await ApiService.delete(
      endpoint:
          "api/user/orders/${state.orderListingResponse?.data?.data[index].id}",
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
    );
    state = state.copyWith(orderUpdating: false);
    if (result.isSuccessful) {
      fetchOrders(context, refresh: true);
    } else {
      snackbar(context, result.message);
    }
  }
}
