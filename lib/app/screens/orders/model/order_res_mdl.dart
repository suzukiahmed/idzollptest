// To parse this JSON data, do
//
//     final orderResMdl = orderResMdlFromJson(jsonString);

import 'package:idzo_lite/app/core/utils/helpers/format_date_time.dart';
// Local Deal model is defined below to avoid cross-file dependency

class OrderResMdl {
  final String id;
  final String? dealId;
  final String status;
  final String? userId;
  final String? buyer;
  final String? timeStamp;
  final String? userName;
  final String? buyerName;
  final String createdTime;
  final String? name;
  final String service;
  final String? type;
  final String? card;
  final String? actualPrice;
  final String? orderPrice;
  final String? commission;
  final String? cashback;
  final String? sellingPrice;
  final String? soldPrice;
  final String? toReceive;
  final String? orderId;
  final String? courier;
  final String? trackingId;
  final String? account;
  final String? adminAccountId;
  final String? addressName;
  final String? addressLine1;
  final String? addressLine2;
  final String? addressPhone;
  final String? pincode;
  final String? otp;
  final String? delBPhone;
  final String? delBToPhone;
  final String? delBotp;
  final String? addressLandmark;
  final String? orderedTime;
  final String? shippedTime;
  final String? outForDeliveryTime;
  final String? deliveredTime;
  final String? paymentTime;
  final String? markedDeliveredBy;
  final String? otpRequest;
  final String? phoneRequest;
  final String? combo;
  final String? imei;
  final String? color;
  final bool? orderVerified;
  final bool? invoiceUploaded;
  final bool? gstInvoiceVerified;
  final bool? messagesent;
  final String? scannedTime;
  final String? createHash;
  final bool? tdsPaid;
  final bool? gst;
  final String? scannedBy;
  final String? expectedDeliveryDate;
  final String? userRemarks;
  final String? adminRemarks;
  final bool? isUpdating;
  final String? gstName;
  final String? gstNumber;
  final String? links;
  final Deal? deal;
  final String? orderedDate;
  // New fields for PDF documents
  final String? invoicePdf;
  final String? warrantyPdf;
  final String? expectedDelivery;

  OrderResMdl({
    required this.id,
    this.dealId,
    required this.status,
    this.userId,
    this.buyer,
    this.timeStamp,
    this.userName,
    this.buyerName,
    required this.createdTime,
    this.expectedDelivery,
    this.name,
    required this.service,
    this.type,
    this.card,
    this.actualPrice,
    this.orderPrice,
    this.links,
    this.orderedDate,
    this.commission,
    this.cashback,
    this.sellingPrice,
    this.soldPrice,
    this.toReceive,
    this.orderId,
    this.courier,
    this.trackingId,
    this.account,
    this.adminAccountId,
    this.addressName,
    this.addressLine1,
    this.addressLine2,
    this.addressPhone,
    this.pincode,
    this.otp,
    this.delBPhone,
    this.delBToPhone,
    this.delBotp,
    this.addressLandmark,
    this.orderedTime,
    this.shippedTime,
    this.outForDeliveryTime,
    this.deliveredTime,
    this.paymentTime,
    this.markedDeliveredBy,
    this.otpRequest,
    this.phoneRequest,
    this.combo,
    this.imei,
    this.color,
    this.orderVerified,
    this.invoiceUploaded,
    this.gstInvoiceVerified,
    this.messagesent,
    this.scannedTime,
    this.createHash,
    this.tdsPaid,
    this.gst,
    this.gstName,
    this.scannedBy,
    this.expectedDeliveryDate,
    this.userRemarks,
    this.gstNumber,
    this.adminRemarks,
    this.isUpdating,
    this.deal,
    this.invoicePdf,
    this.warrantyPdf,
  });

