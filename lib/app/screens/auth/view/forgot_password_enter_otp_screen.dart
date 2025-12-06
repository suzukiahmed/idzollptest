import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_textform_field.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/countown_timer.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/screens/auth/view_model/forgot_password_view_model.dart';
import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';
import 'package:pinput/pinput.dart';

class ForgotPasswordEnterOtpScreen extends ConsumerStatefulWidget {
  const ForgotPasswordEnterOtpScreen({super.key, required this.email});
  final String email;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ForgotPasswordEnterOtpScreenState();
}

class _ForgotPasswordEnterOtpScreenState
    extends ConsumerState<ForgotPasswordEnterOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _passwordFormKey = GlobalKey<FormState>();
  final FocusNode _pinFocusNode = FocusNode();

  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;
  bool _isTimerExpired = false;
  bool _canResend = false;
  bool _isOtpVerified = false; // Track if OTP is verified

  @override
  void dispose() {
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _pinFocusNode.dispose();
    super.dispose();
  }

  void _onTimerComplete() {
    setState(() {
      _isTimerExpired = true;
      _canResend = true;
    });
  }

  void _resendOtp() {
    if (_canResend) {
      HapticFeedback.lightImpact();
      final read = ref.read(forgotPasswordViewModelProvider.notifier);
      read.sendOtp(context, email: widget.email);
      setState(() {
        _isTimerExpired = false;
        _canResend = false;
      });
      snackbar(context, 'OTP resent successfully');
    }
  }

  void _verifyOtp() {
    if (_otpController.text.length != 6) {
      snackbar(context, 'Please enter a valid 6-digit OTP');
      return;
    }

    HapticFeedback.mediumImpact();
    final read = ref.read(forgotPasswordViewModelProvider.notifier);
    read.verifyOtp(
      email: widget.email,
      otp: _otpController.text,
    );
  }

  void _resetPassword() {
    if (_passwordFormKey.currentState!.validate()) {
      HapticFeedback.mediumImpact();

      final read = ref.read(forgotPasswordViewModelProvider.notifier);
      read.resetPassword(
        context,
        email: widget.email,
        otp: _otpController.text,
        newPassword: _newPasswordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final watch = ref.watch(forgotPasswordViewModelProvider);

    // Listen for verification response
    ref.listen(forgotPasswordViewModelProvider, (previous, next) {
      if (next.verifyOtpResponse != null &&
          previous?.verifyOtpResponse != next.verifyOtpResponse) {
        if (next.verifyOtpResponse!.isSuccessful) {
          // OTP verified successfully, show password fields
          setState(() {
            _isOtpVerified = true;
          });
          snackbar(context,
              'OTP verified successfully! Please set your new password.');
        } else {
          snackbar(context, next.verifyOtpResponse!.message,
              snackType: SnackbarType.error);
        }
      }
    });

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: buildAppBar(
        context,
        title: "",
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.surfaceContainerLowest,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Gap(40),

                  // Icon with background
                  Hero(
                    tag: 'forgot_password_icon',
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.lightBlue.withOpacity(0.2),
                            AppColors.lightBlue2.withOpacity(0.3),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(32),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.verified_user_rounded,
                        size: 64,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),

                  const Gap(32),

                  // Title
                  const BuildTextWidget(
                    'Verify OTP',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.blackText,
                    textAlign: TextAlign.center,
                  ),

                  const Gap(12),

                  // Subtitle with email
                  Column(
                    children: [
                      const BuildTextWidget(
                        'Enter the 6-digit code sent to',
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.dark50,
                        textAlign: TextAlign.center,
                      ),
                      const Gap(4),
                      BuildTextWidget(
                        widget.email,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryColor,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),

                  const Gap(32),

                  // Timer
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: _isTimerExpired
                          ? AppColors.red20
                          : AppColors.lightBlue,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _isTimerExpired
                            ? AppColors.red100
                            : AppColors.primaryColor,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _isTimerExpired
                              ? Icons.error_outline_rounded
                              : Icons.timer_outlined,
                          color: _isTimerExpired
                              ? AppColors.red100
                              : AppColors.primaryColor,
                          size: 20,
                        ),
                        const Gap(8),
                        CountdownTimer(
                          initialSeconds: 300, // 5 minutes
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: _isTimerExpired
                              ? AppColors.red100
                              : AppColors.primaryColor,
                          timerEntTitle: "OTP Expired",
                          onTimerComplete: _onTimerComplete,
                        ),
                      ],
                    ),
                  ),

                  const Gap(32),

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
                        color: AppColors.red100,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.red20,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.red100,
                          width: 2,
                        ),
                      ),
                    ),
                    onCompleted: (pin) {
                      HapticFeedback.lightImpact();
                    },
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),

                  const Gap(24),

                  // Resend OTP - Only show if OTP not verified
                  if (!_isOtpVerified)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const BuildTextWidget(
                          'Didn\'t receive the code?',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.dark50,
                        ),
                        TextButton(
                          onPressed: _canResend ? _resendOtp : null,
                          child: BuildTextWidget(
                            'Resend OTP',
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: _canResend
                                ? AppColors.primaryColor
                                : AppColors.grey40,
                          ),
                        ),
                      ],
                    ),

                  // Verify OTP Button - Only show if OTP not verified
                  if (!_isOtpVerified) ...[
                    const Gap(32),
                    CustomElevatedButton(
                      isLoading: watch.otpVerifying == true,
                      text: "Verify OTP",
                      onPressed: _verifyOtp,
                    ),
                  ],

                  // Show password fields only after OTP is verified
                  if (_isOtpVerified) ...[
                    const Gap(32),

                    // Divider
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: AppColors.borderGrey,
                            thickness: 1,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: const BuildTextWidget(
                            'Create New Password',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.dark50,
                          ),
                        ),
                        const Expanded(
                          child: Divider(
                            color: AppColors.borderGrey,
                            thickness: 1,
                          ),
                        ),
                      ],
                    ),

                    const Gap(24),

                    // Password Form
                    Form(
                      key: _passwordFormKey,
                      child: Column(
                        children: [
                          // New Password Field
                          BuildTextFormField(
                            controller: _newPasswordController,
                            hintText: 'Enter new password',
                            labelText: 'New Password',
                            keyboardType: TextInputType.visiblePassword,
                            obscureText: _obscureNewPassword,
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.primaryColor,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureNewPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.primaryColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureNewPassword = !_obscureNewPassword;
                                });
                              },
                            ),
                            onChanged: (value) {},
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please enter a new password';
                              }
                              if (value.length < 6) {
                                return 'Password must be at least 6 characters';
                              }
                              return null;
                            },
                            width: double.infinity,
                          ),

                          const Gap(16),

                          // Confirm Password Field
                          BuildTextFormField(
                            controller: _confirmPasswordController,
                            hintText: 'Re-enter new password',
                            labelText: 'Confirm Password',
                            keyboardType: TextInputType.visiblePassword,
                            obscureText: _obscureConfirmPassword,
                            prefixIcon: const Icon(
                              Icons.lock_outline_rounded,
                              color: AppColors.primaryColor,
                            ),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscureConfirmPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                color: AppColors.primaryColor,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                            ),
                            onChanged: (value) {},
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please confirm your password';
                              }
                              if (value != _newPasswordController.text) {
                                return 'Passwords do not match';
                              }
                              return null;
                            },
                            width: double.infinity,
                          ),

                          const Gap(32),

                          // Password Requirements
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.lightBlue.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.primaryColor.withOpacity(0.2),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.info_outline_rounded,
                                      color: AppColors.primaryColor,
                                      size: 18,
                                    ),
                                    const Gap(8),
                                    const BuildTextWidget(
                                      'Password Requirements',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryColor,
                                    ),
                                  ],
                                ),
                                const Gap(12),
                                _buildRequirementItem('At least 6 characters'),
                                const Gap(6),
                                _buildRequirementItem(
                                    'Should be different from previous passwords'),
                              ],
                            ),
                          ),

                          const Gap(32),

                          // Reset Password Button
                          CustomElevatedButton(
                            isLoading: watch.passwordResetting == true,
                            text: "Reset Password",
                            onPressed: _resetPassword,
                          ),
                        ],
                      ),
                    ),
                  ],

                  const Gap(24),

                  // Back to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.arrow_back_rounded,
                        size: 16,
                        color: AppColors.dark50,
                      ),
                      TextButton(
                        onPressed: () {
                          HapticFeedback.lightImpact();
                          Navigator.pop(context);
                        },
                        child: const BuildTextWidget(
                          'Back to Login',
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryColor,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),

                  const Gap(32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRequirementItem(String text) {
    return Row(
      children: [
        Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.primaryColor.withOpacity(0.7),
          size: 16,
        ),
        const Gap(8),
        Expanded(
          child: BuildTextWidget(
            text,
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.dark75,
          ),
        ),
      ],
    );
  }
}
