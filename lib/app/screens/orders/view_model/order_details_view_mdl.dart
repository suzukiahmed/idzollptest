import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/notification/notification_helper.dart';

import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_details_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/orders/model/order_res_mdl.dart';
import 'package:idzo_lite/app/core/utils/helpers/log_helper.dart';

import 'package:idzo_lite/app/screens/orders/view/order_congrats_scrn.dart';
import 'package:idzo_lite/app/screens/orders/view/payment_confirmed_screen.dart';
import 'package:idzo_lite/app/screens/orders/view_model/order_scrn_view_mdl.dart';
import 'package:intl/intl.dart';

import 'package:path/path.dart' as path;
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'order_details_view_mdl.g.dart';

@riverpod
class OrderDetailsViewMdl extends _$OrderDetailsViewMdl {
  @override
  OrderDetailsScrnMdl build() {
    return OrderDetailsScrnMdl(
        orderUpdating: false,
        imeiActive: false,
        imeiSaving: false,
        orderDetailsRes: null,
        expandedStatusBar: false,
        dealLink: null,
        invoicePdfFile: null,
        warrantyPdfFile: null,
        imei: null,
        orderIdVerified: null,
        statuses: [
          'Timed Out', // 0
          'Initiated', // 1
          'Incorrect Order Id', // 2
          'Ordered', // 3
          'Incorrect Shipment', // 4
          'Shipped', // 5
          'Incorrect Delivery Details', // 6
          'Out for Delivery', // 7
          'Delivered', // 8
          'Payment Released', // 9
          "Scanned", // 10
        ],
        selectedCourier: "Ekart",
        couriers: [
          "Ekart",
          "Ecom Express",
          "Delhivery",
          "Amazon Shipping",
          "Blue Dart",
          "Other",
          "ShadowFax"
        ]);
  }

  bool _isValidatingImei = false;
  Timer? _debounceTimer;

  bool isFirst4alpha(String val) {
    var first4 = val.length > 4 ? val.substring(0, 4) : val;
    return (RegExp(r'^[A-Z]+$').hasMatch(first4));
  }

  bool isLast10num(String val) {
    var last10 = val.length > 10 ? val.substring(val.length - 10) : val;
    return (RegExp(r'^[0-9]+$').hasMatch(last10));
  }

  bool isNumberic(String val) {
    return (RegExp(r'^[0-9]+$').hasMatch(val));
  }

  //order tracking function

