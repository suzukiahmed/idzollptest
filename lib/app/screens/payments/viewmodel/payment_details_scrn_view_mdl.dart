import 'dart:convert';
import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/helpers/format_date_time.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/acc_details_update_otp_res_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/payment_detail_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/payment_details_res_mdl.dart';
import 'package:idzo_lite/app/screens/payments/model/send_otp_res.dart';
import 'package:idzo_lite/app/screens/payments/model/third_party_bank_verification_res_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'payment_details_scrn_view_mdl.g.dart';

@riverpod
class PaymentDetailsScrnViewMdl extends _$PaymentDetailsScrnViewMdl {
  @override
  PaymentDetailScrnMdl build() {
    return PaymentDetailScrnMdlExtension.initial();
  }

  void updatePanDob(DateTime? dob) {
    state = state.copyWith(panDob: dob);
  }

  void clearPanDetails() {
    state = state.copyWith(
      panDob: null,
      paymentData: state.paymentData.copyWith(
        panDetails: const PanDetails(
          name: null,
          panNumber: null,
          dateOfBirth: null,
        ),
      ),
    );
  }

  void addPanDetails() {
    state = state.copyWith(
      panCardMode: PaymentScreenMode.view,
    );
  }

  void addBankDetails() {
    state = state.copyWith(
      mode: PaymentScreenMode.view,
    );
  }

  void verifyPanOtp(BuildContext context, String otp) async {
    // api/user/verify-pan-otp
    state = state.copyWith(isLoading: true);
    await ApiService.post(
      successStatus: 200,
      endpoint: 'api/user/verify-pan-otp',
      fromJson: (val) => val,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      body: {
        "otp": otp,
        "verification_id": state.sendOtpRes!.data!.data!.verificationId
      },
    ).then(
      (value) {
        state = state.copyWith(isLoading: false);
        if (value.isSuccessful) {
          state = state.copyWith(
            otpSend: false,
            sendOtpRes: null,
          );
          snackbar(
            context,
            "Pan verification completed",
            snackType: SnackbarType.success,
          );
          fetchPaymentDetails(forceRefresh: true);
        } else {
          snackbar(context, value.message);
        }
      },
    );
  }

  void sendPanOtp(
    BuildContext context,
  ) async {
    state = state.copyWith(isLoading: true);
    await ApiService.post(
      successStatus: 200,
      endpoint: 'api/user/setup-pan-verification',
      fromJson: SendOtpRes.fromJson,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      body: {
        "pan": state.paymentDetailResMdl!.data!.data!.pan,
        "panName": state.paymentDetailResMdl!.data!.data!.panName,
        "panDob": formatDate(
            date: state.paymentDetailResMdl!.data!.data!.panDob.toString(),
            format: 'yyyy-MM-dd')
      },
    ).then((val) {
      state = state.copyWith(isLoading: false, sendOtpRes: val);
      if (val.isSuccessful) {
        state = state.copyWith(
          otpSend: true,
        );
      } else {
        snackbar(context, val.message, snackType: SnackbarType.error);
      }
    });
  }

  void fetchPaymentDetails({
    bool forceRefresh = false,
    Function()? onSuccess,
  }) async {
    if (forceRefresh == true) {
      state = state.copyWith(paymentDetailResMdl: null);
    }
    state = state.copyWith(
      paymentDetailResMdl: await ApiService.get(
        endpoint: 'api/user/my-payment',
        headers: {
          'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
        },
        fromJson: PaymentDetailsResMdl.fromJson,
      ),
    );
    if (state.paymentDetailResMdl!.isSuccessful) {
      log("Account Number from API: ${state.paymentDetailResMdl!.data?.data?.accountNumber.toString() == 'null'}");
      state = state.copyWith(
        panDob: state.paymentDetailResMdl!.data?.data?.panDob,
        mode: state.paymentDetailResMdl!.data?.data?.accountNumber.toString() ==
                    'null' ||
                state.paymentDetailResMdl!.data?.data?.accountNumber == ""
            ? PaymentScreenMode.clickToAdd
            : PaymentScreenMode.view,
        panCardMode: state.paymentDetailResMdl!.data?.data?.pan == null ||
                state.paymentDetailResMdl!.data?.data?.pan == ""
            ? PaymentScreenMode.clickToAdd
            : PaymentScreenMode.view,
        paymentData: PaymentDetailsData(
            bankDetails: BankDetails(
              accountName: state.paymentDetailResMdl!.data?.data?.accountName,
              accountNumber:
                  state.paymentDetailResMdl!.data?.data?.accountNumber,
              ifsc: state.paymentDetailResMdl!.data?.data?.ifsc,
            ),
            panDetails: PanDetails(
              name: state.paymentDetailResMdl!.data?.data?.panName,
              panNumber: state.paymentDetailResMdl!.data?.data?.pan,
              dateOfBirth: state.paymentDetailResMdl!.data?.data?.panDob,
            )),
      );
    }
    if (!state.paymentDetailResMdl!.isSuccessful) {
      state = state.copyWith(
        error: state.paymentDetailResMdl!.message,
      );
    }
  }

