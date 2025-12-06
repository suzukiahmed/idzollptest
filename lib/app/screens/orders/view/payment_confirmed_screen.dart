import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/screens/card_deals/view/card_deals_scrn.dart';
import 'package:idzo_lite/app/screens/main_screen/model/main_scrn_mdl.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/screens/main_screen/view_model/main_scrn_view_mdl.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/core/utils/widgets/custom_elevated_button.dart';
import 'package:lottie/lottie.dart';

class PaymentConfirmedScreen extends ConsumerStatefulWidget {
  final String? earnedAmount;

  const PaymentConfirmedScreen({this.earnedAmount, super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PaymentConfirmedScreenState();
}

class _PaymentConfirmedScreenState extends ConsumerState<PaymentConfirmedScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainAnimationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  // Controllers for shining effects
  late AnimationController _shiningController1;
  late AnimationController _shiningController2;
  late AnimationController _shiningController3;
  late AnimationController _shiningController4;
  late AnimationController _shiningController5;

  @override
  void initState() {
    super.initState();

    // Initialize main animation controller
    _mainAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    // Create main animations
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainAnimationController,
        curve: const Interval(0.4, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Initialize shining effect controllers
    _shiningController1 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _shiningController2 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _shiningController3 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();

    _shiningController4 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _shiningController5 = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    // Start the main animation after a brief delay
    Future.delayed(const Duration(milliseconds: 300), () {
      _mainAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _mainAnimationController.dispose();
    _shiningController1.dispose();
    _shiningController2.dispose();
    _shiningController3.dispose();
    _shiningController4.dispose();
    _shiningController5.dispose();
    super.dispose();
  }

  Widget _buildShiningEffect(
      AnimationController controller, double scale, double blurRadius) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final value = controller.value * 2 * pi; // Full rotation in radians

        // Calculate orbit position using sine and cosine
        final radius = 110.0; // Orbit radius
        final dx = radius * cos(value);
        final dy = radius * sin(value);

        return Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.scale(
            scale: scale * (0.8 + 0.2 * sin(value * 2)), // Pulsating effect
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.6),
                    blurRadius: blurRadius,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.light100,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Success animation
                Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer pulsating circle
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0.8, end: 1.1),
                      duration: const Duration(milliseconds: 2000),
                      curve: Curves.easeInOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: value,
                          child: Container(
                            width: 220,
                            height: 220,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: SweepGradient(
                                colors: [
                                  AppColors.green20.withOpacity(0.1),
                                  AppColors.green100.withOpacity(0.3),
                                  AppColors.green20.withOpacity(0.1),
                                ],
                                stops: const [0.0, 0.5, 1.0],
                                startAngle: 0,
                                endAngle: 3.14 * 2,
                              ),
                            ),
                          ),
                        );
                      },
                      child: const SizedBox(),
                    ),
                    // Main circle with animation
                    ScaleTransition(
                      scale: _scaleAnimation,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white,
                              AppColors.green20.withOpacity(0.95),
                              AppColors.green100.withOpacity(0.8),
                            ],
                            stops: const [0.1, 0.5, 0.9],
                            focal: Alignment(0.1, 0.1),
                            focalRadius: 0.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.green100.withOpacity(0.3),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                            BoxShadow(
                              color: Colors.white.withOpacity(0.6),
                              blurRadius: 10,
                              spreadRadius: -5,
                              offset: const Offset(-5, -5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Lottie.network(
                            'https://assets10.lottiefiles.com/packages/lf20_jbrw3hcz.json',
                            width: 160,
                            height: 160,
                            fit: BoxFit.contain,
                            repeat: false,
                            delegates: LottieDelegates(
                              values: [
                                ValueDelegate.color(
                                  const ['Check Outlines', '**'],
                                  value: AppColors.green100,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Sparkle effects
                    Positioned(
                      top: 30,
                      right: 50,
                      child: _buildShiningEffect(_shiningController1, 0.8, 10),
                    ),
                    Positioned(
                      bottom: 40,
                      left: 60,
                      child: _buildShiningEffect(_shiningController2, 0.9, 8),
                    ),
                    _buildShiningEffect(_shiningController3, 0.6,
                        6), // Slower orbit, smaller sparkle
                    _buildShiningEffect(
                        _shiningController4, 0.7, 8), // Medium speed orbit
                    _buildShiningEffect(_shiningController5, 0.5,
                        4), // Faster orbit, smallest sparkle
                  ],
                ),
                const Gap(32),
                // Payment success message
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: const BuildTextWidget(
                    "Payment Confirmed!",
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark75,
                  ),
                ),
                const Gap(16),
                // Earnings amount
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      const BuildTextWidget(
                        "You earned",
                        fontSize: 16,
                        color: AppColors.dark50,
                      ),
                      const Gap(8),
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.5),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: _mainAnimationController,
                            curve: const Interval(0.6, 1.0,
                                curve: Curves.easeOutCubic),
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.green100.withOpacity(0.8),
                                AppColors.green20,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.green100.withOpacity(0.2),
                                blurRadius: 12,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: AppColors.green100.withOpacity(0.3),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.9),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet,
                                  color: AppColors.green100,
                                  size: 24,
                                ),
                              ),
                              const Gap(12),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BuildTextWidget(
                                    "₹${widget.earnedAmount}",
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Gap(40),
                // Explore more deals button
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: CustomElevatedButton(
                      onPressed: () {
                        final mainScrnMdl =
                            ref.read(mainScrnViewMdlProvider.notifier);
                        mainScrnMdl.updateBottomNavIndex(0);
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const MainScreen()),
                        );
                      },
                      text: "Explore more deals >>",
                      buttonColor: AppColors.primaryColor,
                      textColor: Colors.white,
                      height: 50,
                      constraints: BoxConstraints(
                        minWidth: screenSize.width * 0.85,
                      ),
                    ),
                  ),
                ),
                const Gap(16),
                // Go home option
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const MainScreen()),
                        (route) => false,
                      );
                    },
                    child: const BuildTextWidget(
                      "Back to Orders",
                      fontSize: 16,
                      color: AppColors.dark50,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
