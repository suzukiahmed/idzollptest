import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:idzo_lite/app/core/config/flipkart_config.dart';
import 'package:idzo_lite/app/core/utils/helpers/log_helper.dart';

class FlipkartService {
  /// Check product stock status on Flipkart
  static Future<FlipkartStockResponse> checkProductStock(
      String productUrl) async {
    try {
      // Extract product ID from Flipkart URL
      final productId = _extractProductIdFromUrl(productUrl);
      log("Extracted product ID: $productId");
      if (productId == null) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Invalid Flipkart URL',
        );
      }

      // Check if credentials are configured
      if (!FlipkartApiConfig.isConfigured) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Flipkart API credentials not configured',
        );
      }

      // Create Dio instance for Flipkart API
      final dio = Dio();
      dio.options.baseUrl = FlipkartApiConfig.baseUrl;
      dio.options.connectTimeout = const Duration(seconds: 10);
      dio.options.receiveTimeout = const Duration(seconds: 10);

      // Set headers for Flipkart API
      final headers = {
        'Fk-Affiliate-Id': FlipkartApiConfig.affiliateId,
        'Fk-Affiliate-Token': FlipkartApiConfig.affiliateToken,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      debugLog('Checking Flipkart stock for product: $productId  Completed',
          level: 'INFO');

      // Make API call to check product details
      final response = await dio.get(
        '/product.json',
        queryParameters: {
          'id': productId,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        // Parse the response to check stock status
        if (data != null && data is Map<String, dynamic>) {
          final productInfo = data['productInfoList'] as List<dynamic>?;

          if (productInfo != null && productInfo.isNotEmpty) {
            final product = productInfo.first as Map<String, dynamic>;
            final productBaseInfo =
                product['productBaseInfoV1'] as Map<String, dynamic>?;

            if (productBaseInfo != null) {
              // Check if product is in stock
              final isInStock = productBaseInfo['inStock'] as bool? ?? false;
              final availability =
                  productBaseInfo['availability'] as String? ?? '';

              debugLog(
                  'Flipkart stock status: $isInStock, availability: $availability',
                  level: 'INFO');

              return FlipkartStockResponse(
                isInStock:
                    isInStock && availability.toLowerCase() != 'out of stock',
                productTitle: productBaseInfo['title'] as String?,
                price: productBaseInfo['flipkartSellingPrice']?.toString(),
                availability: availability,
              );
            }
          }
        }

        // If we can't determine stock status, assume out of stock
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Unable to determine stock status',
        );
      } else {
        debugLog('Flipkart API error: ${response.statusCode}', level: 'ERROR');
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Flipkart API error: ${response.statusCode}',
        );
      }
    } on DioException catch (e) {
      debugLog('Flipkart API DioException: ${e.message}', level: 'ERROR');

      // Handle specific error cases
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Connection timeout - Unable to check stock',
        );
      } else if (e.response?.statusCode == 404) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Product not found on Flipkart',
        );
      } else if (e.response?.statusCode == 401) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Flipkart API authentication failed',
        );
      }

      return FlipkartStockResponse(
        isInStock: false,
        error: 'Network error: ${e.message}',
      );
    } catch (e) {
      debugLog('Unexpected error checking Flipkart stock: $e', level: 'ERROR');
      return FlipkartStockResponse(
        isInStock: false,
        error: 'Unexpected error occurred',
      );
    }
  }

  /// Alternative method using product search if direct product API fails
  static Future<FlipkartStockResponse> searchProductStock(
      String productName) async {
    try {
      // Check if credentials are configured
      if (!FlipkartApiConfig.isConfigured) {
        return FlipkartStockResponse(
          isInStock: false,
          error: 'Flipkart API credentials not configured',
        );
      }

      final dio = Dio();
      dio.options.baseUrl = FlipkartApiConfig.baseUrl;

      final headers = {
        'Fk-Affiliate-Id': FlipkartApiConfig.affiliateId,
        'Fk-Affiliate-Token': FlipkartApiConfig.affiliateToken,
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      };

      debugLog('Searching Flipkart for product: $productName', level: 'INFO');

      final response = await dio.get(
        '/search.json',
        queryParameters: {
          'query': productName,
          'resultCount': 1,
        },
        options: Options(headers: headers),
      );

      if (response.statusCode == 200) {
        final data = response.data;

        if (data != null && data is Map<String, dynamic>) {
          final products = data['products'] as List<dynamic>?;

          if (products != null && products.isNotEmpty) {
            final product = products.first as Map<String, dynamic>;
            final productBaseInfo =
                product['productBaseInfoV1'] as Map<String, dynamic>?;

            if (productBaseInfo != null) {
              final isInStock = productBaseInfo['inStock'] as bool? ?? false;
              final availability =
                  productBaseInfo['availability'] as String? ?? '';

              return FlipkartStockResponse(
                isInStock:
                    isInStock && availability.toLowerCase() != 'out of stock',
                productTitle: productBaseInfo['title'] as String?,
                price: productBaseInfo['flipkartSellingPrice']?.toString(),
                availability: availability,
              );
            }
          }
        }
      }

      return FlipkartStockResponse(
        isInStock: false,
        error: 'Product not found in search results',
      );
    } catch (e) {
      debugLog('Error searching Flipkart product: $e', level: 'ERROR');
      return FlipkartStockResponse(
        isInStock: false,
        error: 'Search failed: ${e.toString()}',
      );
    }
  }

  /// Extract product ID from Flipkart URL
  static String? _extractProductIdFromUrl(String url) {
    try {
      // Flipkart URLs typically have format: https://www.flipkart.com/product-name/p/itm{productId}
      final uri = Uri.parse(url);

      // Check for product ID in path segments
      final pathSegments = uri.pathSegments;
      for (final segment in pathSegments) {
        if (segment.startsWith('itm')) {
          return segment;
        }
      }

      // Alternative: Check for 'pid' query parameter
      final pid = uri.queryParameters['pid'];
      if (pid != null) {
        return pid;
      }

      // Try to extract from URL patterns
      final regex = RegExp(r'/p/([^/?]+)');
      final match = regex.firstMatch(url);
      if (match != null) {
        return match.group(1);
      }

      return null;
    } catch (e) {
      debugLog('Error extracting product ID from URL: $e', level: 'ERROR');
      return null;
    }
  }

  /// Validate Flipkart affiliate credentials
  static Future<bool> validateCredentials() async {
    try {
      // Check if credentials are configured
      if (!FlipkartApiConfig.isConfigured) {
        return false;
      }

      final dio = Dio();
      dio.options.baseUrl = FlipkartApiConfig.baseUrl;

      final headers = {
        'Fk-Affiliate-Id': FlipkartApiConfig.affiliateId,
        'Fk-Affiliate-Token': FlipkartApiConfig.affiliateToken,
        'Accept': 'application/json',
      };

      final response = await dio.get(
        '/offers.json',
        queryParameters: {'count': 1},
        options: Options(headers: headers),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugLog('Flipkart credential validation failed: $e', level: 'ERROR');
      return false;
    }
  }
}

/// Response model for Flipkart stock check
class FlipkartStockResponse {
  final bool isInStock;
  final String? productTitle;
  final String? price;
  final String? availability;
  final String? error;

  FlipkartStockResponse({
    required this.isInStock,
    this.productTitle,
    this.price,
    this.availability,
    this.error,
  });

  factory FlipkartStockResponse.fromJson(Map<String, dynamic> json) {
    return FlipkartStockResponse(
      isInStock: json['isInStock'] as bool? ?? false,
      productTitle: json['productTitle'] as String?,
      price: json['price'] as String?,
      availability: json['availability'] as String?,
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isInStock': isInStock,
      'productTitle': productTitle,
      'price': price,
      'availability': availability,
      'error': error,
    };
  }

  @override
  String toString() {
    return 'FlipkartStockResponse(isInStock: $isInStock, error: $error)';
  }
}
