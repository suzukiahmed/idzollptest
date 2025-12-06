import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_small_elevated_button.dart';

import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/payments/model/payment_detail_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/payments/viewmodel/payment_details_scrn_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/helpers/launch_url.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_selectable_text.dart';
import 'package:idzo_lite/app/core/utils/widgets/expansion_tile.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_container.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_textform_field.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/shared/framework/framework.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({super.key});

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  // Controllers for bank details form
  late TextEditingController accountNumberController;
  late TextEditingController ifscController;
  late TextEditingController accountNameController;
  late TextEditingController otpController;

  // Controllers for PAN details form
  late TextEditingController nameController;

  late TextEditingController panNumberController;

  // Form key for PAN form
  final panFormKey = GlobalKey<FormState>();
  final accountFormKey = GlobalKey<FormState>();

  // Key for PAN "Click to add" button to scroll to
  final GlobalKey panClickToAddKey = GlobalKey();

  // Highlight state for PAN click to add button
  bool _highlightPanClickToAdd = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers
    accountNumberController = TextEditingController();
    ifscController = TextEditingController();
    accountNameController = TextEditingController();
    otpController = TextEditingController();
    nameController = TextEditingController();
    panNumberController = TextEditingController();
    final read = ref.read(paymentDetailsScrnViewMdlProvider.notifier);
    read.fetchPaymentDetails(
      onSuccess: () {
        _updateControllersWithState(
            ref.read(paymentDetailsScrnViewMdlProvider));
      },
    );
  }

  @override
  void dispose() {
    // Dispose controllers
    accountNumberController.dispose();
    ifscController.dispose();
    accountNameController.dispose();
    otpController.dispose();
    nameController.dispose();
    panNumberController.dispose();
    super.dispose();
  }

  void _updateControllersWithState(PaymentDetailScrnMdl state) {
    final bankDetails = state.paymentData.bankDetails;

    // Only update if controllers are empty or values have changed
    if (accountNumberController.text != (bankDetails.accountNumber ?? '')) {
      accountNumberController.text = bankDetails.accountNumber ?? '';
    }
    if (ifscController.text != (bankDetails.ifsc ?? '')) {
      ifscController.text = bankDetails.ifsc ?? '';
    }
    if (accountNameController.text != (bankDetails.accountName ?? '')) {
      accountNameController.text = bankDetails.accountName ?? '';
    }
    if (otpController.text != state.otpValue) {
      otpController.text = state.otpValue;
    }
  }

  void _updatePanControllersWithState(PaymentDetailScrnMdl state) {
    final panDetails = state.paymentData.panDetails;

    // Only update if controllers are empty or values have changed
    if (nameController.text != (panDetails?.name ?? '')) {
      nameController.text = panDetails?.name ?? '';
    }
    if (panNumberController.text != (panDetails?.panNumber ?? '')) {
      panNumberController.text = panDetails?.panNumber ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(paymentDetailsScrnViewMdlProvider);

    // Update controllers with current state values

    return FrameworkLayout(
      appbarTitle: 'Payments, PAN & TDS',
      onRefresh: () {
        final read = ref.read(paymentDetailsScrnViewMdlProvider.notifier);
        return read.fetchPaymentDetails(
          onSuccess: () {
            _updateControllersWithState(
                ref.read(paymentDetailsScrnViewMdlProvider));
          },
        );
      },
      apiData: watch.paymentDetailResMdl,
      body: (s, p) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildPanDetailsCard(context, watch),
              const SizedBox(height: 16),
              (watch.mode == PaymentScreenMode.view &&
                      (watch.paymentData.bankDetails.accountName != null ||
                          watch.paymentData.bankDetails.accountName != "")
                  ? _buildViewBankDetailsCard(context, watch)
                  : _buildEditBankDetailsCard(context, watch)),
              const SizedBox(height: 32),
              _buildWhatsappContact(),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: expansionTile(
                  "TDS FAQs",
                  tdsFaqWidget(),
                  Icons.question_answer,
                  false,
                  Colors.white,
                  iconColor: AppColors.dark75,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.blackText,
                  ),
                ),
              ),
              const Gap(100)
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildViewBankDetailsCard(
      BuildContext context, PaymentDetailScrnMdl state) {
    final bankDetails = state.paymentData.bankDetails;

    return BuildContainer(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const BuildTextWidget(
                  'Bank Details',
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: AppColors.dark75,
                  textAlign: TextAlign.start,
                ),
                BuildTextWidget(
                  'We will pay you here',
                  fontSize: 14,
                  color: Colors.grey[600]!,
                  textAlign: TextAlign.start,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (ref.watch(paymentDetailsScrnViewMdlProvider).mode ==
                PaymentScreenMode.clickToAdd)
              _buildClickToAddButton('Bank details')
            else
              Column(
                children: [
                  _buildDetailRow(
                    'Account Name',
                    bankDetails.accountName ?? '',
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                      'Account Number', bankDetails.accountNumber ?? ''),
                  const SizedBox(height: 12),
                  _buildDetailRow('IFSC', bankDetails.ifsc ?? ''),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: CustomElevatedButton(
                      text: 'Edit',
                      onPressed: () {
                        _updateControllersWithState(
                            ref.read(paymentDetailsScrnViewMdlProvider));
                        ref
                            .read(paymentDetailsScrnViewMdlProvider.notifier)
                            .toggleMode();
                      },
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BuildTextWidget(
          '$label:',
          fontSize: 14,
          color: AppColors.dark75,
          textAlign: TextAlign.start,
        ),
        BuildTextWidget(
          value,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.dark75,
          textAlign: TextAlign.start,
        ),
      ],
    );
  }

  Widget _buildEditBankDetailsCard(
      BuildContext context, PaymentDetailScrnMdl state) {
    final viewModel = ref.read(paymentDetailsScrnViewMdlProvider.notifier);
    final bankDetails = state.paymentData.bankDetails;
    final isUpdatingExistingAccount =
        bankDetails.accountNumber != null && bankDetails.accountNumber != "";

    return BuildContainer(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: accountFormKey,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const BuildTextWidget(
                    'Bank Details',
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.dark75,
                    textAlign: TextAlign.start,
                  ),
                  BuildTextWidget(
                    'We will pay you here',
                    fontSize: 14,
                    color: Colors.grey[600]!,
                    textAlign: TextAlign.start,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (ref.watch(paymentDetailsScrnViewMdlProvider).mode ==
                  PaymentScreenMode.clickToAdd)
                _buildClickToAddButton('Bank details')
              else
                Column(
                  children: [
                    // _buildDetailRow(
                    //   "Account Name",
                    //   state.paymentData.panDetails!.name.toString(),
                    // ),
                    BuildTextWidget(
                      "Account Name will be auto filled from PAN details",
                      fontSize: 12,
                      color: AppColors.dark50,
                    ),
                    const Gap(12),
                    BuildTextFormField(
                      controller: accountNumberController,
                      hintText: 'Enter account number',
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "Account number cannot be empty";
                        }
                        return null;
                      },
                      labelText: 'Account Number',
                      onChanged: (value) {},
                      width: double.infinity,
                    ),
                    const SizedBox(height: 12),
                    BuildTextFormField(
                      controller: ifscController,
                      hintText: 'Enter IFSC code',
                      labelText: 'IFSC Code',
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return "IFSC code cannot be empty";
                        }
                        if (val.length > 11) {
                          return "IFSC code cannot be more than 11 characters";
                        }
                        return null;
                      },
                      onChanged: (value) {},
                      width: double.infinity,
                    ),
                    // const SizedBox(height: 12),
                    // BuildTextFormField(
                    //   controller: accountNameController,
                    //   hintText: 'Enter account name',
                    //   labelText: 'Account Name',
                    //   onChanged: (value) {},
                    //   validator: (val) {
                    //     if (val == null || val.isEmpty) {
                    //       return "Account name cannot be empty";
                    //     }
                    //     return null;
                    //   },
                    //   width: double.infinity,
                    // ),
                    if (state.thirdPartyBankVerificationResponse != null &&
                        state.thirdPartyBankVerificationResponse?.data?.data
                                ?.accountExists ==
                            true &&
                        state.thirdPartyBankVerificationResponse?.data?.data
                                ?.fullName
                                ?.replaceFirst("Master ", "")
                                .toLowerCase()
                                .trim() !=
                            ref
                                .watch(paymentDetailsScrnViewMdlProvider)
                                .paymentData
                                .panDetails!
                                .name
                                .toString()
                                .toLowerCase()
                                .trim())
                      Column(
                        children: [
                          const Gap(12),
                          BuildTextWidget(
                            "ACCOUNT NAME MISSMATCH DETECTED\nReal Account Name = ${state.thirdPartyBankVerificationResponse?.data?.data?.fullName?.replaceFirst("Master ", "")}",
                            fontSize: 12,
                            maxLines: 12,
                            color: AppColors.red80,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),
                    // Show OTP field only when updating existing account details

                    if (isUpdatingExistingAccount) const SizedBox(height: 16),
                    if (state.thirdPartyBankVerificationResponse != null &&
                        state.thirdPartyBankVerificationResponse?.data?.data
                                ?.accountExists ==
                            false)
                      Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.08),
                          border: Border.all(color: Colors.redAccent, width: 1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.error_outline,
                                color: Colors.redAccent, size: 22),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BuildTextWidget(
                                    "The account details you have entered are incorrect.",
                                    color: Colors.redAccent,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                  Gap(4),
                                  BuildTextWidget(
                                    "Please double-check your account number and IFSC code.",
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                    Align(
                      alignment: Alignment.centerRight,
                      child: CustomElevatedButton(
                        isLoading: state.thirdPartyBankVerificationLoading,
                        text: 'Verify',
                        onPressed: () {
                          if (state.paymentData.panDetails?.name == null) {
                            snackbar(context,
                                "PAN details are required before verifying bank details.",
                                snackType: SnackbarType.info);

                            // Highlight PAN click-to-add button and scroll to it
                            setState(() {
                              _highlightPanClickToAdd = true;
                            });

                            // Remove highlight after 1.5 seconds
                            Future.delayed(const Duration(milliseconds: 1500),
                                () {
                              if (mounted) {
                                setState(() {
                                  _highlightPanClickToAdd = false;
                                });
                              }
                            });

                            return;
                          }

                          if (accountFormKey.currentState?.validate() == true) {
                            if (isUpdatingExistingAccount) {
                              // For updating existing account, verify OTP first
                              viewModel.verifyBankDetails(
                                  context: context,
                                  accountNumber: accountNumberController.text,
                                  ifsc: ifscController.text,
                                  accountName: ref
                                          .watch(
                                              paymentDetailsScrnViewMdlProvider)
                                          .paymentData
                                          .panDetails!
                                          .name ??
                                      "",
                                  onSuccess: () {
                                    if (state.thirdPartyBankVerificationResponse
                                            ?.data?.data?.accountExists ==
                                        true) {
                                      if (state
                                              .thirdPartyBankVerificationResponse
                                              ?.data
                                              ?.data
                                              ?.fullName
                                              ?.replaceFirst("Master ", "")
                                              .toLowerCase()
                                              .trim() !=
                                          ref
                                              .watch(
                                                  paymentDetailsScrnViewMdlProvider)
                                              .paymentData
                                              .panDetails!
                                              .name
                                              .toString()
                                              .toLowerCase()
                                              .trim()) {
                                        snackbar(
                                          context,
                                          "The account name does not match our records. Please ensure that the account name is correct.And Update the account name field accordingly before proceeding.",
                                          snackType: SnackbarType.error,
                                        );
                                      } else {
                                        snackbar(
                                          context,
                                          "Your Account details have been successfully verified.",
                                          snackType: SnackbarType.success,
                                        );
                                      }
                                    } else {
                                      snackbar(
                                        context,
                                        "The account details you have entered are incorrect. Please double-check your account number and IFSC code.",
                                        snackType: SnackbarType.error,
                                      );
                                    }
                                  });
                            } else {
                              // For first time setup, no OTP required
                              viewModel.updateBankDetails(
                                context,
                                accountNumber: accountNumberController.text,
                                ifsc: ifscController.text,
                                accountName: ref
                                        .watch(
                                            paymentDetailsScrnViewMdlProvider)
                                        .paymentData
                                        .panDetails!
                                        .name ??
                                    "",
                              );
                            }
                          }
                        },
                      ),
                    ),
                    if (isUpdatingExistingAccount &&
                        state.thirdPartyBankVerificationResponse != null)
                      Row(
                        children: [
                          Expanded(
                            child: BuildTextFormField(
                              controller: otpController,
                              hintText: '',
                              labelText: 'OTP',
                              keyboardType: TextInputType.number,
                              validator: state.accountOtpSent
                                  ? (val) {
                                      if (val == null || val.isEmpty) {
                                        return "OTP cannot be empty";
                                      }
                                      return null;
                                    }
                                  : null,
                              onChanged: (value) {
                                viewModel.updateAccountOtpValue(value);
                              },
                              width: double.infinity,
                            ),
                          ),
                          const SizedBox(width: 12),
                          CustomElevatedButton(
                            text: 'Get OTP',
                            onPressed: () {
                              viewModel.sendAccountOtp(context);
                            },
                            isLoading: state.isLoading,
                          ),
                        ],
                      ),
                    if (state.thirdPartyBankVerificationResponse != null &&
                            state.thirdPartyBankVerificationResponse?.data?.data
                                    ?.accountExists ==
                                true ||
                        state.thirdPartyBankVerificationResponse
                                ?.isSuccessful ==
                            false)
                      Align(
                        alignment: Alignment.centerRight,
                        child: CustomElevatedButton(
                          isLoading: state.bankDetailsUpdating,
                          text: isUpdatingExistingAccount ? 'Update' : 'Save',
                          onPressed: () {
                            if (accountFormKey.currentState?.validate() ==
                                true) {
                              if (isUpdatingExistingAccount) {
                                // For updating existing account, verify OTP first
                                if (!state.accountOtpSent) {
                                  snackbar(
                                    context,
                                    "Please verify your details, then request OTP to update your bank details",
                                    snackType: SnackbarType.error,
                                  );
                                  return;
                                }
                                if (state.accountOtpValue.isEmpty) {
                                  snackbar(
                                    context,
                                    "Please enter OTP",
                                    snackType: SnackbarType.error,
                                  );
                                  return;
                                }
                                viewModel.verifyAccountOtp(
                                  context,
                                  otp: state.accountOtpValue,
                                  accountNumber: accountNumberController.text,
                                  ifsc: ifscController.text,
                                  accountName: ref
                                          .watch(
                                              paymentDetailsScrnViewMdlProvider)
                                          .paymentData
                                          .panDetails!
                                          .name ??
                                      "",
                                );
                              } else {
                                // For first time setup, no OTP required
                                viewModel.updateBankDetails(
                                  context,
                                  accountNumber: accountNumberController.text,
                                  ifsc: ifscController.text,
                                  accountName: ref
                                          .watch(
                                              paymentDetailsScrnViewMdlProvider)
                                          .paymentData
                                          .panDetails!
                                          .name ??
                                      "",
                                );
                              }
                            }
                          },
                        ),
                      ),
                  ],
                )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanDetailsCard(
      BuildContext context, PaymentDetailScrnMdl state1) {
    final state = ref.watch(paymentDetailsScrnViewMdlProvider);
    final panDetails = state.paymentData.panDetails;
    final hasPanDetails = panDetails != null &&
        panDetails.name != null &&
        panDetails.panNumber != null;

    return BuildContainer(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const BuildTextWidget(
              'PAN Details & verification',
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: AppColors.dark75,
              textAlign: TextAlign.start,
            ),
            const SizedBox(height: 24),
            if (ref.watch(paymentDetailsScrnViewMdlProvider).panCardMode ==
                PaymentScreenMode.clickToAdd)
              _buildClickToAddButton('PAN details')
            else if (hasPanDetails)
              _buildPanDetailsView(panDetails)
            else
              _buildPanDetailsForm(context, state),
          ],
        ),
      ),
    );
  }

  Widget _buildClickToAddButton(String fieldName) {
    final isPanDetails = fieldName == 'PAN details';

    return AnimatedContainer(
      key: isPanDetails ? panClickToAddKey : null,
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: isPanDetails && _highlightPanClickToAdd
            ? [
                BoxShadow(
                  color: AppColors.textBlue.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : [],
      ),
      child: InkWell(
        onTap: () {
          if (fieldName == 'PAN details') {
            ref
                .read(paymentDetailsScrnViewMdlProvider.notifier)
                .addPanDetails();
          } else {
            if (ref
                    .watch(paymentDetailsScrnViewMdlProvider)
                    .paymentData
                    .panDetails
                    ?.name ==
                null) {
              snackbar(
                context,
                "Please add PAN details first",
                snackType: SnackbarType.info,
              );
            } else {
              ref
                  .read(paymentDetailsScrnViewMdlProvider.notifier)
                  .addBankDetails();
              _updateControllersWithState(
                  ref.read(paymentDetailsScrnViewMdlProvider));
              ref.read(paymentDetailsScrnViewMdlProvider.notifier).toggleMode();
            }
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20.0),
          child: Row(
            children: [
              const Icon(
                Icons.add_circle,
                color: AppColors.textBlue,
              ),
              const SizedBox(width: 8),
              BuildTextWidget(
                'Click to add $fieldName',
                fontSize: 14,
                color: AppColors.textBlue,
                textAlign: TextAlign.start,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPanDetailsView(PanDetails panDetails) {
    final watch = ref.watch(paymentDetailsScrnViewMdlProvider);
    final read = ref.read(paymentDetailsScrnViewMdlProvider.notifier);
    return Column(
      children: [
        _buildDetailRow('Name in PAN Card', panDetails.name ?? ''),
        const SizedBox(height: 12),
        _buildDetailRow('PAN Number', panDetails.panNumber ?? ''),
        const SizedBox(height: 12),
        _buildDetailRow(
          'Date Of Birth',
          ref.watch(paymentDetailsScrnViewMdlProvider).panDob != null
              ? DateFormat('dd/MM/yyyy')
                  .format(ref.watch(paymentDetailsScrnViewMdlProvider).panDob!)
              : '',
        ),
        const SizedBox(height: 16),
        if (watch.paymentDetailResMdl!.data?.data?.panStatus
                .toString()
                .toLowerCase() ==
            'perfect')
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 24),
              SizedBox(
                width: 8,
              ),
              BuildTextWidget(
                'PAN Verified',
                color: Colors.green,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.start,
              ),
            ],
          )
        else
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (watch.sendOtpRes?.isSuccessful == true)
                Expanded(
                  child: BuildTextFormField(
                    keyboardType: TextInputType.number,
                    controller: otpController,
                    hintText: '',
                    labelText: 'OTP',
                    onChanged: (value) {
                      // watch.updateOtpValue(value);
                    },
                    width: double.infinity,
                  ),
                ),
              const SizedBox(width: 12),
              if (watch.sendOtpRes?.isSuccessful == false ||
                  watch.sendOtpRes == null)
                CustomElevatedButton(
                  text: 'Get OTP',
                  onPressed: () {
                    read.sendPanOtp(
                      context,
                    );
                  },
                  isLoading: watch.isLoading,
                )
              else
                CustomElevatedButton(
                  text: 'Verify',
                  onPressed: () {
                    read.verifyPanOtp(
                      context,
                      otpController.text,
                    );
                  },
                  isLoading: watch.isLoading,
                ),
              const Gap(10),
              CustomElevatedButton(
                  text: "Edit",
                  onPressed: () {
                    _updatePanControllersWithState(
                        ref.read(paymentDetailsScrnViewMdlProvider));
                    ref
                        .read(paymentDetailsScrnViewMdlProvider.notifier)
                        .clearPanDetails();
                  })
            ],
          ),
      ],
    );
  }

  Widget _buildPanDetailsForm(
      BuildContext context, PaymentDetailScrnMdl state) {
    // Clear controllers for new form

    return Form(
      key: panFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BuildTextFormField(
            controller: nameController,
            hintText: '',
            labelText: 'Name in PAN Card',
            onChanged: (value) {},
            validator: (val) {
              if (val == null || val.isEmpty) {
                return "Name cannot be empty";
              }
              return null;
            },
            width: double.infinity,
          ),
          const SizedBox(height: 16),
          BuildTextFormField(
            controller: panNumberController,
            hintText: '',
            labelText: 'Enter PAN Number',
            inputFormatters: [
              UpperCaseTextFormatter(),
            ],
            onChanged: (value) {},
            validator: (val) {
              if (val == null || val.isEmpty) {
                return "PAN number cannot be empty";
              }
              // Convert to uppercase for validation
              String panValue = val.toUpperCase();
              // Indian PAN format: 5 letters + 4 digits + 1 letter
              RegExp panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
              if (!panRegex.hasMatch(panValue)) {
                return "Please enter a valid PAN number";
              }
              return null;
            },
            width: double.infinity,
          ),
          const SizedBox(height: 16),
          _buildDatePicker(context),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: CustomElevatedButton(
              isLoading: ref
                  .watch(paymentDetailsScrnViewMdlProvider)
                  .panDetailsUpdating,
              text: 'Save details',
              onPressed: () {
                FocusScope.of(context).unfocus();
                if (state.panDob == null) {
                  snackbar(
                    context,
                    "Please select your Date of Birth",
                    snackType: SnackbarType.error,
                  );
                  return;
                }
                if (panFormKey.currentState?.validate() == true) {
                  ref
                      .read(paymentDetailsScrnViewMdlProvider.notifier)
                      .savePanDetails(
                        name: nameController.text,
                        panNumber: panNumberController.text.toUpperCase(),
                        // dateOfBirth: ref.read(dateOfBirthProvider),
                        onSuccess: () {
                          nameController.clear();
                          panNumberController.clear();
                        },
                      );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    final selectedDate = ref.watch(paymentDetailsScrnViewMdlProvider).panDob;

    return Row(
      children: [
        const BuildTextWidget(
          'Date Of Birth',
          fontSize: 16,
          color: AppColors.dark50,
          textAlign: TextAlign.start,
        ),
        const Spacer(),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BuildTextWidget(
                  selectedDate != null
                      ? DateFormat('dd/MM/yyyy').format(selectedDate)
                      : 'Choose',
                  color: selectedDate != null ? Colors.black : Colors.grey,
                  textAlign: TextAlign.start,
                ),
                const SizedBox(width: 8),
                const Icon(Icons.calendar_today_outlined, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
    );
    if (picked != null) {
      ref.read(paymentDetailsScrnViewMdlProvider.notifier).updatePanDob(picked);
    }
  }

  Widget _buildWhatsappContact() {
    return Column(
      children: [
        IconButton(
          icon: const Icon(
            FontAwesomeIcons.whatsapp,
            color: Colors.green,
            size: 36,
          ),
          onPressed: () async {
            await launcUrlFunc(
                'https://wa.me/9652850701?text=Can%20I%20know%20more%20about%20TDS%20deduction?');
          },
        ),
        const SizedBox(height: 12),
        const BuildTextWidget(
          'Contact us if you have any doubts or questions',
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: AppColors.dark75,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget tdsFaqWidget() {
    return Column(
      children: [
        const Gap(10),
        titleAndDetailsWithCountWidget(
          count: 1,
          title: "What is TDS?",
          description:
              "TDS or Tax Deducted at Source is income tax reduced from the money paid at the time of making specified payments such as rent, commission, professional fees, salary, interest etc.\n by the persons making such payments. Usually, the person receiving income is liable to pay income tax. But the government with the help of Tax Deducted at Source provisions makes sure that income tax is deducted in advance from the payments being made by you. The recipient of income receives the net amount (after reducing TDS). The recipient will add the gross amount to his income and the amount of TDS is adjusted against his final tax liability. The recipient takes credit for the amount already deducted and paid on his behalf.",
        ),
        titleAndDetailsWithCountWidget(
          count: 2,
          title: "Is it compulsory?",
          description:
              "No, but you can only earn up to 18,000 in a year if not opted in.",
        ),
        titleAndDetailsWithCountWidget(
          count: 3,
          title: "Is it beneficial for me?",
          description:
              "Yes, you can legally claim this amount while filing your ITR.",
        ),
        titleAndDetailsWithCountWidget(
          count: 4,
          title:
              'Can I choose TDS deduction from today rather than from the next Financial Year?',
          description:
              "Yes, you can opt in from this Financial Year if your earnings this FY are zero.\n \nOr, if you want to opt in from this FY and have earnings, we will collect TDS on your complete earnings for this financial year. The total TDS amount will be deducted from your next order. Please contact us via the WhatsApp button above to opt in for this Financial Year.",
        ),
        const Gap(30),
      ],
    );
  }

  Widget titleAndDetailsWithCountWidget({
    required int count,
    required String title,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 5),
          child: Column(
            children: [
              BuildSelectableText(
                "$count) $title",
                fontSize: 10,
                textAlign: TextAlign.start,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(25, 0, 35, 8),
          child: Column(
            children: [
              BuildSelectableText(
                description,
                fontSize: 10,
                textAlign: TextAlign.start,
                fontWeight: FontWeight.w400,
                color: Colors.black,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Formatter to convert input to uppercase
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
