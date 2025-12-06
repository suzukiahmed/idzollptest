import 'package:idzo_lite/app/shared/model/pagination_model.dart';

class OrderListingResMdl {
  final bool success;
  final String? message;
  final List<OrderModel> data;
  final PaginationModel pagination;

  OrderListingResMdl({
    required this.success,
    this.message,
    required this.data,
    required this.pagination,
  });

  factory OrderListingResMdl.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>;
    return OrderListingResMdl(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: (dataMap['data'] as List<dynamic>)
          .map((item) => OrderModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: PaginationModel.fromJson(dataMap),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'data': data.map((order) => order.toJson()).toList(),
        'current_page': pagination.currentPage,
        'last_page': pagination.lastPage,
        'per_page': pagination.perPage,
        'total': pagination.total,
        'from': pagination.from,
        'to': pagination.to,
      },
    };
  }
}

class OrderModel {
  final String id;
  final String? orderId;
  final String? trackingId;
  final String? otp;
  final String? dealId;
  final String? status;
  final String? outForDeliveryTime;
  final String? buyer;
  final String? timeStamp;
  final String? userName;
  final String? buyerName;
  final String? createdTime;
  final String? name;
  final String? service;
  final String? type;
  final String? card;
  final String? actualPrice;
  final double orderPrice;
  final double commission;
  final String? cashback;
  final double sellingPrice;
  final String? soldPrice;
  final int toReceive;
  final String? courier;
  final String? account;
  final String? adminAccountId;
  final String? addressName;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressPhone;
  final int pincode;
  final String? delBPhone;
  final String? delBToPhone;
  final String? delBOTP;
  final String? addressLandmark;
  final String? orderedTime;
  final String? shippedTime;
  final String? deliveredTime;
  final String? paymentTime;
  final String? markedDeliveredBy;
  final String? otpRequest;
  final String? phoneRequest;
  final int combo;
  final String? imei;
  final String? color;
  final bool orderVerified;
  final bool invoiceUploaded;
  final bool gstInvoiceVerified;
  final bool messageSent;
  final String? scannedTime;
  final String? createHash;
  final bool tdsPaid;
  final String? gst;
  final int scannedBy;
  final String? expectedDeliveryDate;
  final String? userRemarks;
  final String? adminRemarks;
  final String? invoicePath;
  final String? invoiceAmount;
  final String? confirmedAt;
  final String? deliveryBoyName;
  final String? deliveryBoyPhone;
  final String? extraInstructions;
  final String? links;
  final String? duplicatePayment;
  final String? bankName;
  String? enteredTrackingId;
  String? selectedCourier;
  String? enteredOtp;
  String? enteredCourierName;

