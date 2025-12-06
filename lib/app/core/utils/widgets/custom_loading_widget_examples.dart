/// Example usage of the CustomLoadingWidget
///
/// This file demonstrates how to use the different variants of the custom loading widget
/// in your Flutter application.

import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_loading_widget.dart';

/// Example 1: Using CustomLoadingWidget (Default variant)
/// Best for: Full-screen loading states in FrameworkLayout
class ExampleDefaultLoading extends StatelessWidget {
  const ExampleDefaultLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoadingWidget(
        loadingText: "Loading data...",
        showLogo: false,
      ),
    );
  }
}

/// Example 2: Using CustomLoadingWidget with logo
/// Best for: Initial app loading or important operations
class ExampleLoadingWithLogo extends StatelessWidget {
  const ExampleLoadingWithLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoadingWidget(
        loadingText: "Setting up your account...",
        showLogo: true,
        size: 56.0,
      ),
    );
  }
}

/// Example 3: Using CustomLoadingWidgetBranded (Animated variant)
/// Best for: Order details, checkout, or branded experiences
/// This is the variant currently used in order_details_scrn.dart
class ExampleBrandedLoading extends StatelessWidget {
  const ExampleBrandedLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoadingWidgetBranded(
        loadingText: "Loading order details...",
      ),
    );
  }
}

/// Example 4: Using CustomLoadingWidgetMinimal
/// Best for: Inline loading indicators, buttons, or small widgets
class ExampleMinimalLoading extends StatelessWidget {
  const ExampleMinimalLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minimal Loading')),
      body: const Center(
        child: CustomLoadingWidgetMinimal(
          size: 32.0,
        ),
      ),
    );
  }
}

/// Example 5: Using in FrameworkLayout
/// This is how it's actually implemented in order_details_scrn.dart
///
/// ```dart
/// return FrameworkLayout(
///   apiData: watch.orderDetailsRes,
///   customLoadingWidget: const CustomLoadingWidgetBranded(
///     loadingText: "Loading order details...",
///   ),
///   body: (screenModel, data) {
///     return YourContentWidget();
///   },
/// );
/// ```

/// Example 6: Custom colors
class ExampleCustomColors extends StatelessWidget {
  const ExampleCustomColors({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: CustomLoadingWidget(
        loadingText: "Processing...",
        backgroundColor: Colors.white,
        indicatorColor: Colors.blue,
        size: 64.0,
      ),
    );
  }
}
