import 'dart:convert';

class RegisterResMdl {
  final bool? success;
  final String? message;
  final RegisterData? data;

  RegisterResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory RegisterResMdl.fromRawJson(String str) =>
      RegisterResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RegisterResMdl.fromJson(Map<String, dynamic> json) => RegisterResMdl(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null ? null : RegisterData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class RegisterData {
  final RegisterUser? user;
  final String? token;
  final String? accountType;

  RegisterData({
    this.user,
    this.token,
    this.accountType,
  });

  factory RegisterData.fromRawJson(String str) =>
      RegisterData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RegisterData.fromJson(Map<String, dynamic> json) => RegisterData(
        user: json["user"] == null ? null : RegisterUser.fromJson(json["user"]),
        token: json["token"],
        accountType: json["account_type"],
      );

  Map<String, dynamic> toJson() => {
        "user": user?.toJson(),
        "token": token,
        "account_type": accountType,
      };
}

class RegisterUser {
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? username;
  final String? phone;
  final String? accountType;
  final bool? buyer;
  final bool? dealer;
  final bool? admin;
  final int? userId;
  final String? updateTime;
  final String? regDate;
  final int? id;

  RegisterUser({
    this.firstName,
    this.lastName,
    this.email,
    this.username,
    this.phone,
    this.accountType,
    this.buyer,
    this.dealer,
    this.admin,
    this.userId,
    this.updateTime,
    this.regDate,
    this.id,
  });

  factory RegisterUser.fromRawJson(String str) =>
      RegisterUser.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RegisterUser.fromJson(Map<String, dynamic> json) => RegisterUser(
        firstName: json["firstName"],
        lastName: json["lastName"],
        email: json["email"],
        username: json["username"],
        phone: json["phone"],
        accountType: json["account_type"],
        buyer: json["buyer"],
        dealer: json["dealer"],
        admin: json["admin"],
        userId: json["userId"],
        updateTime: json["updateTime"],
        regDate: json["reg_date"],
        id: json["id"],
      );

  Map<String, dynamic> toJson() => {
        "firstName": firstName,
        "lastName": lastName,
        "email": email,
        "username": username,
        "phone": phone,
        "account_type": accountType,
        "buyer": buyer,
        "dealer": dealer,
        "admin": admin,
        "userId": userId,
        "updateTime": updateTime,
        "reg_date": regDate,
        "id": id,
      };
}
