import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:idzo_lite/app/core/utils/app_colors.dart';
import 'package:idzo_lite/app/core/utils/widgets/build_text_widget.dart';
import 'package:idzo_lite/app/screens/card_deals/provider/flipkart_stock_provider.dart';

class FlipkartStockStatusWidget extends ConsumerWidget {
  const FlipkartStockStatusWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockState = ref.watch(flipkartStockProvider);

    if (stockState.isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.red80),
              ),
            ),
            SizedBox(width: 8),
            BuildTextWidget(
              "Checking stock...",
              fontSize: 12,
              color: Colors.grey,
            ),
          ],
        ),
      );
    }

    if (stockState.hasError && !stockState.hasData) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.warning_amber_outlined,
              size: 14,
              color: Colors.orange,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: BuildTextWidget(
                "Stock check failed",
                fontSize: 11,
                color: Colors.orange,
              ),
            ),
          ],
        ),
      );
    }

    if (stockState.hasData) {
      final response = stockState.stockResponse!;

      if (!response.isInStock) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.red80.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.red80.withOpacity(0.3)),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 14,
                color: AppColors.red80,
              ),
              const SizedBox(width: 6),
              const BuildTextWidget(
                "Out of Stock on Flipkart",
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.red80,
              ),
            ],
          ),
        );
      } else {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.green.withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 14,
                color: Colors.green,
              ),
              const SizedBox(width: 6),
              const BuildTextWidget(
                "In Stock on Flipkart",
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ],
          ),
        );
      }
    }

    // No data available, don't show anything
    return const SizedBox.shrink();
  }
}
