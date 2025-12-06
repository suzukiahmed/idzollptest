import '../../../shared/model/pagination_model.dart';

class CardDealResponseModel {
  final bool success;
  final String? message;
  final List<CardDealModel> data;
  final PaginationModel pagination;

  CardDealResponseModel({
    required this.success,
    this.message,
    required this.data,
    required this.pagination,
  });

  factory CardDealResponseModel.fromJson(Map<String, dynamic> json) {
    final dataMap = json['data'] as Map<String, dynamic>;
    return CardDealResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String?,
      data: (dataMap['data'] as List<dynamic>)
          .map((item) => CardDealModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: PaginationModel.fromJson(dataMap),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'data': {
        'current_page': pagination.currentPage,
        'data': data.map((item) => item.toJson()).toList(),
        'first_page_url': null,
        'from': pagination.from,
        'last_page': pagination.lastPage,
        'last_page_url': null,
        'links': [],
        'next_page_url': null,
        'path': null,
        'per_page': pagination.perPage,
        'prev_page_url': null,
        'to': pagination.to,
        'total': pagination.total,
      },
    };
  }
}

class CardDealModel {
  final String id;
  final String name;
  final bool visible;
  final String timeStamp;
  final int price;
  final int actualPrice;
  final int quantity;
  final int? currentQuantity;
  final int cancelling;
  final int commission;
  final String color;
  final String service;
  final String addressId;
  final String extraInstructions;
  final String orderTime;
  final String card;
  final String links;
  final String linkLocation;
  final String? link1;
  final String? link2;
  final String? link3;
  final String? link4;
  final String? link5;
  final String? link6;
  final int userId;
  final int? buyerUserId;
  final String offerDetailsId;
  final OfferDetailsModel? offerDetails;
  final AddressModel? address;
  final String sellingPrice;
  final String type;
  final String cashback;
  final String createHash;
  final bool gst;
  final String gstName;
  final String gstNumber;

  CardDealModel({
    required this.id,
    required this.name,
    required this.visible,
    required this.timeStamp,
    required this.price,
    required this.actualPrice,
    required this.quantity,
    this.currentQuantity,
    required this.cancelling,
    required this.commission,
    required this.color,
    required this.service,
    required this.addressId,
    required this.extraInstructions,
    required this.orderTime,
    required this.card,
    required this.links,
    required this.linkLocation,
    this.link1,
    this.link2,
    this.link3,
    this.link4,
    this.link5,
    this.link6,
    required this.userId,
    this.buyerUserId,
    required this.offerDetailsId,
    this.offerDetails,
    this.address,
    required this.sellingPrice,
    required this.type,
    required this.cashback,
    required this.createHash,
    required this.gst,
    required this.gstName,
    required this.gstNumber,
  });

