import 'dart:convert';

class ForgotPasswordSendOtpResMdl {
  final bool? success;
  final String? message;
  final ForgotPasswordSendOtpData? data;

  ForgotPasswordSendOtpResMdl({
    this.success,
    this.message,
    this.data,
  });

  factory ForgotPasswordSendOtpResMdl.fromRawJson(String str) =>
      ForgotPasswordSendOtpResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ForgotPasswordSendOtpResMdl.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordSendOtpResMdl(
        success: json["success"],
        message: json["message"],
        data: json["data"] == null
            ? null
            : ForgotPasswordSendOtpData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "data": data?.toJson(),
      };
}

class ForgotPasswordSendOtpData {
  final String? email;
  final String? expiresIn;

  ForgotPasswordSendOtpData({
    this.email,
    this.expiresIn,
  });

  factory ForgotPasswordSendOtpData.fromRawJson(String str) =>
      ForgotPasswordSendOtpData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ForgotPasswordSendOtpData.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordSendOtpData(
        email: json["email"],
        expiresIn: json["expires_in"],
      );

  Map<String, dynamic> toJson() => {
        "email": email,
        "expires_in": expiresIn,
      };
}
