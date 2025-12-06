import 'dart:convert';

class UserHistoryResMdl {
  final bool success;
  final UserHistoryData? data;

  UserHistoryResMdl({
    required this.success,
    this.data,
  });

  factory UserHistoryResMdl.fromRawJson(String str) =>
      UserHistoryResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserHistoryResMdl.fromJson(Map<String, dynamic> json) =>
      UserHistoryResMdl(
        success: json["success"] ?? false,
        data: json["data"] == null
            ? null
            : UserHistoryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
      };
}

class UserHistoryData {
  final Summary? summary;
  final List<Order> orders;
  final Totals? totals;
  final Sheet? sheet;

  UserHistoryData({
    this.summary,
    required this.orders,
    this.totals,
    this.sheet,
  });

  factory UserHistoryData.fromJson(Map<String, dynamic> json) =>
      UserHistoryData(
        summary:
            json["summary"] == null ? null : Summary.fromJson(json["summary"]),
        orders: json["orders"] == null
            ? []
            : List<Order>.from(json["orders"].map((x) => Order.fromJson(x))),
        totals: json["totals"] == null ? null : Totals.fromJson(json["totals"]),
        sheet: json["sheet"] == null ? null : Sheet.fromJson(json["sheet"]),
      );

  Map<String, dynamic> toJson() => {
        "summary": summary?.toJson(),
        "orders": List<dynamic>.from(orders.map((x) => x.toJson())),
        "totals": totals?.toJson(),
        "sheet": sheet?.toJson(),
      };
}

class Summary {
  final int? totalEarningsFromIdzo;
  final int? totalEarningsFromFy;
  final int? totalTransactionsThroughIdzo;
  final int? amountEarnedThroughDiscountDeals;
  final int? amountEarnedThroughCashbackDeals;
  final int? numberOfOrdersCompleted;
  final int? numberOfOrdersInProgress;
  final int? totalAmountPendingFromIdzo;

  Summary({
    this.totalEarningsFromIdzo,
    this.totalEarningsFromFy,
    this.totalTransactionsThroughIdzo,
    this.amountEarnedThroughDiscountDeals,
    this.amountEarnedThroughCashbackDeals,
    this.numberOfOrdersCompleted,
    this.numberOfOrdersInProgress,
    this.totalAmountPendingFromIdzo,
  });

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
        totalEarningsFromIdzo: json["total_earnings_from_idzo"],
        totalEarningsFromFy: json["total_earnings_from_fy"],
        totalTransactionsThroughIdzo: json["total_transactions_through_idzo"],
        amountEarnedThroughDiscountDeals:
            json["amount_earned_through_discount_deals"],
        amountEarnedThroughCashbackDeals:
            json["amount_earned_through_cashback_deals"],
        numberOfOrdersCompleted: json["number_of_orders_completed"],
        numberOfOrdersInProgress: json["number_of_orders_in_progress"],
        totalAmountPendingFromIdzo: json["total_amount_pending_from_idzo"],
      );

  Map<String, dynamic> toJson() => {
        "total_earnings_from_idzo": totalEarningsFromIdzo,
        "total_earnings_from_fy": totalEarningsFromFy,
        "total_transactions_through_idzo": totalTransactionsThroughIdzo,
        "amount_earned_through_discount_deals":
            amountEarnedThroughDiscountDeals,
        "amount_earned_through_cashback_deals":
            amountEarnedThroughCashbackDeals,
        "number_of_orders_completed": numberOfOrdersCompleted,
        "number_of_orders_in_progress": numberOfOrdersInProgress,
        "total_amount_pending_from_idzo": totalAmountPendingFromIdzo,
      };
}

class Order {
  final int? sn;
  final String? productName;
  final String? orderId;
  final String? idzoId;
  final String? orderedDate;
  final int? amountReceivedToBeReceived;
  final int? commission;
  final int? tds;
  final String? orderStatus;
  final String? cardCouponUsed;
  final String? website;
  final String? offerType;
  final String? trackingId;
  final String? addressName;
  final dynamic pincode; // Can be int or String
  final String? shippedDate;
  final String? ofdDate;
  final String? paymentReleasedDate;
  final String? source;

  Order({
    this.sn,
    this.productName,
    this.orderId,
    this.idzoId,
    this.orderedDate,
    this.amountReceivedToBeReceived,
    this.commission,
    this.tds,
    this.orderStatus,
    this.cardCouponUsed,
    this.website,
    this.offerType,
    this.trackingId,
    this.addressName,
    this.pincode,
    this.shippedDate,
    this.ofdDate,
    this.paymentReleasedDate,
    this.source,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        sn: json["sn"],
        productName: json["product_name"],
        orderId: json["order_id"],
        idzoId: json["idzo_id"],
        orderedDate: json["ordered_date"],
        amountReceivedToBeReceived: json["amount_received_to_be_received"],
        commission: json["commission"],
        tds: json["tds"],
        orderStatus: json["order_status"],
        cardCouponUsed: json["card_coupon_used"],
        website: json["website"],
        offerType: json["offer_type"],
        trackingId: json["tracking_id"],
        addressName: json["address_name"],
        pincode: json["pincode"],
        shippedDate: json["shipped_date"],
        ofdDate: json["ofd_date"],
        paymentReleasedDate: json["payment_released_date"],
        source: json["source"],
      );

  Map<String, dynamic> toJson() => {
        "sn": sn,
        "product_name": productName,
        "order_id": orderId,
        "idzo_id": idzoId,
        "ordered_date": orderedDate,
        "amount_received_to_be_received": amountReceivedToBeReceived,
        "commission": commission,
        "tds": tds,
        "order_status": orderStatus,
        "card_coupon_used": cardCouponUsed,
        "website": website,
        "offer_type": offerType,
        "tracking_id": trackingId,
        "address_name": addressName,
        "pincode": pincode,
        "shipped_date": shippedDate,
        "ofd_date": ofdDate,
        "payment_released_date": paymentReleasedDate,
        "source": source,
      };
}

class Totals {
  final int? totalTransaction;
  final int? totalEarnings;

  Totals({
    this.totalTransaction,
    this.totalEarnings,
  });

  factory Totals.fromJson(Map<String, dynamic> json) => Totals(
        totalTransaction: json["total_transaction"],
        totalEarnings: json["total_earnings"],
      );

  Map<String, dynamic> toJson() => {
        "total_transaction": totalTransaction,
        "total_earnings": totalEarnings,
      };
}

class Sheet {
  final String? filename;
  final String? filePath;
  final String? downloadUrl;
  final String? generatedAt;

  Sheet({
    this.filename,
    this.filePath,
    this.downloadUrl,
    this.generatedAt,
  });

  factory Sheet.fromJson(Map<String, dynamic> json) => Sheet(
        filename: json["filename"],
        filePath: json["file_path"],
        downloadUrl: json["download_url"],
        generatedAt: json["generated_at"],
      );

  Map<String, dynamic> toJson() => {
        "filename": filename,
        "file_path": filePath,
        "download_url": downloadUrl,
        "generated_at": generatedAt,
      };
}