  OrderModel({
    required this.id,
    this.orderId,
    this.selectedCourier,
    this.enteredTrackingId,
    this.enteredOtp,
    this.enteredCourierName,
    this.trackingId,
    this.otp,
    this.dealId,
    this.status,
    this.outForDeliveryTime,
    this.buyer,
    this.timeStamp,
    this.userName,
    this.buyerName,
    this.createdTime,
    this.name,
    this.service,
    this.type,
    this.card,
    this.actualPrice,
    this.orderPrice = 0.0,
    this.commission = 0.0,
    this.cashback,
    this.sellingPrice = 0.0,
    this.soldPrice,
    this.toReceive = 0,
    this.courier,
    this.account,
    this.adminAccountId,
    this.addressName,
    this.addressLine1,
    this.addressLine2,
    this.addressPhone,
    this.pincode = 0,
    this.delBPhone,
    this.delBToPhone,
    this.delBOTP,
    this.addressLandmark,
    this.orderedTime,
    this.shippedTime,
    this.deliveredTime,
    this.paymentTime,
    this.markedDeliveredBy,
    this.otpRequest,
    this.phoneRequest,
    this.combo = 0,
    this.imei,
    this.color,
    this.orderVerified = false,
    this.invoiceUploaded = false,
    this.gstInvoiceVerified = false,
    this.messageSent = false,
    this.scannedTime,
    this.createHash,
    this.tdsPaid = false,
    this.gst,
    this.scannedBy = 0,
    this.expectedDeliveryDate,
    this.userRemarks,
    this.adminRemarks,
    this.invoicePath,
    this.invoiceAmount,
    this.confirmedAt,
    this.deliveryBoyName,
    this.deliveryBoyPhone,
    this.extraInstructions,
    this.links,
    this.duplicatePayment,
    this.bankName,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      orderId: json['orderId'] as String?,
      trackingId: json['trackingId'] as String?,
      otp: json['OTP'] as String?,
      dealId: json['dealId'] as String?,
      status: json['status'] == 'Delivery under confirmation'
          ? "Delivered"
          : json['status'].toString(),
      outForDeliveryTime: json['outForDeliveryTime'] as String?,
      buyer: json['buyer'] as String?,
      timeStamp: json['timeStamp'] as String?,
      userName: json['userName'] as String?,
      buyerName: json['buyerName'] as String?,
      createdTime: json['createdTime'] as String?,
      name: json['name'] as String?,
      service: json['service'] as String?,
      type: json['type'] as String?,
      card: json['card'] as String?,
      actualPrice: json['actualPrice'] as String?,
      orderPrice: (json['orderPrice'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      cashback: json['cashback'] as String?,
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      soldPrice: json['soldPrice'] as String?,
      toReceive: (json['toReceive'] as num?)?.toInt() ?? 0,
      courier: json['courier'] as String?,
      account: json['account'] as String?,
      adminAccountId: json['adminAccountId'] as String?,
      addressName: json['addressName'] as String?,
      addressLine1: json['addressLine1'] as String?,
      addressLine2: json['addressLine2'] as String?,
      addressPhone: json['addressPhone'] as String?,
      pincode: (json['pincode'] as num?)?.toInt() ?? 0,
      delBPhone: json['delBPhone'] as String?,
      delBToPhone: json['delBToPhone'] as String?,
      delBOTP: json['delBOTP'] as String?,
      addressLandmark: json['addressLandmark'] as String?,
      orderedTime: json['orderedTime'] as String?,
      shippedTime: json['shippedTime'] as String?,
      deliveredTime: json['deliveredTime'] as String?,
      paymentTime: json['paymentTime'] as String?,
      markedDeliveredBy: json['markedDeliveredBy'] as String?,
      otpRequest: json['OTPRequest'] as String?,
      phoneRequest: json['phoneRequest'] as String?,
      combo: (json['combo'] as num?)?.toInt() ?? 0,
      imei: json['imei'] as String?,
      color: json['color'] as String?,
      orderVerified: (json['order_verified'] as bool?) ?? false,
      invoiceUploaded: (json['invoice_uploaded'] as bool?) ?? false,
      gstInvoiceVerified: (json['gst_invoice_verified'] as bool?) ?? false,
      messageSent: (json['messagesent'] as bool?) ?? false,
      scannedTime: json['scannedTime'] as String?,
      createHash: json['create_hash'] as String?,
      tdsPaid: (json['tdsPaid'] as bool?) ?? false,
      gst: json['gst'] as String?,
      scannedBy: (json['scannedBy'] as num?)?.toInt() ?? 0,
      expectedDeliveryDate: json['Expected_Delivery_Date'] as String?,
      userRemarks: json['user_remarks'] as String?,
      adminRemarks: json['admin_remarks'] as String?,
      invoicePath: json['invoice_path'] as String?,
      invoiceAmount: json['invoice_amount'] as String?,
      confirmedAt: json['confirmed_at'] as String?,
      deliveryBoyName: json['delivery_boy_name'] as String?,
      deliveryBoyPhone: json['delivery_boy_phone'] as String?,
      extraInstructions: json['extraInstructions'] as String?,
      links: json['links'] as String?,
      duplicatePayment: json['duplicate_payment'] as String?,
      bankName: json['bankname'] as String?,
      selectedCourier: json['courier'] ??
          (json['service'].toString().toLowerCase() == 'amazon'
              ? "Amazon Shipping"
              : "Ekart"),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'orderId': orderId,
      'trackingId': trackingId,
      'OTP': otp,
      'dealId': dealId,
      'status': status,
      'outForDeliveryTime': outForDeliveryTime,
      'buyer': buyer,
      'timeStamp': timeStamp,
      'userName': userName,
      'buyerName': buyerName,
      'createdTime': createdTime,
      'name': name,
      'service': service,
      'type': type,
      'card': card,
      'actualPrice': actualPrice,
      'orderPrice': orderPrice,
      'commission': commission,
      'cashback': cashback,
      'sellingPrice': sellingPrice,
      'soldPrice': soldPrice,
      'toReceive': toReceive,
      'courier': courier,
      'account': account,
      'adminAccountId': adminAccountId,
      'addressName': addressName,
      'addressLine1': addressLine1,
      'addressLine2': addressLine2,
      'addressPhone': addressPhone,
      'pincode': pincode,
      'delBPhone': delBPhone,
      'delBToPhone': delBToPhone,
      'delBOTP': delBOTP,
      'addressLandmark': addressLandmark,
      'orderedTime': orderedTime,
      'shippedTime': shippedTime,
      'deliveredTime': deliveredTime,
      'paymentTime': paymentTime,
      'markedDeliveredBy': markedDeliveredBy,
      'OTPRequest': otpRequest,
      'phoneRequest': phoneRequest,
      'combo': combo,
      'imei': imei,
      'color': color,
      'order_verified': orderVerified,
      'invoice_uploaded': invoiceUploaded,
      'gst_invoice_verified': gstInvoiceVerified,
      'messagesent': messageSent,
      'scannedTime': scannedTime,
      'create_hash': createHash,
      'tdsPaid': tdsPaid,
      'gst': gst,
      'scannedBy': scannedBy,
      'Expected_Delivery_Date': expectedDeliveryDate,
      'user_remarks': userRemarks,
      'admin_remarks': adminRemarks,
      'invoice_path': invoicePath,
      'invoice_amount': invoiceAmount,
      'confirmed_at': confirmedAt,
      'delivery_boy_name': deliveryBoyName,
      'delivery_boy_phone': deliveryBoyPhone,
      'extraInstructions': extraInstructions,
      'links': links,
      'duplicate_payment': duplicatePayment,
      'bankname': bankName,
    };
  }
}
