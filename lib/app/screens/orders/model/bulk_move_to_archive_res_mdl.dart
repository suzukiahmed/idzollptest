import 'dart:convert';

class BulkMoveToArchiveResMdl {
  final bool? success;
  final String? message;
  final Data? data;

  BulkMoveToArchiveResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory BulkMoveToArchiveResMdl.fromRawJson(String str) =>
      BulkMoveToArchiveResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BulkMoveToArchiveResMdl.fromJson(Map<String, dynamic> json) =>
      BulkMoveToArchiveResMdl(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class Data {
  final List<String>? archivedOrderIds;
  final List<Archived>? archived;
  final List<dynamic>? failed;
  final int? totalProcessed;
  final int? successful;
  final int? failedCount;

  Data({
    this.archivedOrderIds,
    this.archived,
    this.failed,
    this.totalProcessed,
    this.successful,
    this.failedCount,
  });

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        archivedOrderIds: json["archived_order_ids"] == null
            ? []
            : List<String>.from(json["archived_order_ids"]!.map((x) => x)),
        archived: json["archived"] == null
            ? []
            : List<Archived>.from(
                json["archived"]!.map((x) => Archived.fromJson(x))),
        failed: json["failed"] == null
            ? []
            : List<dynamic>.from(json["failed"]!.map((x) => x)),
        totalProcessed: json["total_processed"],
        successful: json["successful"],
        failedCount: json["failed_count"],
      );

  Map<String, dynamic> toJson() => {
        "archived_order_ids": archivedOrderIds == null
            ? []
            : List<dynamic>.from(archivedOrderIds!.map((x) => x)),
        "archived": archived == null
            ? []
            : List<dynamic>.from(archived!.map((x) => x.toJson())),
        "failed":
            failed == null ? [] : List<dynamic>.from(failed!.map((x) => x)),
        "total_processed": totalProcessed,
        "successful": successful,
        "failed_count": failedCount,
      };
}

class Archived {
  final String? id;
  final String? service;
  final String? name;
  final String? offerId;
  final int? commission;
  final int? orderPrice;
  final int? received;
  final int? userId;
  final int? buyerUserId;
  final dynamic orderId;
  final String? type;
  final String? card;
  final String? addressName;
  final int? pincode;
  final DateTime? timeStamp;

  Archived({
    this.id,
    this.service,
    this.name,
    this.offerId,
    this.commission,
    this.orderPrice,
    this.received,
    this.userId,
    this.buyerUserId,
    this.orderId,
    this.type,
    this.card,
    this.addressName,
    this.pincode,
    this.timeStamp,
  });

  factory Archived.fromRawJson(String str) =>
      Archived.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Archived.fromJson(Map<String, dynamic> json) => Archived(
        id: json["id"],
        service: json["service"],
        name: json["name"],
        offerId: json["offerId"],
        commission: json["commission"],
        orderPrice: json["orderPrice"],
        received: json["received"],
        userId: json["userId"],
        buyerUserId: json["buyer_userId"],
        orderId: json["orderId"],
        type: json["type"],
        card: json["card"],
        addressName: json["addressName"],
        pincode: json["pincode"],
        timeStamp: json["timeStamp"] == null
            ? null
            : DateTime.parse(json["timeStamp"]),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "service": service,
        "name": name,
        "offerId": offerId,
        "commission": commission,
        "orderPrice": orderPrice,
        "received": received,
        "userId": userId,
        "buyer_userId": buyerUserId,
        "orderId": orderId,
        "type": type,
        "card": card,
        "addressName": addressName,
        "pincode": pincode,
        "timeStamp": timeStamp?.toIso8601String(),
      };
}