  factory OrderResMdl.fromJson(Map<String, dynamic> data) {
    Map<String, dynamic> json = data['data'];
    List<String> gstDetails =
        json['gst'] != null && json['gst'].toString() != 'null'
            ? json['gst'].toString().split(',')
            : [];

    // Assign the values to the respective variables

    return OrderResMdl(
      orderedDate: json["orderedTime"] != null
          ? formatDate(date: json["orderedTime"], format: "dd/MM/yyyy")
          : null,
      id: json["id"]?.toString() ?? "",
      gstNumber: gstDetails.isNotEmpty ? gstDetails[0] : null,
      gstName: gstDetails.length > 1 ? gstDetails[1] : null,
      links: json['links']?.toString(),
      dealId: json["dealId"]?.toString(),
      status: (json["status"] == "Delivery under confirmation" ||
              json["status"] == "Delivered0" ||
              json["status"] == "On Hold"
          ? "Delivered"
          : (json["status"] == "Scanned"
              ? "Out for Delivery"
              : json['status'] == 'pending'
                  ? "initiated"
                  : json['status'].toString())),
      userId: json["userId"]?.toString(),
      buyer: json["buyer_userId"]?.toString(),
      timeStamp: json["timeStamp"]?.toString(),
      userName: json["userName"]?.toString(),
      buyerName: json["buyerName"]?.toString(),
      createdTime: json["createdTime"].toString(),
      name: json["name"]?.toString(),
      service: json["service"]?.toString() ?? "",
      type: json["type"]?.toString(),
      expectedDelivery: json["Expected_Delivery_Date"]?.toString(),
      isUpdating: false,
      card: json["card"]?.toString(),
      actualPrice: json["actualPrice"]?.toString(),
      orderPrice: json["orderPrice"]?.toString(),
      commission: json["commission"]?.toString(),
      cashback: json["cashback"]?.toString(),
      sellingPrice: json["sellingPrice"]?.toString(),
      soldPrice: json["soldPrice"]?.toString(),
      toReceive: json["toReceive"]?.toString(),
      orderId: json["orderId"]?.toString(),
      courier: json["courier"]?.toString(),
      trackingId: json["trackingId"]?.toString(),
      account: json["account"]?.toString(),
      adminAccountId: json["adminAccountId"]?.toString(),
      addressName: json["addressName"]?.toString(),
      addressLine1: json["addressLine1"]?.toString(),
      addressLine2: json["addressLine2"]?.toString(),
      addressPhone: json["addressPhone"]?.toString(),
      pincode: json["pincode"]?.toString(),
      otp: json["OTP"]?.toString(),
      delBPhone: json["delBPhone"]?.toString(),
      delBToPhone: json["delBToPhone"]?.toString(),
      delBotp: json["delBOTP"]?.toString(),
      addressLandmark: json["addressLandmark"]?.toString(),
      orderedTime: json["orderedTime"] != null
          ? formatDate(date: json["orderedTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      shippedTime: json["shippedTime"] != null
          ? formatDate(date: json["shippedTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      outForDeliveryTime: json["outForDeliveryTime"] != null
          ? formatDate(
              date: json["outForDeliveryTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      deliveredTime: json["deliveredTime"] != null
          ? formatDate(
              date: json["deliveredTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      paymentTime: json["paymentTime"] != null
          ? formatDate(date: json["paymentTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      markedDeliveredBy: json["markedDeliveredBy"]?.toString(),
      otpRequest: json["OTPRequest"]?.toString(),
      phoneRequest: json["phoneRequest"]?.toString(),
      combo: json["combo"]?.toString(),
      imei: json["imei"]?.toString(),
      color: json["color"]?.toString(),
      orderVerified: json["order_verified"]?.toString() == 'true',
      invoiceUploaded: json["invoice_uploaded"]?.toString() == 'true',
      gstInvoiceVerified: json["gst_invoice_verified"]?.toString() == 'true',
      messagesent: json["messagesent"]?.toString() == 'true',
      scannedTime: json["scannedTime"] != null
          ? formatDate(date: json["scannedTime"], format: "dd/MM/yyyy hh:mm a")
          : null,
      createHash: json["create_hash"]?.toString(),
      tdsPaid: json["tdsPaid"]?.toString() == 'true',
      gst: json["gst"].toString() == 'false' || json["gst"].toString() == ','
          ? false
          : true,
      scannedBy: json["scannedBy"]?.toString(),
      expectedDeliveryDate: json["Expected_Delivery_Date"] != null
          ? formatDate(
              date: json["Expected_Delivery_Date"], format: "dd/MM/yyyy")
          : null,
      userRemarks: json["user_remarks"]?.toString(),
      adminRemarks: json["admin_remarks"]?.toString(),
      invoicePdf: json["invoice_path"]?.toString(),
      warrantyPdf: json["warranty_path"]?.toString(),
      deal: json["deal"] != null
          ? Deal.fromJson(json["deal"] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "dealId": dealId,
        "status": status,
        "userId": userId,
        "buyer": buyer,
        "timeStamp": timeStamp,
        "userName": userName,
        "buyerName": buyerName,
        "createdTime": createdTime,
        "name": name,
        "service": service,
        "type": type,
        "card": card,
        "actualPrice": actualPrice,
        "orderPrice": orderPrice,
        "commission": commission,
        "cashback": cashback,
        "sellingPrice": sellingPrice,
        "soldPrice": soldPrice,
        "toReceive": toReceive,
        "orderId": orderId,
        "courier": courier,
        "trackingId": trackingId,
        "account": account,
        "adminAccountId": adminAccountId,
        "addressName": addressName,
        "addressLine1": addressLine1,
        "addressLine2": addressLine2,
        "addressPhone": addressPhone,
        "pincode": pincode,
        "OTP": otp,
        "delBPhone": delBPhone,
        "delBToPhone": delBToPhone,
        "delBOTP": delBotp,
        "addressLandmark": addressLandmark,
        "orderedTime": orderedTime,
        "shippedTime": shippedTime,
        "outForDeliveryTime": outForDeliveryTime,
        "deliveredTime": deliveredTime,
        "paymentTime": paymentTime,
        "markedDeliveredBy": markedDeliveredBy,
        "OTPRequest": otpRequest,
        "phoneRequest": phoneRequest,
        "combo": combo,
        "imei": imei,
        "color": color,
        "order_verified": orderVerified,
        "invoice_uploaded": invoiceUploaded,
        "gst_invoice_verified": gstInvoiceVerified,
        "messagesent": messagesent,
        "scannedTime": scannedTime,
        "create_hash": createHash,
        "tdsPaid": tdsPaid,
        "gst": gst,
        "scannedBy": scannedBy,
        "Expected_Delivery_Date": expectedDeliveryDate,
        "user_remarks": userRemarks,
        "admin_remarks": adminRemarks,
        "deal": deal?.toJson(),
        "invoicePdf": invoicePdf,
        "warrantyPdf": warrantyPdf,
      };

  // Add a copyWith method to allow updating fields
  OrderResMdl copyWith({
    String? invoicePdf,
    String? warrantyPdf,
  }) {
    return OrderResMdl(
      id: id,
      dealId: dealId,
      status: status,
      expectedDelivery: expectedDelivery,
      userId: userId,
      buyer: buyer,
      timeStamp: timeStamp,
      userName: userName,
      buyerName: buyerName,
      createdTime: createdTime,
      name: name,
      service: service,
      type: type,
      card: card,
      actualPrice: actualPrice,
      orderPrice: orderPrice,
      commission: commission,
      cashback: cashback,
      sellingPrice: sellingPrice,
      soldPrice: soldPrice,
      toReceive: toReceive,
      orderId: orderId,
      courier: courier,
      trackingId: trackingId,
      account: account,
      adminAccountId: adminAccountId,
      addressName: addressName,
      addressLine1: addressLine1,
      addressLine2: addressLine2,
      addressPhone: addressPhone,
      pincode: pincode,
      otp: otp,
      delBPhone: delBPhone,
      delBToPhone: delBToPhone,
      delBotp: delBotp,
      addressLandmark: addressLandmark,
      orderedTime: orderedTime,
      shippedTime: shippedTime,
      outForDeliveryTime: outForDeliveryTime,
      deliveredTime: deliveredTime,
      paymentTime: paymentTime,
      markedDeliveredBy: markedDeliveredBy,
      otpRequest: otpRequest,
      phoneRequest: phoneRequest,
      combo: combo,
      imei: imei,
      color: color,
      orderVerified: orderVerified,
      invoiceUploaded: invoiceUploaded,
      gstInvoiceVerified: gstInvoiceVerified,
      messagesent: messagesent,
      scannedTime: scannedTime,
      createHash: createHash,
      tdsPaid: tdsPaid,
      gst: gst,
      scannedBy: scannedBy,
      expectedDeliveryDate: expectedDeliveryDate,
      userRemarks: userRemarks,
      adminRemarks: adminRemarks,
      isUpdating: isUpdating,
      links: links,
      orderedDate: orderedDate,
      gstName: gstName,
      gstNumber: gstNumber,
      invoicePdf: invoicePdf ?? this.invoicePdf,
      warrantyPdf: warrantyPdf ?? this.warrantyPdf,
      deal: deal ?? deal,
    );
  }
}

// Local Deal model extracted to keep Order model self-contained.
class Deal {
  final String id;
  final String? name;
  final bool? visible;
  final String? timeStamp;
  final int? price;
  final int? actualPrice;
  final int? quantity;
  final int? currentQuantity;
  final int? cancelling;
  final int? commission;
  final String? color;
  final String? service;
  final String? addressId;
  final String? extraInstructions;
  final String? orderTime;
  final String? card;
  final String? links;
  final int? userId;
  final String? offerDetailsId;
  final String? sellingPrice;
  final String? type;
  final String? cashback;
  final String? createHash;
  final bool? gst;
  final String? gstName;
  final String? gstNumber;

  Deal({
    required this.id,
    this.name,
    this.visible,
    this.timeStamp,
    this.price,
    this.actualPrice,
    this.quantity,
    this.currentQuantity,
    this.cancelling,
    this.commission,
    this.color,
    this.service,
    this.addressId,
    this.extraInstructions,
    this.orderTime,
    this.card,
    this.links,
    this.userId,
    this.offerDetailsId,
    this.sellingPrice,
    this.type,
    this.cashback,
    this.createHash,
    this.gst,
    this.gstName,
    this.gstNumber,
  });

  factory Deal.fromJson(Map<String, dynamic> json) {
    return Deal(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString(),
      visible: json['visible'] as bool?,
      timeStamp: json['timeStamp']?.toString(),
      price: (json['price'] is int)
          ? json['price'] as int
          : (json['price'] != null
              ? int.tryParse(json['price'].toString())
              : null),
      actualPrice: (json['actualPrice'] is int)
          ? json['actualPrice'] as int
          : (json['actualPrice'] != null
              ? int.tryParse(json['actualPrice'].toString())
              : null),
      quantity: (json['quantity'] is int)
          ? json['quantity'] as int
          : (json['quantity'] != null
              ? int.tryParse(json['quantity'].toString())
              : null),
      currentQuantity: (json['currentQuantity'] is int)
          ? json['currentQuantity'] as int
          : (json['currentQuantity'] != null
              ? int.tryParse(json['currentQuantity'].toString())
              : null),
      cancelling: (json['cancelling'] is int)
          ? json['cancelling'] as int
          : (json['cancelling'] != null
              ? int.tryParse(json['cancelling'].toString())
              : null),
      commission: (json['commission'] is int)
          ? json['commission'] as int
          : (json['commission'] != null
              ? int.tryParse(json['commission'].toString())
              : null),
      color: json['color']?.toString(),
      service: json['service']?.toString(),
      addressId: json['addressId']?.toString(),
      extraInstructions: json['extraInstructions']?.toString(),
      orderTime: json['orderTime']?.toString(),
      card: json['card']?.toString(),
      links: json['links']?.toString(),
      userId: (json['userId'] is int)
          ? json['userId'] as int
          : (json['userId'] != null
              ? int.tryParse(json['userId'].toString())
              : null),
      offerDetailsId: json['offerDetailsId']?.toString(),
      sellingPrice: json['sellingPrice']?.toString(),
      type: json['type']?.toString(),
      cashback: json['cashback']?.toString(),
      createHash: json['create_hash']?.toString(),
      gst: json['gst'] is bool
          ? json['gst'] as bool
          : (json['gst']?.toString() == 'true'),
      gstName: json['gst_name']?.toString(),
      gstNumber: json['gst_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'visible': visible,
      'timeStamp': timeStamp,
      'price': price,
      'actualPrice': actualPrice,
      'quantity': quantity,
      'currentQuantity': currentQuantity,
      'cancelling': cancelling,
      'commission': commission,
      'color': color,
      'service': service,
      'addressId': addressId,
      'extraInstructions': extraInstructions,
      'orderTime': orderTime,
      'card': card,
      'links': links,
      'userId': userId,
      'offerDetailsId': offerDetailsId,
      'sellingPrice': sellingPrice,
      'type': type,
      'cashback': cashback,
      'create_hash': createHash,
      'gst': gst,
      'gst_name': gstName,
      'gst_number': gstNumber,
    };
  }
}
