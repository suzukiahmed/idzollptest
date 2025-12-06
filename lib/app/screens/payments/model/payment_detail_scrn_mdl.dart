import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/screens/payments/model/acc_details_update_otp_res_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/payment_details_res_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/send_otp_res.dart';
import 'package:idzo_lite/app/screens/payments/model/third_party_bank_verification_res_mdl.dart';

part 'payment_detail_scrn_mdl.freezed.dart';

enum PaymentScreenMode { view, edit, clickToAdd }

@freezed
class BankDetails with _$BankDetails {
  const factory BankDetails({
    String? accountNumber,
    String? ifsc,
    String? accountName,
    @Default(false) bool isUpdating,
  }) = _BankDetails;
}

@freezed
class PanDetails with _$PanDetails {
  const factory PanDetails({
    String? name,
    String? panNumber,
    DateTime? dateOfBirth,
  }) = _PanDetails;
}

@freezed
class PaymentDetailsData with _$PaymentDetailsData {
  const factory PaymentDetailsData({
    required BankDetails bankDetails,
    PanDetails? panDetails,
  }) = _PaymentDetailsData;

  factory PaymentDetailsData.initial() => const PaymentDetailsData(
        bankDetails: BankDetails(
          accountNumber: null,
          ifsc: null,
          isUpdating: false,
          accountName: null,
        ),
      );
}

@freezed
abstract class PaymentDetailScrnMdl with _$PaymentDetailScrnMdl {
  const factory PaymentDetailScrnMdl({
    required PaymentDetailsData paymentData,
    //account details card mode
    required PaymentScreenMode mode,
    //pan details card mode
    required PaymentScreenMode panCardMode,
    @Default(null) DateTime? panDob,
    @Default(false) bool isLoading,
    @Default(false) bool bankDetailsUpdating,
    @Default(false) bool panDetailsUpdating,
    @Default(false) bool panDetailsOtpUpdating,
    @Default(false) bool thirdPartyBankVerificationLoading,
    String? error,
    @Default("") String otpValue,
    @Default("") String accountOtpValue,
    @Default(false) bool otpSend,
    @Default(false) bool accountOtpSent,
    NetworkResponse<ThirdPartyBankVerificationResMdl>?
        thirdPartyBankVerificationResponse,
    NetworkResponse<PaymentDetailsResMdl>? paymentDetailResMdl,
    NetworkResponse<SendOtpRes>? sendOtpRes,
    NetworkResponse<AccDetailsUpdateOtpResMdl>? accountOtpRes,
    //if true success false failure null no action
    bool? quickPanVerifyResponse,
    @Default(false) bool quickPanVerifyLoading,
  }) = _PaymentDetailScrnMdl;
}

extension PaymentDetailScrnMdlExtension on PaymentDetailScrnMdl {
  static PaymentDetailScrnMdl initial() => PaymentDetailScrnMdl(
        paymentData: PaymentDetailsData.initial(),
        mode: PaymentScreenMode.view,
        panCardMode: PaymentScreenMode.view,
      );
}
