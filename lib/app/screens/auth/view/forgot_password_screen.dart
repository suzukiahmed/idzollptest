import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_container.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_textform_field.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:idzo_lite/app/screens/auth/view_model/forgot_password_view_model.dart';
import 'package:idzo_lite/app/core/utils/widgets/appbar_with_title.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  // Email validation regex
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final watch = ref.watch(forgotPasswordViewModelProvider);
    final read = ref.read(forgotPasswordViewModelProvider.notifier);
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
                        Icons.lock_reset_rounded,
                        size: 64,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),

                  const Gap(32),

                  // Title
                  const BuildTextWidget(
                    'Forgot Password?',
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.blackText,
                    textAlign: TextAlign.center,
                  ),

                  const Gap(12),

                  // Subtitle
                  const BuildTextWidget(
                    'No worries! Enter your email address and we\'ll send you an OTP to reset your password.',
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    color: AppColors.dark50,
                    textAlign: TextAlign.center,
                    height: 1.5,
                  ),

                  const Gap(48),

                  // Email TextField
                  BuildTextFormField(
                    controller: _emailController,
                    hintText: 'Enter your email',
                    labelText: 'Email Address',
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.primaryColor,
                    ),
                    onChanged: (value) {},
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your email address';
                      }
                      if (!_isValidEmail(value.trim())) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                    width: double.infinity,
                  ),

                  const Gap(32),

                  // Reset Password Button
                  CustomElevatedButton(
                    isLoading: watch.otpSending == true ? true : false,
                    text: "Send Otp",
                    onPressed: () {
                      read.sendOtp(context, email: _emailController.text);
                    },
                  ),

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

                  // Help text
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primaryColor,
                        size: 20,
                      ),
                      const Gap(12),
                      const Expanded(
                        child: BuildTextWidget(
                          'Check your spam folder if you don\'t receive the email within a few minutes.',
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: AppColors.dark75,
                          textAlign: TextAlign.start,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
