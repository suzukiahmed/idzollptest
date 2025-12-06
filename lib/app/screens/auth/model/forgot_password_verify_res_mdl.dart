import 'dart:convert';

class ForgotPasswordVerifyResMdl {
  final bool? success;
  final String? message;
  final ForgotPasswordVerifyData? data;

  ForgotPasswordVerifyResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory ForgotPasswordVerifyResMdl.fromRawJson(String str) =>
      ForgotPasswordVerifyResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ForgotPasswordVerifyResMdl.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordVerifyResMdl(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : ForgotPasswordVerifyData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class ForgotPasswordVerifyData {
  final String? email;
  final bool? verified;

  ForgotPasswordVerifyData({
    this.email,
    this.verified,
  });

  factory ForgotPasswordVerifyData.fromRawJson(String str) =>
      ForgotPasswordVerifyData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ForgotPasswordVerifyData.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordVerifyData(
        email: json["email"],
        verified: json["verified"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "verified": verified,
      };
}
