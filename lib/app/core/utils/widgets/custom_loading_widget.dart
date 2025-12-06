import 'package:flutter/material.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';

/// A custom loading widget that displays a centered loading indicator
/// with optional loading text and branded styling.
///
/// This widget is designed to be used as the `customLoadingWidget` parameter
/// in the FrameworkLayout widget to provide a consistent loading experience
/// across the app.
class CustomLoadingWidget extends StatelessWidget {
  const CustomLoadingWidget({
    super.key,
    this.loadingText,
    this.showLogo = false,
    this.backgroundColor,
    this.indicatorColor,
    this.size = 48.0,
  });

  /// Optional text to display below the loading indicator
  final String? loadingText;

  /// Whether to show the app logo above the loading indicator
  final bool showLogo;

  /// Background color of the loading screen
  final Color? backgroundColor;

  /// Color of the circular progress indicator
  final Color? indicatorColor;

  /// Size of the circular progress indicator
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: backgroundColor ?? AppColors.mainScaffoldBg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Optional logo
            if (showLogo) ...[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  size: 48,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Loading indicator with container for better visibility
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.light100,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SizedBox(
                width: size,
                height: size,
                child: CircularProgressIndicator(
                  strokeWidth: 3.5,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    indicatorColor ?? AppColors.primaryColor,
                  ),
                ),
              ),
            ),

            // Optional loading text
            if (loadingText != null) ...[
              const SizedBox(height: 20),
              BuildTextWidget(
                loadingText!,
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppColors.dark50,
                textAlign: TextAlign.center,
              ),
            ],

            // Subtle loading hint
            if (loadingText == null) ...[
              const SizedBox(height: 16),
              const BuildTextWidget(
                "Loading...",
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.dark25,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A minimal variant of the custom loading widget for inline use
class CustomLoadingWidgetMinimal extends StatelessWidget {
  const CustomLoadingWidgetMinimal({
    super.key,
    this.size = 32.0,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: CircularProgressIndicator(
          strokeWidth: 3.0,
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? AppColors.primaryColor,
          ),
        ),
      ),
    );
  }
}

/// A branded loading widget with pulse animation
class CustomLoadingWidgetBranded extends StatefulWidget {
  const CustomLoadingWidgetBranded({
    super.key,
    this.loadingText,
  });

  final String? loadingText;

  @override
  State<CustomLoadingWidgetBranded> createState() =>
      _CustomLoadingWidgetBrandedState();
}

class _CustomLoadingWidgetBrandedState extends State<CustomLoadingWidgetBranded>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: AppColors.mainScaffoldBg,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated logo container
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _animation.value,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primaryColor
                            .withOpacity(_animation.value * 0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.shopping_bag_outlined,
                      size: 56,
                      color: AppColors.primaryColor,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),

            // Loading indicator
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3.5,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryColor,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Loading text
            BuildTextWidget(
              widget.loadingText ?? "Loading your order...",
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.dark50,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
