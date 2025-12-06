class ThirdPartyBankVerificationResMdl {
  final ThirdPartyBankVerificationData? data;
  final int? statusCode;
  final String? message;
  final String? status;
  final int? requestId;

  ThirdPartyBankVerificationResMdl({
    this.data,
    this.statusCode,
    this.message,
    this.status,
    this.requestId,
  });

  factory ThirdPartyBankVerificationResMdl.fromJson(Map<String, dynamic> json) {
    return ThirdPartyBankVerificationResMdl(
      data: json['data'] != null
          ? ThirdPartyBankVerificationData.fromJson(json['data'])
          : null,
      statusCode: json['status_code'],
      message: json['message'],
      status: json['status'],
      requestId: json['request_id'],
    );
  }
}

class ThirdPartyBankVerificationData {
  final bool? accountExists;
  final String? upiId;
  final String? fullName;
  final String? txnRefId;
  final String? remarks;
  final Map<String, dynamic>? ifscDetails;

  ThirdPartyBankVerificationData({
    this.accountExists,
    this.upiId,
    this.fullName,
    this.txnRefId,
    this.remarks,
    this.ifscDetails,
  });

  factory ThirdPartyBankVerificationData.fromJson(Map<String, dynamic> json) {
    return ThirdPartyBankVerificationData(
      accountExists: json['account_exists'],
      upiId: json['upi_id'],
      fullName: json['full_name'],
      txnRefId: json['txn_ref_id'],
      remarks: json['remarks'],
      ifscDetails: json['ifsc_details'] != null
          ? Map<String, dynamic>.from(json['ifsc_details'])
          : null,
    );
  }
}
