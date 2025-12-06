import 'dart:developer';

class DealAcceptResMdl {
  final bool? success;
  final String? message;
  final DealAcceptData? data;

  DealAcceptResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory DealAcceptResMdl.fromJson(Map<String, dynamic> json) {
    return DealAcceptResMdl(
      success: json['success'] as bool?,
      message: json['message'] as String?,
      data: json['data'] != null
          ? DealAcceptData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': data?.toJson(),
    };
  }
}

class DealAcceptData {
  final OrderModel order;
  final DealModel? deal;
  final TdsInfo? tdsInfo;

  DealAcceptData({
    required this.order,
    this.deal,
    this.tdsInfo,
  });

  factory DealAcceptData.fromJson(Map<String, dynamic> json) {
    print('DealAcceptData.fromJson: ${json}');
    return DealAcceptData(
      order: OrderModel.fromJson(json['data']['order'] as Map<String, dynamic>),
      deal: json['data']['deal'] != null
          ? DealModel.fromJson(json['data']['deal'] as Map<String, dynamic>)
          : null,
      tdsInfo: json['data']['tds_info'] != null
          ? TdsInfo.fromJson(json['data']['tds_info'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'order': order?.toJson(),
      'deal': deal?.toJson(),
      'tds_info': tdsInfo?.toJson(),
    };
  }
}

class OrderModel {
  final String id;
  final String? orderId;
  final String? dealId;
  final String? status;
  final String? buyerName;
  final String? name;
  final String? service;
  final String? type;
  final String? card;
  final int? actualPrice;
  final int? orderPrice;
  final int? commission;
  final String? cashback;
  final int? sellingPrice;
  final String? color;
  final String? userRemarks;
  final int? userId;
  final int? buyerUserId;
  final String? otp;
  final String? soldPrice;
  final int? toReceive;
  final String? addressLandmark;
  final int? scannedBy;
  final String? adminRemarks;
  final bool? orderVerified;
  final bool? invoiceUploaded;
  final bool? gstInvoiceVerified;
  final bool? messageSent;
  final String? gst;
  final String? userName;
  final String? extraInstructions;
  final String? links;
  final String? addressName;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressPhone;
  final String? pincode;
  final String? buyer;
  final String? timeStamp;
  final String? createdTime;

  OrderModel({
    required this.id,
    this.orderId,
    this.dealId,
    this.status,
    this.buyerName,
    this.name,
    this.service,
    this.type,
    this.card,
    this.actualPrice,
    this.orderPrice,
    this.commission,
    this.cashback,
    this.sellingPrice,
    this.color,
    this.userRemarks,
    this.userId,
    this.buyerUserId,
    this.otp,
    this.soldPrice,
    this.toReceive,
    this.addressLandmark,
    this.scannedBy,
    this.adminRemarks,
    this.orderVerified,
    this.invoiceUploaded,
    this.gstInvoiceVerified,
    this.messageSent,
    this.gst,
    this.userName,
    this.extraInstructions,
    this.links,
    this.addressName,
    this.addressLine1,
    this.addressLine2,
    this.addressPhone,
    this.pincode,
    this.buyer,
    this.timeStamp,
    this.createdTime,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String?,
      dealId: json['dealId'] as String?,
      status: json['status'] as String?,
      buyerName: json['buyerName'] as String?,
      name: json['name'] as String?,
      service: json['service'] as String?,
      type: json['type'] as String?,
      card: json['card'] as String?,
      actualPrice: json['actualPrice'] as int?,
      orderPrice: json['orderPrice'] as int?,
      commission: json['commission'] as int?,
      cashback: json['cashback'] as String?,
      sellingPrice: json['sellingPrice'] as int?,
      color: json['color'] as String?,
      userRemarks: json['user_remarks'] as String?,
      userId: json['userId'] as int?,
      buyerUserId: json['buyer_userId'] as int?,
      otp: json['OTP'] as String?,
      soldPrice: json['soldPrice'] as String?,
      toReceive: json['toReceive'] as int?,
      addressLandmark: json['addressLandmark'] as String?,
      scannedBy: json['scannedBy'] as int?,
      adminRemarks: json['admin_remarks'] as String?,
      orderVerified: json['order_verified'] as bool?,
      invoiceUploaded: json['invoice_uploaded'] as bool?,
      gstInvoiceVerified: json['gst_invoice_verified'] as bool?,
      messageSent: json['messagesent'] as bool?,
      gst: json['gst'] as String?,
      userName: json['userName'] as String?,
      extraInstructions: json['extraInstructions'] as String?,
      links: json['links'] as String?,
      addressName: json['addressName'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      addressPhone: json['addressPhone'] as String?,
      pincode: json['pincode']?.toString(),
      buyer: json['buyer'] as String?,
      timeStamp: json['timeStamp'] as String?,
      createdTime: json['createdTime'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'dealId': dealId,
      'status': status,
      'buyerName': buyerName,
      'name': name,
      'service': service,
      'type': type,
      'card': card,
      'actualPrice': actualPrice,
      'orderPrice': orderPrice,
      'commission': commission,
      'cashback': cashback,
      'sellingPrice': sellingPrice,
      'color': color,
      'user_remarks': userRemarks,
      'userId': userId,
      'buyer_userId': buyerUserId,
      'OTP': otp,
      'soldPrice': soldPrice,
      'toReceive': toReceive,
      'addressLandmark': addressLandmark,
      'scannedBy': scannedBy,
      'admin_remarks': adminRemarks,
      'order_verified': orderVerified,
      'invoice_uploaded': invoiceUploaded,
      'gst_invoice_verified': gstInvoiceVerified,
      'messagesent': messageSent,
      'gst': gst,
      'userName': userName,
      'extraInstructions': extraInstructions,
      'links': links,
      'addressName': addressName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'addressPhone': addressPhone,
      'pincode': pincode,
      'buyer': buyer,
      'timeStamp': timeStamp,
      'createdTime': createdTime,
    };
  }

  // Convenience getters with null safety
  int get discountAmount => (actualPrice ?? 0) - (orderPrice ?? 0);
  double get discountPercentage {
    final actual = actualPrice ?? 0;
    final order = orderPrice ?? 0;
    return actual > 0 ? ((actual - order) / actual) * 100 : 0.0;
  }

  bool get hasDiscount => (actualPrice ?? 0) > (orderPrice ?? 0);
  bool get isCashbackType => type?.toLowerCase() == 'cashback';
  bool get isDiscountType => type?.toLowerCase() == 'discount';
  bool get isPending => status?.toLowerCase() == 'pending';
  bool get isCompleted => status?.toLowerCase() == 'completed';
  bool get isCancelled => status?.toLowerCase() == 'cancelled';

  // Parse DateTime from timestamp
  DateTime? get dateTime =>
      timeStamp != null ? DateTime.tryParse(timeStamp!) : null;
  DateTime? get createdDateTime =>
      createdTime != null ? DateTime.tryParse(createdTime!) : null;

  // Parse color information
  List<String> get colorList =>
      color?.split(',').where((c) => c.isNotEmpty).toList() ?? [];

  // Parse cashback amount
  int? get cashbackAmount => cashback != null ? int.tryParse(cashback!) : null;
}

class DealModel {
  final String id;
  final int? currentQuantity;
  final int? leftQuantity;
  final bool? visible;

  DealModel({
    required this.id,
    this.currentQuantity,
    this.leftQuantity,
    this.visible,
  });

  factory DealModel.fromJson(Map<String, dynamic> json) {
    return DealModel(
      id: json['id'] as String,
      currentQuantity: json['currentQuantity'] as int?,
      leftQuantity: json['leftQuantity'] as int?,
      visible: json['visible'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'currentQuantity': currentQuantity,
      'leftQuantity': leftQuantity,
      'visible': visible,
    };
  }

  // Convenience getters
  bool get isAvailable => (visible ?? false) && (leftQuantity ?? 0) > 0;
  bool get isOutOfStock => (leftQuantity ?? 0) <= 0;
}

class TdsInfo {
  final bool? tdsActive;
  final double? totalEarningsFY;

  TdsInfo({
    this.tdsActive,
    this.totalEarningsFY,
  });

  factory TdsInfo.fromJson(Map<String, dynamic> json) {
    return TdsInfo(
      tdsActive: json['tdsActive'] as bool?,
      totalEarningsFY: (json['totalEarningsFY'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tdsActive': tdsActive,
      'totalEarningsFY': totalEarningsFY,
    };
  }

  // Convenience getters with null safety
  bool get isTdsApplicable =>
      (tdsActive ?? false) && (totalEarningsFY ?? 0) > 0;
}
