import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:idzo_lite/app/screens/main_screen/view/main_screen.dart';
import 'package:idzo_lite/app/screens/orders/view_model/order_details_view_mdl.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/widgets/build_text_widget.dart';
import '../../../core/utils/widgets/custom_elevated_button.dart';

class OrderCongratsScrn extends ConsumerStatefulWidget {
  final String orderId;
  final String idzoId;
  final bool fromWebViewScreen;

  const OrderCongratsScrn({
    super.key,
    required this.orderId,
    required this.idzoId,
    this.fromWebViewScreen = false,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _OrderCongratsScrnState();
}

class _OrderCongratsScrnState extends ConsumerState<OrderCongratsScrn>
    with TickerProviderStateMixin {
  late AnimationController _bounceController;
  late AnimationController _fadeController;
  late Animation<double> _bounceAnimation;
  late Animation<double> _fadeAnimation;
  late TextEditingController _deliveryDateController;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _deliveryDateController = TextEditingController();
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _bounceAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _bounceController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _bounceController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _deliveryDateController.dispose();
    _bounceController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now().add(const Duration(days: 3)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
              onPrimary: Colors.white,
              onSurface: AppColors.dark100,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final read = ref.read(orderDetailsViewMdlProvider.notifier);
    final watch = ref.watch(orderDetailsViewMdlProvider);
    return Scaffold(
      backgroundColor: AppColors.light100,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            children: [
              // Header with close button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 40),
                  const BuildTextWidget(
                    'Offer Confirmed',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.dark100,
                  ),
                  IconButton(
                    onPressed: () {
                      if (widget.fromWebViewScreen) {
                        Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const MainScreen()),
                            (route) => false);
                      } else {
                        Navigator.of(context).pop();
                      }
                    },
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.light60,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 20,
                        color: AppColors.dark50,
                      ),
                    ),
                  ),
                ],
              ),

              const Gap(40),

              // Success Animation and Icon
              ScaleTransition(
                scale: _bounceAnimation,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.green100,
                        AppColors.green80,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.green100.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check,
                    size: 50,
                    color: AppColors.light100,
                  ),
                ),
              ),

              const Gap(24),

              // Congratulations Message
              FadeTransition(
                opacity: _fadeAnimation,
                child: const Column(
                  children: [
                    BuildTextWidget(
                      '🎉 Congratulations!',
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark100,
                    ),
                    Gap(8),
                    BuildTextWidget(
                      'Your offer has been confirmed\nsuccessfully!',
                      textAlign: TextAlign.center,
                      fontSize: 14,
                      color: AppColors.dark25,
                      height: 1.5,
                    ),
                  ],
                ),
              ),

              const Gap(32),

              // Order Details Card
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.light100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.borderGrey,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.dark100.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Order ID
                      _buildInfoRow(
                        'Order ID',
                        '#${widget.orderId}',
                        Icons.receipt_long_outlined,
                      ),

                      const Gap(16),

                      // Idzo ID
                      _buildInfoRow(
                        'Idzo ID',
                        '#${widget.idzoId}',
                        Icons.tag_outlined,
                      ),

                      const Gap(20),

                      // Expected Delivery Date Picker
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.light60,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.schedule_outlined,
                                  size: 20,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              const Gap(12),
                              const BuildTextWidget(
                                'Expected Delivery Date',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.dark100,
                              ),
                            ],
                          ),
                          const Gap(12),
                          GestureDetector(
                            onTap: () => _selectDate(context),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.light60,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  BuildTextWidget(
                                    _selectedDate != null
                                        ? '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}'
                                        : 'Select expected delivery date',
                                    fontSize: 14,
                                    color: _selectedDate != null
                                        ? AppColors.dark100
                                        : AppColors.dark25,
                                  ),
                                  const Icon(
                                    Icons.calendar_month,
                                    size: 20,
                                    color: AppColors.primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Confirm Date Button
                      if (_selectedDate != null) ...[
                        const Gap(16),
                        SizedBox(
                          width: double.infinity,
                          child: CustomElevatedButton(
                            text: 'Confirm Delivery Date',
                            isLoading: watch.confirmOrderLoading,
                            onPressed: () {
                              read.updateExpectedDeliveryDate(
                                context,
                                expectedDeliveryTime: _selectedDate!,
                                idzoId: widget.idzoId,
                              );
                            },
                            constraints: const BoxConstraints(
                              minWidth: double.infinity,
                              minHeight: 40,
                            ),
                            borderRadius: 10,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            buttonColor: AppColors.green100,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const Gap(24),

              // Continue Shopping Button
              FadeTransition(
                opacity: _fadeAnimation,
                child: CustomElevatedButton(
                  text: 'Explore More Offers',
                  onPressed: () {
                    // Handle continue browsing
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  constraints: const BoxConstraints(
                    minWidth: double.infinity,
                    minHeight: 48,
                  ),
                  borderRadius: 12,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const Gap(24),

              // Bottom Message
              FadeTransition(
                opacity: _fadeAnimation,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppColors.primaryColor,
                        size: 18,
                      ),
                      Gap(12),
                      Expanded(
                        child: BuildTextWidget(
                          'You can update order details from the orders section.',
                          fontSize: 12,
                          color: AppColors.primaryColor,
                          height: 1.4,
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Gap(20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String title, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.light60,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 20,
            color: AppColors.primaryColor,
          ),
        ),
        const Gap(16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BuildTextWidget(
                title,
                fontSize: 12,
                color: AppColors.dark25,
                fontWeight: FontWeight.w500,
              ),
              const Gap(2),
              BuildTextWidget(
                value,
                fontSize: 14,
                color: AppColors.dark100,
                fontWeight: FontWeight.w600,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
