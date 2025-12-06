import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';

import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';

class ApiResponseWidget extends StatelessWidget {
  const ApiResponseWidget({
    required this.body,
    required this.networkResponse,
    required this.onRetry,
    this.errorMessage,
    this.loadingWidget,
    super.key,
  });
  final NetworkResponse? networkResponse;
  final Widget body;
  final Function onRetry;
  final String? errorMessage;
  final Widget? loadingWidget;

  @override
  Widget build(BuildContext context) {
    if (networkResponse == null) {
      return loadingWidget ?? Center(child: CircularProgressIndicator());
    } else if (networkResponse != null &&
        networkResponse?.isSuccessful == false) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(errorMessage ?? networkResponse!.message!),
            CustomElevatedButton(
              onPressed: () {
                onRetry();
              },
              text: "Retry",
            ),
          ],
        ),
      );
    } else {
      return body;
    }
  }
}