  void toggleMode() {
    if (state.mode == PaymentScreenMode.view) {
      state = state.copyWith(mode: PaymentScreenMode.edit);
    } else {
      state = state.copyWith(mode: PaymentScreenMode.view);
    }
  }

  // Send OTP for account details update
  void sendAccountOtp(BuildContext context) async {
    state = state.copyWith(isLoading: true);
    await ApiService.post(
      successStatus: 200,
      endpoint: 'api/user/send-otp',
      fromJson: AccDetailsUpdateOtpResMdl.fromJson,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      body: {},
    ).then((val) {
      state = state.copyWith(isLoading: false, accountOtpRes: val);
      if (val.isSuccessful) {
        state = state.copyWith(accountOtpSent: true);
        snackbar(
          context,
          val.data?.message != null
              ? val.data!.message.toString()
              : "OTP sent successfully",
          snackType: SnackbarType.success,
        );
      } else {
        snackbar(
          context,
          val.message,
          snackType: SnackbarType.error,
        );
      }
    });
  }

  // Verify OTP for account details update
  void verifyAccountOtp(
    BuildContext context, {
    required String otp,
    required String accountNumber,
    required String ifsc,
    required String accountName,
  }) async {
    state = state.copyWith(bankDetailsUpdating: true);
    await ApiService.post(
      successStatus: 200,
      endpoint: 'api/user/verify-otp',
      fromJson: (val) => val,
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      body: {
        "otp": otp,
      },
    ).then((value) async {
      if (value.isSuccessful) {
        // OTP verified successfully, now update the bank details
        await _updateBankDetailsAfterOtpVerification(
          context,
          accountNumber: accountNumber,
          ifsc: ifsc,
          accountName: accountName,
        );
      } else {
        state = state.copyWith(bankDetailsUpdating: false);
        snackbar(
          context,
          value.message,
          snackType: SnackbarType.error,
        );
      }
    });
  }

  // Internal method to update bank details after OTP verification
  Future<void> _updateBankDetailsAfterOtpVerification(
    BuildContext context, {
    required String accountNumber,
    required String ifsc,
    required String accountName,
  }) async {
    var response = await ApiService.put(
      successStatus: 200,
      endpoint: 'api/user/my-payment',
      queryParameters: {
        'accountNumber': accountNumber,
        'IFSC': ifsc,
        'accountName': accountName,
      },
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      fromJson: (val) => json,
    );

    state = state.copyWith(
      bankDetailsUpdating: false,
      accountOtpSent: false,
      accountOtpValue: "",
      accountOtpRes: null,
    );

    if (response.isSuccessful) {
      state = state.copyWith(mode: PaymentScreenMode.view);
      snackbar(
        context,
        "Bank details updated successfully",
        snackType: SnackbarType.success,
      );
      fetchPaymentDetails(
        forceRefresh: true,
      );
    } else {
      log("Failed to update bank details: ${response.message}");
      snackbar(
        context,
        "Failed to update bank details: ${response.message}",
        snackType: SnackbarType.error,
      );
    }
  }

  void updateBankDetails(
    BuildContext context, {
    required String accountNumber,
    required String ifsc,
    required String accountName,
    Function()? onSuccess,
  }) async {
    state = state.copyWith(bankDetailsUpdating: true);
    var response = await ApiService.put(
      successStatus: 200,
      endpoint: 'api/user/my-payment',
      queryParameters: {
        'accountNumber': accountNumber,
        'IFSC': ifsc,
        'accountName': accountName,
      },
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      fromJson: (val) => json,
    );

    state = state.copyWith(bankDetailsUpdating: false);
    if (response.isSuccessful) {
      state = state.copyWith(mode: PaymentScreenMode.view);
      snackbar(
        context,
        "Bank details added successfully",
        snackType: SnackbarType.success,
      );
      fetchPaymentDetails(
        forceRefresh: true,
      );
    } else {
      log("Failed to update bank details: ${response.message}");
      snackbar(
        context,
        "Failed to update bank details: ${response.message}",
        snackType: SnackbarType.error,
      );
    }
    // final updatedBankDetails = BankDetails(
    //   accountNumber: accountNumber,
    //   ifsc: ifsc,
    //   accountName: accountName,
    // );

    // final updatedPaymentData = state.paymentData.copyWith(
    //   bankDetails: updatedBankDetails,
    // );

    // state = state.copyWith(
    //   paymentData: updatedPaymentData,
    //   mode: PaymentScreenMode.view,
    // );
  }

