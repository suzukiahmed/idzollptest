import 'dart:io';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/orders/model/order_res_mdl.dart';

part 'order_details_scrn_mdl.freezed.dart';

@freezed
abstract class OrderDetailsScrnMdl with _$OrderDetailsScrnMdl {
  factory OrderDetailsScrnMdl({
    required bool orderUpdating,
    required NetworkResponse<OrderResMdl>? orderDetailsRes,
    required List<String> statuses,
    required List<String> couriers,
    required String? dealLink,
    required File? invoicePdfFile,
    required File? warrantyPdfFile,
    required bool expandedStatusBar,
    bool? productNameVerified,
    bool? orderIdVerified,
    bool? gstVerifed,
    @Default(false) bool invoiceUploading,
    @Default(false) bool addressUpdating,
    required String? imei,
    required bool imeiActive,
    required bool imeiSaving,
    @Default('Ekart') String selectedCourier,
    @Default(false) bool confirmOrderLoading,
    @Default(false) bool otpUpdating,
    @Default(false) bool orderDeleting,
    @Default(false) bool deliveryBoyDetailsUpdating,
    @Default(false) bool trackingIdDialogueUpdating,
  }) = _OrderDetailsScrnMdl;
}
