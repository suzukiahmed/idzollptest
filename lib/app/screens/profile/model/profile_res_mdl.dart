class ProfileResMdl {
  final int id;
  final bool tdsActive;
  final bool tdsActivate;
  final String phone;
  final String timeStamp;
  final int totalEarningsFY;
  final String firstName;
  final String lastName;
  final String email;
  final String username;
  final int totalEarnings;
  final int userId;
  final bool buyer;
  final bool dealer;
  final bool admin;
  final String emailOTP;
  final String emailVerification;
  final String updateTime;
  final bool tdsTaxed;
  final String googleMail;
  final bool allowDebug;
  final String createHash;
  final String userType;
  final String usersAgent;

  final String baOrderLink;
  final String baOfdLink;
  final String baInvoiceLink;
  final String bulkCallCredits;
  final String buyerGstName;
  final String buyerGstNumber;
  final String buyerPan;
  final String address;
  final String? stateOfSupply;

  ProfileResMdl({
    required this.id,
    required this.tdsActive,
    required this.tdsActivate,
    required this.phone,
    required this.timeStamp,
    required this.totalEarningsFY,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.username,
    required this.totalEarnings,
    required this.userId,
    required this.buyer,
    required this.dealer,
    required this.admin,
    required this.emailOTP,
    required this.emailVerification,
    required this.updateTime,
    required this.tdsTaxed,
    required this.googleMail,
    required this.allowDebug,
    required this.createHash,
    required this.userType,
    required this.usersAgent,
    required this.baOrderLink,
    required this.baOfdLink,
    required this.baInvoiceLink,
    required this.bulkCallCredits,
    required this.buyerGstName,
    required this.buyerGstNumber,
    required this.buyerPan,
    required this.address,
    this.stateOfSupply,
  });

  factory ProfileResMdl.fromJson(Map<String, dynamic> json) {
    return ProfileResMdl(
      id: json['id'],
      tdsActive: json['tdsActive'] == 'true',
      tdsActivate: json['tdsActivate'] == 'true',
      phone: json['phone'],
      timeStamp: json['timeStamp'],
      totalEarningsFY: json['totalEarningsFY'],
      firstName: json['firstName'],
      lastName: json['lastName'],
      email: json['email'],
      username: json['username'],
      totalEarnings: json['totalEarnings'],
      userId: json['userId'],
      buyer: json['buyer'] == 'true',
      dealer: json['dealer'] == 'true',
      admin: json['admin'] == 'true',
      emailOTP: json['emailOTP'],
      emailVerification: json['emailVerification'],
      updateTime: json['updateTime'],
      tdsTaxed: json['tdsTaxed'] == 'true',
      googleMail: json['google_mail'],
      allowDebug: json['allowDebug'] == 'true',
      createHash: json['create_hash'],
      userType: json['UserType'],
      usersAgent: json['UsersAgent'],
      baOrderLink: json['ba_orderlink'],
      baOfdLink: json['ba_ofdlink'],
      baInvoiceLink: json['ba_invoicelink'],
      bulkCallCredits: json['bulkcall_credits'].toString(),
      buyerGstName: json['buyer_gst_name'],
      buyerGstNumber: json['buyer_gst_number'],
      buyerPan: json['buyer_pan'],
      address: json['address'],
      stateOfSupply: json['state_of_supply'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tdsActive': tdsActive,
      'tdsActivate': tdsActivate,
      'phone': phone,
      'timeStamp': timeStamp,
      'totalEarningsFY': totalEarningsFY,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'username': username,
      'totalEarnings': totalEarnings,
      'userId': userId,
      'buyer': buyer,
      'dealer': dealer,
      'admin': admin,
      'emailOTP': emailOTP,
      'emailVerification': emailVerification,
      'updateTime': updateTime,
      'tdsTaxed': tdsTaxed,
      'google_mail': googleMail,
      'allowDebug': allowDebug,
      'create_hash': createHash,
      'UserType': userType,
      'UsersAgent': usersAgent,
      'ba_orderlink': baOrderLink,
      'ba_ofdlink': baOfdLink,
      'ba_invoicelink': baInvoiceLink,
      'bulkcall_credits': bulkCallCredits,
      'buyer_gst_name': buyerGstName,
      'buyer_gst_number': buyerGstNumber,
      'buyer_pan': buyerPan,
      'address': address,
      'state_of_supply': stateOfSupply,
    };
  }
}