  void updateOtpValue(String value) {
    state = state.copyWith(otpValue: value);
  }

  void updateAccountOtpValue(String value) {
    state = state.copyWith(accountOtpValue: value);
  }

  void savePanDetails({
    required String name,
    required String panNumber,
    required Function() onSuccess,
  }) async {
    state = state.copyWith(panDetailsUpdating: true);

    var response = await ApiService.put(
      endpoint: 'api/user/my-payment',
      queryParameters: {
        'panName': name,
        'pan': panNumber,
        'panDob': formatDate(
          date: state.panDob.toString(),
          format: 'yyyy-MM-dd',
        ),
      },
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
      fromJson: (val) => json,
    );
    state = state.copyWith(panDetailsUpdating: false);
    if (response.isSuccessful) {
      fetchPaymentDetails(forceRefresh: true);
      onSuccess();
    }

    // Here you would typically make an API call to save the data
  }

  void requestOtp() {
    // API call to request OTP
    // For now just set a loading state briefly
    state = state.copyWith(isLoading: true);

    // Simulate API call
    // Future.delayed(const Duration(seconds: 1), () {
    // if (mounted) {
    state = state.copyWith(isLoading: false);
    // }
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  Future<NetworkResponse<ThirdPartyBankVerificationResMdl>>
      _getBankVerificationResponse({
    required String accountNumber,
    required String ifsc,
  }) async {
    try {
      setLoading(true);
      var headers = {'Content-Type': 'application/json'};
      var data = json.encode({
        "key": "28f03bf5-fb8a-41f3-bdec-7d698ef166b7",
        "id_number": accountNumber,
        "ifsc": ifsc
      });
      var dio = Dio();
      var response = await dio.request(
        'https://api.quickekyc.com/api/v1/bank-verification/pd',
        options: Options(
          method: 'POST',
          headers: headers,
        ),
        data: data,
      );
      if (response.statusCode == 200) {
        // Handle success, parse response if needed
        log('Third-party verification successful: ${response.data}');
        return NetworkResponse<ThirdPartyBankVerificationResMdl>(
          true,
          ThirdPartyBankVerificationResMdl.fromJson(response.data),
          message: 'Success',
        );
        // You can update state here if needed
      } else {
        return NetworkResponse<ThirdPartyBankVerificationResMdl>(
          false,
          null,
          message: 'Verification failed: ${response.statusMessage}',
        );
      }
    } catch (e) {
      log('Error during third-party verification: $e');
      return NetworkResponse<ThirdPartyBankVerificationResMdl>(
        false,
        null,
        message: 'An error occurred: $e',
      );
    } finally {
      setLoading(false);
    }
  }

  void verifyBankDetails({
    required BuildContext context,
    required String accountNumber,
    required String ifsc,
    required String accountName,
    required Function() onSuccess,
  }) async {
    state = state.copyWith(
      thirdPartyBankVerificationLoading: true,
    );
    await _getBankVerificationResponse(accountNumber: accountNumber, ifsc: ifsc)
        .then(
      (response) {
        state = state.copyWith(
          thirdPartyBankVerificationLoading: false,
        );
        state = state.copyWith(
          thirdPartyBankVerificationResponse: response,
        );
        if (response.isSuccessful && response.data != null) {
          onSuccess();
        } else {
          log("Bank verification failed: ${response.message}");
          // snackbar(
          //   context,
          //   response.message,
          //   snackType: SnackbarType.error,
          // );
        }
      },
    );
  }

  void quickPanVerify(
    BuildContext context, {
    required String panNumber,
  }) async {
    state = state.copyWith(quickPanVerifyLoading: true);
    await ApiService.post(
      endpoint: "api/user/pan/quick_pan_verify",
      successStatus: 200,
      fromJson: (json) => json,
      body: {
        "pan_number": panNumber,
      },
      headers: {
        'Authorization': 'Bearer ${ref.watch(userViewMdlProvider).token}',
      },
    ).then(
      (value) {
        state = state.copyWith(quickPanVerifyLoading: false);

        if (value.isSuccessful) {
          if (value.data!['data']['api_response']['status_code'] == 200) {
            state = state.copyWith(quickPanVerifyResponse: true);
            fetchPaymentDetails(forceRefresh: true);
          } else {
            state = state.copyWith(quickPanVerifyResponse: false);
          }
        } else {
          snackbar(
            context,
            "Pan verification failed Please Retry",
            snackType: SnackbarType.error,
          );
        }
      },
    );
  }
}
