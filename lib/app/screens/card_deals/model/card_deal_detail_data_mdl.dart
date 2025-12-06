class CardDealDetailData {
  final String id;
  final String name;
  final bool visible;
  final DateTime timeStamp;
  final String price;
  final String actualPrice;
  final String quantity;
  final String currentQuantity;
  final String cancelling;
  final String commission;
  final String color;
  final String service;
  final String addressId;
  final String extraInstructions;
  final String orderTime;
  final String card;
  final String links;
  final String? link1;
  final String? link2;
  final String? link3;
  final String? link4;
  final String? link5;
  final String? link6;
  final String userId;
  final String offerDetailsId;
  final String sellingPrice;
  final String type;
  final String cashback;
  final String createHash;
  final bool gst;
  final String gstName;
  final String gstNumber;

  CardDealDetailData({
    required this.id,
    required this.name,
    required this.visible,
    required this.timeStamp,
    required this.price,
    required this.actualPrice,
    required this.quantity,
    required this.currentQuantity,
    required this.cancelling,
    required this.commission,
    required this.color,
    required this.service,
    required this.addressId,
    required this.extraInstructions,
    required this.orderTime,
    required this.card,
    required this.links,
    this.link1,
    this.link2,
    this.link3,
    this.link4,
    this.link5,
    this.link6,
    required this.userId,
    required this.offerDetailsId,
    required this.sellingPrice,
    required this.type,
    required this.cashback,
    required this.createHash,
    required this.gst,
    required this.gstName,
    required this.gstNumber,
  });

  factory CardDealDetailData.fromJson(Map<String, dynamic> json) {
    return CardDealDetailData(
      id: json['id'].toString(),
      name: json['name'].toString(),
      visible: json['visible'].toString() == 'true',
      timeStamp: DateTime.parse(json['timeStamp'].toString()),
      price: json['price'].toString(),
      actualPrice: json['actualPrice'].toString(),
      quantity: json['quantity'].toString(),
      currentQuantity: json['currentQuantity'].toString(),
      cancelling: json['cancelling'].toString(),
      commission: json['commission'].toString(),
      color: json['color'].toString(),
      service: json['service'].toString(),
      addressId: json['addressId'].toString(),
      extraInstructions: json['extraInstructions'].toString(),
      orderTime: json['orderTime'].toString(),
      card: json['card'].toString(),
      links: json['links'].toString(),
      link1: json['link1']?.toString(),
      link2: json['link2']?.toString(),
      link3: json['link3']?.toString(),
      link4: json['link4']?.toString(),
      link5: json['link5']?.toString(),
      link6: json['link6']?.toString(),
      userId: json['userId'].toString(),
      offerDetailsId: json['offerDetailsId'].toString(),
      sellingPrice: json['sellingPrice'].toString(),
      type: json['type'].toString(),
      cashback: json['cashback'].toString(),
      createHash: json['createHash'].toString(),
      gst: json['gst'].toString() == 'true',
      gstName: json['gst_name'].toString(),
      gstNumber: json['gst_number'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'visible': visible,
      'timeStamp': timeStamp.toIso8601String(),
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
      'link1': link1,
      'link2': link2,
      'link3': link3,
      'link4': link4,
      'link5': link5,
      'link6': link6,
      'userId': userId,
      'offerDetailsId': offerDetailsId,
      'sellingPrice': sellingPrice,
      'type': type,
      'cashback': cashback,
      'createHash': createHash,
      'gst': gst,
      'gstName': gstName,
      'gstNumber': gstNumber,
    };
  }
}
