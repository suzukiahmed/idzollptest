import 'dart:convert';

class AccDetailsUpdateOtpResMdl {
  final bool? success;
  final String? message;
  final AccDetailsOtpData? data;

  AccDetailsUpdateOtpResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory AccDetailsUpdateOtpResMdl.fromRawJson(String str) =>
      AccDetailsUpdateOtpResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AccDetailsUpdateOtpResMdl.fromJson(Map<String, dynamic> json) =>
      AccDetailsUpdateOtpResMdl(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : AccDetailsOtpData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class AccDetailsOtpData {
  final String? email;
  final String? expiresIn;

  AccDetailsOtpData({
    this.email,
    this.expiresIn,
  });

  factory AccDetailsOtpData.fromRawJson(String str) =>
      AccDetailsOtpData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AccDetailsOtpData.fromJson(Map<String, dynamic> json) =>
      AccDetailsOtpData(
        email: json["email"],
        expiresIn: json["expires_in"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "expires_in": expiresIn,
      };
}
