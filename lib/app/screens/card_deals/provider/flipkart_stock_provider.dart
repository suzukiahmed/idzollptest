import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:idzo_lite/app/core/services/flipkart_service.dart';

/// Provider for managing Flipkart stock checking state
final flipkartStockProvider =
    StateNotifierProvider<FlipkartStockNotifier, FlipkartStockState>((ref) {
  return FlipkartStockNotifier();
});

class FlipkartStockNotifier extends StateNotifier<FlipkartStockState> {
  FlipkartStockNotifier() : super(const FlipkartStockState());

  /// Check stock for a specific product
  Future<void> checkStock({
    required String productUrl,
    String? productName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      FlipkartStockResponse response;

      if (productUrl.isNotEmpty) {
        // Try to check stock using product URL
        response = await FlipkartService.checkProductStock(productUrl);

        // If URL method fails and we have product name, try search
        if (!response.isInStock &&
            response.error != null &&
            productName != null) {
          response = await FlipkartService.searchProductStock(productName);
        }
      } else if (productName != null) {
        // Use product search if no URL available
        response = await FlipkartService.searchProductStock(productName);
      } else {
        response = FlipkartStockResponse(
          isInStock: false,
          error: 'No product URL or name provided',
        );
      }

      state = state.copyWith(
        isLoading: false,
        stockResponse: response,
        error: response.error,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to check stock: ${e.toString()}',
      );
    }
  }

  /// Clear stock data
  void clearStock() {
    state = const FlipkartStockState();
  }

  /// Refresh stock data
  Future<void> refreshStock({
    required String productUrl,
    String? productName,
  }) async {
    await checkStock(productUrl: productUrl, productName: productName);
  }
}

/// State class for Flipkart stock checking
class FlipkartStockState {
  final bool isLoading;
  final FlipkartStockResponse? stockResponse;
  final String? error;

  const FlipkartStockState({
    this.isLoading = false,
    this.stockResponse,
    this.error,
  });

  FlipkartStockState copyWith({
    bool? isLoading,
    FlipkartStockResponse? stockResponse,
    String? error,
  }) {
    return FlipkartStockState(
      isLoading: isLoading ?? this.isLoading,
      stockResponse: stockResponse ?? this.stockResponse,
      error: error ?? this.error,
    );
  }

  bool get hasData => stockResponse != null;
  bool get isInStock => stockResponse?.isInStock ?? false;
  bool get hasError => error != null;
}