  factory CardDealModel.fromJson(Map<String, dynamic> json) {
    return CardDealModel(
      id: json['id'] as String,
      name: json['name'] as String,
      visible: json['visible'] as bool,
      timeStamp: json['timeStamp'] as String,
      price: json['price'] as int,
      actualPrice: json['actualPrice'] as int,
      quantity: json['quantity'] as int,
      currentQuantity: json['currentQuantity'] as int?,
      cancelling: json['cancelling'] as int,
      commission: json['commission'] as int,
      color: json['color'] as String,
      service: json['service'] as String,
      addressId: json['addressId'] as String,
      extraInstructions: json['extraInstructions'] as String,
      orderTime: json['orderTime'] as String,
      card: json['card'] as String,
      links: json['links'] as String,
      linkLocation: json['link_location'] as String? ?? '',
      link1: json['link1'] as String?,
      link2: json['link2'] as String?,
      link3: json['link3'] as String?,
      link4: json['link4'] as String?,
      link5: json['link5'] as String?,
      link6: json['link6'] as String?,
      userId: json['userId'] as int,
      buyerUserId: json['buyer_userId'] as int?,
      offerDetailsId: json['offerDetailsId'] as String,
      offerDetails: json['offer_details'] != null
          ? OfferDetailsModel.fromJson(
              json['offer_details'] as Map<String, dynamic>)
          : null,
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>)
          : null,
      sellingPrice: json['sellingPrice'] as String,
      type: json['type'] as String,
      cashback: json['cashback'] as String,
      createHash: json['create_hash'] as String,
      gst: json['gst'].toString() == 'true',
      gstName: json['gst_name'] as String? ?? '',
      gstNumber: json['gst_number'] as String? ?? '',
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
      'link_location': linkLocation,
      'link1': link1,
      'link2': link2,
      'link3': link3,
      'link4': link4,
      'link5': link5,
      'link6': link6,
      'userId': userId,
      'buyer_userId': buyerUserId,
      'offerDetailsId': offerDetailsId,
      'offer_details': offerDetails?.toJson(),
      'address': address?.toJson(),
      'sellingPrice': sellingPrice,
      'type': type,
      'cashback': cashback,
      'create_hash': createHash,
      'gst': gst,
      'gst_name': gstName,
      'gst_number': gstNumber,
    };
  }

  // Convenience getters
  int get discountAmount => actualPrice - price;
  double get discountPercentage =>
      actualPrice > 0 ? ((actualPrice - price) / actualPrice) * 100 : 0;
  bool get hasDiscount => actualPrice > price;
  bool get isCashbackType => type.toLowerCase() == 'cashback';
  bool get isDiscountType => type.toLowerCase() == 'discount';

  // Parse cashback as integer
  int get cashbackAmount => int.tryParse(cashback) ?? 0;

  // Parse selling price as integer
  int get sellingPriceAmount => int.tryParse(sellingPrice) ?? 0;

  // Check if item is available
  bool get isAvailable => (currentQuantity ?? 0) > 0 && visible;

  // Parse DateTime from timestamp
  DateTime? get dateTime => DateTime.tryParse(timeStamp);

  // Parse colors from color string
  List<ColorOption> get colorOptions {
    if (color.isEmpty) return [];
    return color
        .split(',')
        .where((c) => c.isNotEmpty)
        .map((c) {
          final parts = c.split(':');
          if (parts.length == 2) {
            return ColorOption(name: parts[0], hexCode: parts[1]);
          }
          return null;
        })
        .whereType<ColorOption>()
        .toList();
  }
}

class OfferDetailsModel {
  final String id;
  final String name;
  final String card;
  final String service;
  final String dateFrom;
  final String dateTo;
  final int maxDiscount;
  final String perDiscount;
  final int maxCashback;
  final String perCashback;
  final String offerDetails;
  final int userId;
  final String timeStamp;
  final String link;
  final String createHash;

  OfferDetailsModel({
    required this.id,
    required this.name,
    required this.card,
    required this.service,
    required this.dateFrom,
    required this.dateTo,
    required this.maxDiscount,
    required this.perDiscount,
    required this.maxCashback,
    required this.perCashback,
    required this.offerDetails,
    required this.userId,
    required this.timeStamp,
    required this.link,
    required this.createHash,
  });

