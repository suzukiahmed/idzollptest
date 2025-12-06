import 'dart:convert';

class RegisterErrorMdl {
  final bool? success;
  final String? message;
  final Map<String, List<String>>? errors;

  RegisterErrorMdl({
    this.success,
    this.message,
    this.errors,
  });

  factory RegisterErrorMdl.fromRawJson(String str) =>
      RegisterErrorMdl.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory RegisterErrorMdl.fromJson(Map<String, dynamic> json) =>
      RegisterErrorMdl(
        success: json["success"],
        message: json["message"],
        errors: json["errors"] == null
            ? null
            : Map.from(json["errors"]).map((k, v) =>
                MapEntry<String, List<String>>(
                    k, List<String>.from(v.map((x) => x)))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "message": message,
        "errors": errors == null
            ? null
            : Map.from(errors!).map((k, v) => MapEntry<String, dynamic>(
                k, List<dynamic>.from(v.map((x) => x)))),
      };

  // Helper method to get formatted error messages
  String getFormattedErrorMessage() {
    if (errors == null || errors!.isEmpty) {
      return message ?? "An error occurred";
    }

    List<String> errorMessages = [];
    errors!.forEach((field, messages) {
      for (String message in messages) {
        errorMessages.add(message);
      }
    });

    return errorMessages.join('\n');
  }

  // Helper method to get specific field errors
  List<String>? getFieldErrors(String fieldName) {
    return errors?[fieldName];
  }

  // Helper method to check if a specific field has errors
  bool hasFieldError(String fieldName) {
    return errors?.containsKey(fieldName) ?? false;
  }
}
