import 'dart:convert';

class SendOtpRes {
  final bool? success;
  final String? message;
  final Data? data;

  SendOtpRes({
    this.success,
    this.message,
    this.data,
  });

  factory SendOtpRes.fromRawJson(String str) =>
      SendOtpRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SendOtpRes.fromJson(Map<String, dynamic> json) => SendOtpRes(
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
  final String? pan;
  final String? panName;
  final String? panStatus;
  final String? verificationId;
  final String? nextStep;

  Data({
    this.pan,
    this.panName,
    this.panStatus,
    this.verificationId,
    this.nextStep,
  });

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        pan: json["pan"],
        panName: json["panName"],
        panStatus: json["panStatus"],
        verificationId: json["verification_id"],
        nextStep: json["next_step"],
      );

  Map<String, dynamic> toJson() => {
        "pan": pan,
        "panName": panName,
        "panStatus": panStatus,
        "verification_id": verificationId,
        "next_step": nextStep,
      };
}
