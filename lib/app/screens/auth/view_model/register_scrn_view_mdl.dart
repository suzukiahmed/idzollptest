import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/services/api_service.dart';
import 'package:idzo_lite/app/core/utils/widgets/buildsnackbar.dart';
import 'package:idzo_lite/app/screens/auth/model/register_error_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/register_res_mdl.dart';
import 'package:idzo_lite/app/screens/auth/model/register_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/auth/view_model/user_view_mdl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'register_scrn_view_mdl.g.dart';

@riverpod
class RegisterScrnViewMdl extends _$RegisterScrnViewMdl {
  @override
  RegisterScrnMdl build() {
    return RegisterScrnMdl(
      isLoading: false,
    );
  }

  void register(
    BuildContext context, {
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String userName,
  }) async {
    state = state.copyWith(isLoading: true);
    final result = await ApiService.post(
      endpoint: 'api/register',
      body: {
        "firstName": fullName,
        "lastName": "",
        "email": email,
        "username": userName,
        "password": password,
        "password_confirmation": password,
        "phone": phone,
        "account_type": "user"
      },
      successStatus: 201,
      fromJson: RegisterResMdl.fromJson,
      isFormData: true,
    );
    state = state.copyWith(isLoading: false);
    if (result.isSuccessful) {
      final read = ref.read(userViewMdlProvider.notifier);
      read.saveUserDetailsRegister(result, context);
    } else {
      if (result.statusCode == 422) {
        // Handle validation errors
        try {
          final errorResponse =
              RegisterErrorMdl.fromJson(result.rawResponse ?? {});
          _handleValidationErrors(context, errorResponse);
        } catch (e) {
          // Fallback if parsing fails
          snackbar(context,
              result.message ?? "Validation failed. Please check your input.");
        }
      } else {
        snackbar(context,
            result.message ?? "Registration failed. Please try again.");
      }
    }
  }

  void _handleValidationErrors(
      BuildContext context, RegisterErrorMdl errorResponse) {
    if (errorResponse.errors != null && errorResponse.errors!.isNotEmpty) {
      // Create a formatted error message from all validation errors
      List<String> errorMessages = [];

      errorResponse.errors!.forEach((field, messages) {
        for (String message in messages) {
          // Capitalize the first letter and format the message nicely
          String formattedMessage = message;
          if (formattedMessage.isNotEmpty) {
            formattedMessage = formattedMessage[0].toUpperCase() +
                formattedMessage.substring(1);
          }
          errorMessages.add("• $formattedMessage");
        }
      });

      // Show all validation errors in a single snackbar
      String combinedMessage = errorMessages.join('\n');

      // Use a custom snackbar for better formatting of multiple errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Registration Failed',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                combinedMessage,
                style: TextStyle(fontSize: 14),
              ),
            ],
          ),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    } else {
      // Fallback to the general error message
      snackbar(context,
          errorResponse.message ?? "Registration failed. Please try again.");
    }
  }
}
