import 'dart:convert';

class LoginResMdl {
  final bool? success;
  final String? message;
  final Data? data;

  LoginResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory LoginResMdl.fromRawJson(String str) =>
      LoginResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory LoginResMdl.fromJson(Map<String, dynamic> json) => LoginResMdl(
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
  final User? user;
  final String? token;
  final dynamic accountType;
  final bool? isAdmin;
  final bool? isDealer;
  final bool? isBuyer;

  Data({
    this.user,
    this.token,
    this.accountType,
    this.isAdmin,
    this.isDealer,
    this.isBuyer,
  });

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        user: json["user"] == null ? null : User.fromJson(json["user"]),
        token: json["token"],
        accountType: json["account_type"],
        isAdmin: json["is_admin"],
        isDealer: json["is_dealer"],
        isBuyer: json["is_buyer"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "token": token,
        "account_type": accountType,
        "is_admin": isAdmin,
        "is_dealer": isDealer,
        "is_buyer": isBuyer,
      };
}

class User {
  final int? id;
  final bool? tdsActive;
  final bool? tdsActivate;
  final String? phone;
  final DateTime? timeStamp;
  final int? totalEarningsFy;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? username;
  final DateTime? regDate;
  final int? totalEarnings;
  final int? userId;
  final bool? buyer;
  final bool? dealer;
  final bool? admin;
  final String? emailVerification;
  final DateTime? updateTime;
  final bool? tdsTaxed;
  final String? googleMail;
  final bool? allowDebug;
  final String? createHash;
  final String? userType;
  final String? usersAgent;
  final String? agentPermissions;
  final String? baOrderlink;
  final String? baOfdlink;
  final String? baInvoicelink;
  final int? bulkcallCredits;
  final String? buyerGstName;
  final String? buyerGstNumber;
  final String? buyerPan;
  final String? address;
  final String? stateOfSupply;

  User({
    this.id,
    this.tdsActive,
    this.tdsActivate,
    this.phone,
    this.timeStamp,
    this.totalEarningsFy,
    this.firstName,
    this.lastName,
    this.email,
    this.username,
    this.regDate,
    this.totalEarnings,
    this.userId,
    this.buyer,
    this.dealer,
    this.admin,
    this.emailVerification,
    this.updateTime,
    this.tdsTaxed,
    this.googleMail,
    this.allowDebug,
    this.createHash,
    this.userType,
    this.usersAgent,
    this.agentPermissions,
    this.baOrderlink,
    this.baOfdlink,
    this.baInvoicelink,
    this.bulkcallCredits,
    this.buyerGstName,
    this.buyerGstNumber,
    this.buyerPan,
    this.address,
    this.stateOfSupply,
  });

  factory User.fromRawJson(String str) => User.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json["id"],
        tdsActive: json["tdsActive"],
        tdsActivate: json["tdsActivate"],
        phone: json["phone"],
        timeStamp: json["timeStamp"] == null
            ? null
            : DateTime.parse(json["timeStamp"]),
        totalEarningsFy: json["totalEarningsFY"],
        firstName: json["firstName"],
        lastName: json["lastName"],
        email: json["email"],
        username: json["username"],
        regDate:
            json["reg_date"] == null ? null : DateTime.parse(json["reg_date"]),
        totalEarnings: json["totalEarnings"],
        userId: json["userId"],
        buyer: json["buyer"],
        dealer: json["dealer"],
        admin: json["admin"],
        emailVerification: json["emailVerification"],
        updateTime: json["updateTime"] == null
            ? null
            : DateTime.parse(json["updateTime"]),
        tdsTaxed: json["tdsTaxed"],
        googleMail: json["google_mail"],
        allowDebug: json["allowDebug"],
        createHash: json["create_hash"],
        userType: json["UserType"],
        usersAgent: json["UsersAgent"],
        agentPermissions: json["AgentPermissions"],
        baOrderlink: json["ba_orderlink"],
        baOfdlink: json["ba_ofdlink"],
        baInvoicelink: json["ba_invoicelink"],
        bulkcallCredits: json["bulkcall_credits"],
        buyerGstName: json["buyer_gst_name"],
        buyerGstNumber: json["buyer_gst_number"],
        buyerPan: json["buyer_pan"],
        address: json["address"],
        stateOfSupply: json["state_of_supply"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "tdsActive": tdsActive,
        "tdsActivate": tdsActivate,
        "phone": phone,
        "timeStamp": timeStamp?.toIso8601String(),
        "totalEarningsFY": totalEarningsFy,
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "username": username,
        "reg_date": regDate?.toIso8601String(),
        "totalEarnings": totalEarnings,
        "userId": userId,
        "buyer": buyer,
        "dealer": dealer,
        "admin": admin,
        "emailVerification": emailVerification,
        "updateTime": updateTime?.toIso8601String(),
        "tdsTaxed": tdsTaxed,
        "google_mail": googleMail,
        "allowDebug": allowDebug,
        "create_hash": createHash,
        "UserType": userType,
        "UsersAgent": usersAgent,
        "AgentPermissions": agentPermissions,
        "ba_orderlink": baOrderlink,
        "ba_ofdlink": baOfdlink,
        "ba_invoicelink": baInvoicelink,
        "bulkcall_credits": bulkcallCredits,
        "buyer_gst_name": buyerGstName,
        "buyer_gst_number": buyerGstNumber,
        "buyer_pan": buyerPan,
        "address": address,
        "state_of_supply": stateOfSupply,
      };
}