  factory OfferDetailsModel.fromJson(Map<String, dynamic> json) {
    return OfferDetailsModel(
      id: json['id'] as String,
      name: json['name'] as String,
      card: json['card'] as String? ?? '',
      service: json['service'] as String,
      dateFrom: json['dateFrom'] as String? ?? '',
      dateTo: json['dateTo'] as String? ?? '',
      maxDiscount: json['maxDiscount'] as int? ?? 0,
      perDiscount: json['perDiscount'] as String? ?? '',
      maxCashback: json['maxCashback'] as int? ?? 0,
      perCashback: json['perCashback'] as String? ?? '',
      offerDetails: json['offerDetails'] as String? ?? '',
      userId: json['userId'] as int,
      timeStamp: json['timeStamp'] as String,
      link: json['link'] as String? ?? '',
      createHash: json['create_hash'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'card': card,
      'service': service,
      'dateFrom': dateFrom,
      'dateTo': dateTo,
      'maxDiscount': maxDiscount,
      'perDiscount': perDiscount,
      'maxCashback': maxCashback,
      'perCashback': perCashback,
      'offerDetails': offerDetails,
      'userId': userId,
      'timeStamp': timeStamp,
      'link': link,
      'create_hash': createHash,
    };
  }
}

class AddressModel {
  final int id;
  final String name;
  final String nameBucket;
  final String nameAddress;
  final String line1;
  final String line2;
  final String line1Bucket;
  final String landmark;
  final String line2Bucket;
  final String landmarkBucket;
  final String phone;
  final String phoneBucket;
  final String pincode;
  final String pincodeBucket;
  final String timeStamp;
  final int userId;
  final int? buyerUserId;
  final String owner;
  final String createHash;
  final String tag;
  final String gstName;
  final String gstNumber;
  final String? buyerScore;
  final String? actualAddress;

  AddressModel({
    required this.id,
    required this.name,
    required this.nameBucket,
    required this.nameAddress,
    required this.line1,
    required this.line2,
    required this.line1Bucket,
    required this.landmark,
    required this.line2Bucket,
    required this.landmarkBucket,
    required this.phone,
    required this.phoneBucket,
    required this.pincode,
    required this.pincodeBucket,
    required this.timeStamp,
    required this.userId,
    this.buyerUserId,
    required this.owner,
    required this.createHash,
    required this.tag,
    required this.gstName,
    required this.gstNumber,
    this.buyerScore,
    this.actualAddress,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as int,
      name: json['name'] as String,
      nameBucket: json['name_bucket'] as String? ?? '',
      nameAddress: json['name_address'] as String? ?? '',
      line1: json['line1'] as String? ?? '',
      line2: json['line2'] as String? ?? '',
      line1Bucket: json['line1_bucket'] as String? ?? '',
      landmark: json['landmark'] as String? ?? '',
      line2Bucket: json['line2_bucket'] as String? ?? '',
      landmarkBucket: json['landmark_bucket'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      phoneBucket: json['phone_bucket'] as String? ?? '',
      pincode: json['pincode'] as String? ?? '',
      pincodeBucket: json['pincode_bucket'] as String? ?? '',
      timeStamp: json['timeStamp'] as String,
      userId: json['userId'] as int,
      buyerUserId: json['buyer_userId'] as int?,
      owner: json['owner'] as String,
      createHash: json['create_hash'] as String? ?? '',
      tag: json['tag'] as String? ?? '',
      gstName: json['gst_name'] as String? ?? '',
      gstNumber: json['gst_number'] as String? ?? '',
      buyerScore: json['buyer_score'] as String?,
      actualAddress: json['actual_address'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'name_bucket': nameBucket,
      'name_address': nameAddress,
      'line1': line1,
      'line2': line2,
      'line1_bucket': line1Bucket,
      'landmark': landmark,
      'line2_bucket': line2Bucket,
      'landmark_bucket': landmarkBucket,
      'phone': phone,
      'phone_bucket': phoneBucket,
      'pincode': pincode,
      'pincode_bucket': pincodeBucket,
      'timeStamp': timeStamp,
      'userId': userId,
      'buyer_userId': buyerUserId,
      'owner': owner,
      'create_hash': createHash,
      'tag': tag,
      'gst_name': gstName,
      'gst_number': gstNumber,
      'buyer_score': buyerScore,
      'actual_address': actualAddress,
    };
  }

  // Get list of pincodes (comma separated)
  List<String> get pincodes {
    if (pincode.isEmpty) return [];
    return pincode
        .split(',')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
  }

  // Get full address as single string
  String get fullAddress {
    final parts =
        [line1, line2, landmark, pincode].where((p) => p.isNotEmpty).toList();
    return parts.join(', ');
  }
}

class ColorOption {
  final String name;
  final String hexCode;

  ColorOption({required this.name, required this.hexCode});

  @override
  String toString() => name;
}