  void timeOutOrder(BuildContext context) {
    Map<String, dynamic> queryParameters = {
      "status": "Timed Out",
      // "deliveredTime": DateTime.now().toIso8601String()
    };

    // Simulate API call
    ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    ).then((response) {
      if (response.isSuccessful) {
        // state = state.copyWith();
        snackbar(context, response.data!['message']);
        fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
      } else {
        snackbar(context, response.message);
      }
    });
  }

  void trackOrderFunction(
      {required String courier, required String trackingId}) async {
    print("Tracking order with courier: $courier and trackingId: $trackingId");
    if (courier == "Ekart") {
      var url = Uri.parse(
          "https://www.ekartlogistics.com/shipmenttrack/$trackingId/");
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        await Clipboard.setData(ClipboardData(text: url.toString()));
        throw 'Could not redirect to the page';
      }
    } else if (courier == "Ecom Express") {
      var url =
          Uri.parse("https://ecomexpress.in/tracking/?awb_field=$trackingId");
      if (!await launchUrl(url)) {
        await Clipboard.setData(ClipboardData(text: url.toString()));
        throw 'Could not redirect to the page';
      }
    } else if (courier == "Delhivery") {
      var url =
          Uri.parse("https://www.delhivery.com/track/package/$trackingId");
      await Clipboard.setData(ClipboardData(text: url.toString()));
      if (!await launchUrl(url)) {
        await Clipboard.setData(ClipboardData(text: url.toString()));
        throw 'Could not redirect to the page';
      }
    } else if (courier == "Blue Dart") {
      var url = Uri.parse("https://www.bluedart.com/");
      await Clipboard.setData(ClipboardData(text: url.toString()));

      if (!await launchUrl(url)) {
        await Clipboard.setData(ClipboardData(text: url.toString()));
        throw 'Could not redirect to the page';
      }
    }
  }

  void setExpandedStatusBar() {
    state = state.copyWith(
      expandedStatusBar: !state.expandedStatusBar,
    );
  }

  Future<void> pickInvoice(BuildContext context) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'png', 'jpg', 'jpeg'],
      );

      if (result != null) {
        state = state.copyWith(
          invoicePdfFile: File(result.files.single.path!),
        );

        final fileName = path.basename(state.invoicePdfFile!.path);

        // Update the UI with the file name

        state = state.copyWith(invoicePdfFile: state.invoicePdfFile);

        // Cancel any existing timer and create a new one to debounce validation calls
        _debounceTimer?.cancel();
        _debounceTimer = Timer(Duration(milliseconds: 500), () {
          validateImei(context);
        });

        snackbar(context, "Invoice PDF selected: $fileName");
      } else {
        state =
            state.copyWith(invoicePdfFile: File(result!.files.single.path!));
        // state = state.copyWith(invoicePdfFile: null);
        // state.invoicePdfBytes = null; // Clear bytes for mobile
        // state.invoicePdfName = fileName;
      }
    } catch (e) {
      snackbar(context, "Failed to select invoice PDF");
    }
  }

  saveInvoiceToServer(
    BuildContext context,
  ) async {
    state = state.copyWith(
      invoiceUploading: true,
    );
    Map<String, dynamic> values = {
      "idzo_id": state.orderDetailsRes!.data!.id.toString(),
      "order_verified": state.orderIdVerified == true ? 1 : 0,
      "gst_invoice_verified": state.gstVerifed == true ? 1 : 0
    };
    if (state.orderDetailsRes!.data!.imei != null ||
        state.imei != "Not found") {
      values["imei"] = state.imei;
    }

    await ApiService.uploadFile(
      endpoint: 'api/invoices/upload',
      fromJson: (json) => json,
      fieldName: 'invoice',
      fieldName2: state.warrantyPdfFile != null ? 'warranty' : null,
      file2: state.warrantyPdfFile,
      file: state.invoicePdfFile,
      extraData: values,
    ).then(
      (value) {
        state = state.copyWith(
          invoiceUploading: false,
        );
        if (value.isSuccessful) {
          state = state.copyWith(
              invoicePdfFile: null,
              orderIdVerified: null,
              imei: null,
              gstVerifed: null,
              warrantyPdfFile: null);
          snackbar(context, "Documents uploaded successfully",
              snackType: SnackbarType.success);
          fetchOrderDetails(
            state.orderDetailsRes!.data!.id,
            isRefresh: true,
          );
        } else {
          snackbar(context, "Failed to upload Documents: ${value.message}",
              snackType: SnackbarType.error);
        }
      },
    );
  }

  Future<void> uploadWarranty(BuildContext context) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        state = state.copyWith(
          warrantyPdfFile: File(result.files.single.path!),
        );

        // final fileName = path.basename(state.warrantyPdfFile!.path);

        // snackbar(context, "Warranty PDF selected: $fileName");
      }
    } catch (e) {
      snackbar(context, "Failed to select warranty PDF");
    }
  }

  Future<String> _getPDFtext(String path) async {
    String text = "";
    try {
      // Add timeout and proper error handling to prevent reply already submitted error
      text = await ReadPdfText.getPDFtext(path).timeout(
        Duration(seconds: 15),
        onTimeout: () {
          print('PDF reading timed out');
          return "";
        },
      );
    } on PlatformException catch (e) {
      print('Failed to get PDF text: $e');
    } on TimeoutException catch (e) {
      print('PDF reading timed out: $e');
    } catch (e) {
      print('Unexpected error reading PDF: $e');
    }
    return text;
  }

  Future<void> validateImei(
    BuildContext context,
  ) async {
    // Prevent multiple simultaneous calls
    if (_isValidatingImei) {
      print('IMEI validation already in progress, skipping...');
      return;
    }

    if (state.invoicePdfFile == null) {
      snackbar(
        context,
        "Please select an invoice PDF to upload",
        snackType: SnackbarType.error,
      );
      return;
    }

    _isValidatingImei = true;

    try {
      String pdfText = "";
      // if (kIsWeb) {
      //   // On web, PDF text extraction might not work with File.fromRawPath
      //   // customSnackbar(context, "PDF validation skipped on web platform",
      //   // snackType: SnackbarType.info);
      //   state.orderIdVerified = null;
      //   state.productNameVerified = null;
      //   state.gstVerifed = null;
      //   state.imei = null;
      //   s.setState();
      //   return;
      // } else {
      pdfText = await _getPDFtext(
        state.invoicePdfFile!.path,
      );
      // }

      //check starting of product name contains in pdf if service is flipkart
      if (state.orderDetailsRes!.data!.service.toString().toLowerCase() ==
              "flipkart" ||
          state.orderDetailsRes!.data!.service.toString().toLowerCase() ==
              "shopsy") {
        if (pdfText.toLowerCase().contains(state.orderDetailsRes!.data!.name
            .toString()
            .toLowerCase()
            .split(' ')[0])) {
          state = state.copyWith(productNameVerified: true);
        } else {
          state = state.copyWith(productNameVerified: false);
        }
      }

      //check if the pdf text contains the order id if yes then set orderIdVerified to true
      if (pdfText.toLowerCase().contains(
          state.orderDetailsRes!.data!.orderId.toString().toLowerCase())) {
        state = state.copyWith(orderIdVerified: true);
      } else {
        state = state.copyWith(orderIdVerified: false);
      }

      if (state.orderDetailsRes!.data!.gstName.toString() != ',') {
        if (pdfText.toLowerCase().contains(state.orderDetailsRes!.data!.gstName
            .toString()
            .toLowerCase()
            .split(',')[0])) {
          state = state.copyWith(gstVerifed: true);
        } else {
          state = state.copyWith(gstVerifed: false);
        }
      } else {}
      //check if the pdf text contains the imei if yes then set orderIdVerified to true
      if (state.orderDetailsRes!.data!.service.toString().toLowerCase() !=
          "amazon") {
        if (extractImei(pdfText) != null) {
          state = state.copyWith(imei: extractImei(pdfText));
        } else {
          state = state.copyWith(imei: "Not found");
        }
      }

      if (pdfText.isEmpty) {
        state = state.copyWith(orderIdVerified: false);
        return;
      }

      // if (s.fetch!.result['service'] == "amazon") {
      //   if (state.warrantyPdfFile == null) {
      //     customSnackbar(context, "Please select a warranty PDF to upload",
      //         snackType: SnackbarType.error);
      //     return;
      //   }
    } catch (e) {
      snackbar(context, "Error processing PDF: $e");
      state = state.copyWith(orderIdVerified: false);
    } finally {
      _isValidatingImei = false;
    }
  }

  String? extractImei(String pdfText) {
    // Clean the PDF text by removing special characters if needed
    String cleanPdfText = pdfText
        .replaceAll(RegExp(r'[^\w\s\:\[\]]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ');
    debugLog("Cleaned PDF Text for IMEI extraction: $cleanPdfText");

    // Try different IMEI patterns

    // Standard format: "IMEI: 123456789012345"
    RegExp imeiRegex = RegExp(r'IMEI:\s*(\d{15})');
    Match? match = imeiRegex.firstMatch(cleanPdfText);

    // If standard format not found, try Flipkart format: "[IMEI/Serial No: 123456789012345 ]"
    if (match == null) {
      imeiRegex = RegExp(r'IMEI/Serial No:\s*(\d{15})');
      match = imeiRegex.firstMatch(cleanPdfText);
    }

    // Try another common format: "IMEI Number: 123456789012345"
    if (match == null) {
      imeiRegex = RegExp(r'IMEI Number:\s*(\d{15})');
      match = imeiRegex.firstMatch(cleanPdfText);
    }

    // Try general pattern - just find any 15-digit number that might be an IMEI
    if (match == null) {
      imeiRegex = RegExp(r'(?<!\d)(\d{15})(?!\d)');
      final matches = imeiRegex.allMatches(cleanPdfText);
      if (matches.isNotEmpty) {
        match = matches.first;
      }
    }

    if (match != null && match.groupCount > 0) {
      String imei = match.group(1)!;
      debugLog("Found IMEI: $imei");
      return imei;
    }

    debugLog("No valid IMEI found in the PDF");
    return null;
  }

  void selectCourier(String courier) {
    state = state.copyWith(selectedCourier: courier);
  }

  fetchOrderDetails(
    String orderId, {
    bool isRefresh = false,
  }) async {
    if (isRefresh) {
      state = state.copyWith(
          orderDetailsRes: null,
          otpUpdating: false,
          confirmOrderLoading: false,
          orderUpdating: false,
          deliveryBoyDetailsUpdating: false);
    }
    state = state.copyWith(
      orderDetailsRes: await ApiService.get(
        endpoint: 'api/user/my-orders',
        headers: {
          'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
        },
        queryParameters: {
          'id': orderId,
        },
        fromJson: OrderResMdl.fromJson,
      ),
    );
    if (state.orderDetailsRes?.isSuccessful == true) {
      state = state.copyWith(
        orderIdVerified: state.orderDetailsRes!.data!.invoiceUploaded == true
            ? state.orderDetailsRes!.data!.orderVerified
            : null,
        imei: state.orderDetailsRes!.data!.imei,
        imeiActive: state.orderDetailsRes!.data!.imei == null,
        selectedCourier: state.orderDetailsRes!.data!.courier ??
            (state.orderDetailsRes!.data!.service.toString().toLowerCase() ==
                    'amazon'
                ? "Amazon Shipping"
                : "Ekart"),
      );
    }

    // if (orderData.) {
    //   state = state.copyWith(
    //     orderDetailsRes: orderData,
    //   );
    // } else {
    //   // Handle error
    // }
  }

  void saveImeiToServer(
    BuildContext context,
  ) async {
    state = state.copyWith(imeiSaving: true);
    Map<String, dynamic> queryParameters = {
      "imei": state.imei,
    };
    await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    ).then((response) {
      state = state.copyWith(imeiSaving: false);
      if (response.isSuccessful) {
        snackbar(context, response.data!['message']);
        fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
      } else {
        snackbar(context, response.message);
      }
    });
  }

  void imeiActivationToggle() {
    state = state.copyWith(imeiActive: !state.imeiActive);
  }

  void updateImeiNumber(String imei) {
    state = state.copyWith(imei: imei);
  }

  void markDelivered(BuildContext context) async {
    state = state.copyWith(confirmOrderLoading: true);
    Map<String, dynamic> queryParameters = {
      "status": "Delivery under confirmation",
      "deliveredTime": fetchCurrentTimestamp(),
      // "deliveredTime": DateTime.now().toIso8601String()
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(confirmOrderLoading: false);
  }

//initiated
  void deleteOrder(
    BuildContext context,
    String idzoId,
  ) async {
    state = state.copyWith(orderDeleting: true);
    final result = await ApiService.delete(
      endpoint: "api/user/orders/$idzoId",
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
    );
    state = state.copyWith(orderDeleting: false);

    if (result.isSuccessful) {
      final read = ref.read(orderScrnViewMdlProvider.notifier);
      read.fetchOrders(context, refresh: true);
      snackbar(context, "Order deleted successfully");
      Navigator.of(context).pop();
    } else {
      snackbar(context, result.message);
    }
  }

  void confirmOrder(BuildContext context,
      {required String orderId,
      required String name,
      required String number,
      bool fromWebViewScreen = false}) async {
    if (state.orderDetailsRes?.data?.status == "Initiated" ||
        state.orderDetailsRes?.data?.status == "pending") {
      state = state.copyWith(confirmOrderLoading: true);
      Map<String, dynamic> queryParameters = {
        "orderId": orderId,
        "status": "Ordered",
        "addressName": name,
        "addressPhone": number,
        "delBToPhone": number,
      };
      if (name.isNotEmpty) {
        queryParameters["addressName"] = name;
      }
      if (number.isNotEmpty) {
        queryParameters["delBToPhone"] = number;
      }

      // Simulate API call
      final response = await ApiService.put(
        endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
        headers: {
          'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
        },
        queryParameters: queryParameters,
        fromJson: (json) => json,
      );
      if (response.isSuccessful) {
        // state = state.copyWith();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => OrderCongratsScrn(
              orderId: orderId,
              idzoId: state.orderDetailsRes!.data!.id.toString(),
              fromWebViewScreen: fromWebViewScreen,
            ),
          ),
        ).then((value) {
          fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
        });
      } else {
        snackbar(context, response.message);
      }
      state = state.copyWith(confirmOrderLoading: false);
    }
  }

  void updateOrderId(BuildContext context, {required String orderId}) async {
    state = state.copyWith(confirmOrderLoading: true);
    Map<String, dynamic> queryParameters = {
      "orderId": orderId,
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(confirmOrderLoading: false);
  }

  void markShipped(
    BuildContext context, {
    required String trackingId,
    String? courierName,
  }) async {
    state = state.copyWith(confirmOrderLoading: true);

    Map<String, dynamic> queryParameters = {
      "trackingId": trackingId,
      "courier": courierName ?? state.selectedCourier,
      "status": "Shipped",
      "shippedTime": fetchCurrentTimestamp(),
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(confirmOrderLoading: false);
  }

  void markOutForDelivery(BuildContext context) async {
    state = state.copyWith(confirmOrderLoading: true);
    Map<String, dynamic> queryParameters = {"status": "Out for Delivery"};

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(confirmOrderLoading: false);
  }

  void updateDeliveryOtp(
    BuildContext context, {
    required String otp,
  }) async {
    state = state.copyWith(otpUpdating: true);
    Map<String, dynamic> queryParameters = {
      "OTP": otp,
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(otpUpdating: false);
  }

  updateDeliveryBoyDetails(
    BuildContext context, {
    required String deliveryBoyDetails,
    required String deliveryBoyPhoneNumber,
    required String pinCode,
  }) async {
    state = state.copyWith(deliveryBoyDetailsUpdating: true);
    Map<String, dynamic> queryParameters = {
      "delBPhone": deliveryBoyDetails,
      "elBToPhone": deliveryBoyPhoneNumber,
      "delBOTP": pinCode,
      'status': 'Out for Delivery',
      "outForDeliveryTime": fetchCurrentTimestamp(),
    };

    // Simulate API call
    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );
    if (response.isSuccessful) {
      // state = state.copyWith();
      snackbar(context, response.data!['message']);
      fetchOrderDetails(state.orderDetailsRes!.data!.id, isRefresh: true);
    } else {
      snackbar(context, response.message);
    }
    state = state.copyWith(deliveryBoyDetailsUpdating: false);
  }

  void confirmPaymentRelease(
    BuildContext context,
  ) async {
    state = state.copyWith(confirmOrderLoading: true);

    var response = await ApiService.post(
      successStatus: 200,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      endpoint:
          "/api/user/orders/${state.orderDetailsRes?.data?.id}/move-to-archive",
      fromJson: (value) => json,
    );
    state = state.copyWith(confirmOrderLoading: false);
    if (response.isSuccessful) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => PaymentConfirmedScreen(
                earnedAmount: state.orderDetailsRes!.data!.commission,
              )));
    } else {
      snackbar(context, response.message);
    }
    // Navigator.of(context).push(MaterialPageRoute(
    //     builder: (context) => PaymentConfirmedScreen(
    //           earnedAmount: earnedAmount,
    //         )));
  }

  String fetchCurrentTimestamp() {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    // 2025-01-15 10:30:00
  }

  String formatDateTime(String dateTimeStr) {
    try {
      // Handle timestamps with 'Z' (UTC) or timezone offsets
      DateTime dateTime = DateTime.parse(dateTimeStr).toLocal();
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    } catch (e) {
      return dateTimeStr; // Return original string if parsing fails
    }
  }

  void updateExpectedDeliveryDate(BuildContext context,
      {required DateTime expectedDeliveryTime, required String idzoId}) async {
    state = state.copyWith(confirmOrderLoading: true);

    final response = await ApiService.put(
      endpoint: 'api/user/orders/$idzoId',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: {
        "Expected_Delivery_Date":
            formatDateTime(expectedDeliveryTime.toString()),
      },
      fromJson: (json) => json,
    );

    state = state.copyWith(confirmOrderLoading: false);

    if (response.isSuccessful) {
      DateTime updateTrackingIdDate =
          expectedDeliveryTime.subtract(Duration(days: 1));
      await NotificationHelper.scheduleNotification(
          title: "Update Tracking ID",
          description:
              "Please update your tracking id for your order ${state.orderDetailsRes?.data?.id}.",
          scheduledTime: DateTime(
            updateTrackingIdDate.year,
            updateTrackingIdDate.month,
            updateTrackingIdDate.day,
            9, // 9 AM
            0, // 0 minutes
          ));

      await NotificationHelper.scheduleNotification(
        title: "Update OTP",
        description:
            "Your order might be OUT FOR DELIVERY! Update OTP Now ${state.orderDetailsRes?.data?.id}.",
        scheduledTime: DateTime(
          expectedDeliveryTime.year,
          expectedDeliveryTime.month,
          expectedDeliveryTime.day,
          9, // 9 AM
          0, // 0 minutes
        ),
      );

      snackbar(
        context,
        response.data?['message'] ??
            "Expected delivery date updated successfully",
        snackType: SnackbarType.success,
      );
      // Refresh the order details to show updated data
      fetchOrderDetails(
        idzoId,
        isRefresh: true,
      );
    } else {
      snackbar(
        context,
        response.message.isNotEmpty
            ? response.message
            : "Failed to update expected delivery date",
        snackType: SnackbarType.error,
      );
    }
  }

  void updateAddress(BuildContext context,
      {required String addressName, required String phone}) async {
    state = state.copyWith(addressUpdating: true);

    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: {
        "addressName": addressName,
        "addressPhone": phone,
      },
      fromJson: (json) => json,
    );

    state = state.copyWith(addressUpdating: false);
    if (response.isSuccessful) {
      Navigator.pop(context);
      snackbar(
        context,
        response.data!['message'],
      );
      fetchOrderDetails(
        state.orderDetailsRes!.data!.id,
        isRefresh: true,
      );
    } else {
      snackbar(context, response.message);
    }
  }

  void updateTrackingDetails(
    BuildContext context, {
    required String trackingId,
    required String courier,
    String? courierName,
  }) async {
    state = state.copyWith(trackingIdDialogueUpdating: true);

    Map<String, dynamic> queryParameters = {
      "trackingId": trackingId,
      "courier": courier,
    };

    // Add courier name if provided (for "Other" courier)
    if (courierName != null && courierName.isNotEmpty) {
      queryParameters["courierName"] = courierName;
    }

    final response = await ApiService.put(
      endpoint: 'api/user/orders/${state.orderDetailsRes?.data?.id}',
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      queryParameters: queryParameters,
      fromJson: (json) => json,
    );

    state = state.copyWith(trackingIdDialogueUpdating: false);

    if (response.isSuccessful) {
      Navigator.pop(context);
      snackbar(
        context,
        response.data!['message'] ?? 'Tracking details updated successfully',
        snackType: SnackbarType.success,
      );
      fetchOrderDetails(
        state.orderDetailsRes!.data!.id,
        isRefresh: true,
      );
    } else {
      snackbar(
        context,
        response.message.isNotEmpty
            ? response.message
            : 'Failed to update tracking details',
        snackType: SnackbarType.error,
      );
    }
  }
}
