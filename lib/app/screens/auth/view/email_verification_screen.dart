import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/constants/app_colors.dart';
import 'package:idzo_lite/app/screens/auth/view_model/email_verification_view_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_button.dart';
import 'package:pinput/pinput.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  final TextEditingController _otpController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();

    final read = ref.read(emailVerificationViewMdlProvider.notifier);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      read.sendOtp(context, resendOtp: false);
    });
  }

  @override
  void dispose() {
    _otpController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userWatch = ref.watch(userViewMdlProvider);
    final emailVerificationWatch = ref.watch(emailVerificationViewMdlProvider);
    final emailVerificationRead =
        ref.read(emailVerificationViewMdlProvider.notifier);
    final email = userWatch.userDetails?.email ?? '';

    return Scaffold(
      backgroundColor: AppColors.light100,
      appBar: AppBar(
        backgroundColor: AppColors.light100,
        elevation: 0,
        title: const BuildTextWidget(
          'Email Verification',
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.blackText,
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: emailVerificationWatch.sendEmailLoading
              ? _buildLoadingState(email)
              : _buildOtpInputState(
                  email,
                ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(String email) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            color: AppColors.primaryColor,
          ),
          const Gap(24),
          const BuildTextWidget(
            'Sending verification code...',
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColors.blackText,
          ),
          const Gap(12),
          BuildTextWidget(
            'We are sending a verification code to',
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: AppColors.dark25,
          ),
          const Gap(8),
          BuildTextWidget(
            email,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }

  Widget _buildOtpInputState(
    String email,
  ) {
    final emailVerificationWatch = ref.watch(emailVerificationViewMdlProvider);
    final emailVerificationRead =
        ref.read(emailVerificationViewMdlProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Gap(40),
        // Email icon or illustration
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(40),
          ),
          child: const Icon(
            Icons.email_outlined,
            size: 40,
            color: AppColors.primaryColor,
          ),
        ),
        const Gap(24),
        const BuildTextWidget(
          'Verify Your Email',
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: AppColors.blackText,
        ),
        const Gap(12),
        BuildTextWidget(
          'We have sent a verification code to',
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.dark25,
        ),
        const Gap(8),
        BuildTextWidget(
          email,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.primaryColor,
        ),
        const Gap(40),
        // OTP Input
        Pinput(
          controller: _otpController,
          focusNode: _pinFocusNode,
          length: 6,
          autofocus: true,
          defaultPinTheme: PinTheme(
            width: 50,
            height: 56,
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.blackText,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF5F5F5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.borderGrey,
                width: 1,
              ),
            ),
          ),
          focusedPinTheme: PinTheme(
            width: 50,
            height: 56,
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryColor,
            ),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryColor,
                width: 2,
              ),
            ),
          ),
          errorPinTheme: PinTheme(
            width: 50,
            height: 56,
            textStyle: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.red,
            ),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.red,
                width: 2,
              ),
            ),
          ),
          onCompleted: (pin) {
            // Optional: Auto-submit when all digits are entered
            // emailVerificationRead.submitOtp(context, otp: pin);
          },
        ),
        const Gap(32),
        // Submit Button
        CustomButton(
          title: 'Verify Email',
          onPressed: () {
            if (_otpController.text.length == 6) {
              emailVerificationRead.submitOtp(
                context,
                otp: _otpController.text,
              );
            }
          },
          isLoading: emailVerificationWatch.verifyEmailLoading,
          isFullWidth: true,
          backgroundColor: AppColors.primaryColor,
        ),
        const Gap(24),
        // Resend OTP
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const BuildTextWidget(
              "Didn't receive the code? ",
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppColors.dark25,
            ),
            emailVerificationWatch.resendEmailLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primaryColor,
                    ),
                  )
                : GestureDetector(
                    onTap: () {
                      emailVerificationRead.sendOtp(
                        context,
                        resendOtp: true,
                      );
                    },
                    child: const BuildTextWidget(
                      'Resend',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
          ],
        ),
        const Spacer(),
        // Help text
        Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: BuildTextWidget(
            'Make sure to check your spam folder',
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.dark25,
          ),
        ),
      ],
    );
  }
}
