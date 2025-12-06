import 'dart:convert';

class PaymentDetailsResMdl {
  final bool? success;
  final Data? data;

  PaymentDetailsResMdl({
    this.success,
    this.data,
  });

  factory PaymentDetailsResMdl.fromRawJson(String str) =>
      PaymentDetailsResMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PaymentDetailsResMdl.fromJson(Map<String, dynamic> json) =>
      PaymentDetailsResMdl(
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "data": data?.toJson(),
      };
}

class Data {
  final int? id;
  final int? userId;
  final String? panStatus;
  final DateTime? panDob;
  final String? panName;
  final String? pan;
  final String? accountNumber;
  final String? accountName;
  final String? ifsc;
  final DateTime? timeStamp;
  final bool? panOk;

  final PanVerificationDetails? panVerificationDetails;
  final String? adminRemarks;
  final String? createHash;

  Data({
    this.id,
    this.userId,
    this.panStatus,
    this.panDob,
    this.panName,
    this.pan,
    this.accountNumber,
    this.accountName,
    this.ifsc,
    this.timeStamp,
    this.panOk,
    this.panVerificationDetails,
    this.adminRemarks,
    this.createHash,
  });

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) {
    return Data(
      id: json["id"],
      userId: json["userId"],
      panStatus: json["panStatus"],
      panDob: json["panDob"] == null || json["panDob"] == ""
          ? null
          : DateTime.parse(json["panDob"]),
      panName: json["panName"] == "" ? null : json["panName"],
      pan: json["pan"] == "" ? null : json["pan"],
      accountNumber: json["accountNumber"] == "Not yet given."
          ? null
          : json["accountNumber"],
      accountName:
          json["accountName"] == "Not yet given." ? null : json["accountName"],
      ifsc: json["IFSC"] == "Not yet given." ? null : json["IFSC"],
      panOk: json["panOK"],
      panVerificationDetails: json["panVerificationDetails"] == null
          ? null
          : PanVerificationDetails.fromJson(
              json["panVerificationDetails"] is String
                  ? jsonDecode(json["panVerificationDetails"])
                  : json["panVerificationDetails"],
            ),
      adminRemarks: json["admin_remarks"],
      createHash: json["create_hash"],
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "userId": userId,
        "panStatus": panStatus,
        "panName": panName,
        "pan": pan,
        "accountNumber": accountNumber,
        "accountName": accountName,
        "IFSC": ifsc,
        "timeStamp": timeStamp?.toIso8601String(),
        "panOK": panOk,
        "panVerificationDetails": panVerificationDetails?.toJson(),
        "admin_remarks": adminRemarks,
        "create_hash": createHash,
      };
}

class PanVerificationDetails {
  final String? reqId;
  final String? areaCd;
  final String? dob;
  final String? fullName;
  final String? mobNo;
  final String? panNumber;

  PanVerificationDetails({
    this.reqId,
    this.areaCd,
    this.dob,
    this.fullName,
    this.mobNo,
    this.panNumber,
  });

  factory PanVerificationDetails.fromRawJson(String str) =>
      PanVerificationDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PanVerificationDetails.fromJson(Map<String, dynamic> json) =>
      PanVerificationDetails(
        reqId: json["reqId"],
        areaCd: json["areaCd"],
        dob: json["dob"],
        fullName: json["fullName"],
        mobNo: json["mobNo"],
        panNumber: json["panNumber"],
      );

  Map<String, dynamic> toJson() => {
        "reqId": reqId,
        "areaCd": areaCd,
        "dob": dob,
        "fullName": fullName,
        "mobNo": mobNo,
        "panNumber": panNumber,
      };
}
