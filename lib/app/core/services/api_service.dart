import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:idzo_lite/app/core/constants/api_constants.dart';
import 'package:idzo_lite/app/core/models/api_response.dart';
import 'package:idzo_lite/app/core/utils/helpers/log_helper.dart';

class ApiService {
  static final Dio _dio = Dio();
  static CacheOptions? _cacheOptions;
  static String? _currentToken;
  static bool _isInitialized = false;

  // Private constructor to prevent instantiation
  ApiService._();

  /// Initialize the Dio instance with interceptors and caching
  static Future<void> initialize({
    String? authToken,
    String? baseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    bool enableCaching = true,
    bool enableRetry = true,
  }) async {
    if (_isInitialized) return;

    _currentToken = authToken;

    // Configure base options with API constants
    _dio.options = BaseOptions(
      baseUrl: baseUrl ?? ApiConstants.baseUrl,
      connectTimeout: connectTimeout ?? ApiConstants.connectTimeout,
      receiveTimeout: receiveTimeout ?? ApiConstants.receiveTimeout,
      sendTimeout: sendTimeout ?? ApiConstants.sendTimeout,
      validateStatus: (status) => status != null && status < 500,
    );

    // Setup cache options if enabled
    if (enableCaching) {
      await _setupCaching();
    }

    // Setup interceptors
    _setupInterceptors(enableRetry);

    _isInitialized = true;
    debugLog("ApiService initialized successfully", level: "INFO");
  }

  /// Setup caching configuration
  static Future<void> _setupCaching() async {
    _cacheOptions = CacheOptions(
      store: MemCacheStore(maxSize: 10485760), // 10MB cache
      policy: CachePolicy.request,
      maxStale: const Duration(hours: 24),
      priority: CachePriority.high,
      cipher: null,
      keyBuilder: CacheOptions.defaultCacheKeyBuilder,
      allowPostMethod: false,
    );

    _dio.interceptors.add(DioCacheInterceptor(options: _cacheOptions!));
  }

  /// Setup all interceptors
  static void _setupInterceptors(bool enableRetry) {
    // Clear existing interceptors
    _dio.interceptors.clear();

    // Add cache interceptor if enabled
    if (_cacheOptions != null) {
      _dio.interceptors.add(DioCacheInterceptor(options: _cacheOptions!));
    }

    // Add auth interceptor
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add auth token if available
          if (_currentToken != null) {
            options.headers['Authorization'] = 'Bearer $_currentToken';
          }

          // Log request details
          debugLog("Request: ${options.method} ${options.uri}", level: "INFO");
          debugLog("Headers: ${options.headers}", level: "DEBUG");
          if (options.data != null) {
            debugLog("Data: ${options.data}", level: "DEBUG");
          }
          if (options.queryParameters.isNotEmpty) {
            debugLog(
              "Query Parameters: ${options.queryParameters}",
              level: "DEBUG",
            );
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          // Log response details
          debugLog(
            "Response: ${response.statusCode} ${response.requestOptions.uri}",
            level: "INFO",
          );
          debugLog("Response Data: ${response.data}", level: "DEBUG");
          handler.next(response);
        },
        onError: (DioException error, handler) {
          // Log error details
          debugLog(
            "Error: ${error.message} for ${error.requestOptions.uri}",
            level: "ERROR",
          );
          if (error.response != null) {
            debugLog("Error Response: ${error.response?.data}", level: "ERROR");
          }
          handler.next(error);
        },
      ),
    );

    // Add retry interceptor if enabled
    if (enableRetry) {
      _dio.interceptors.add(_createRetryInterceptor());
    }
  }

  /// Create retry interceptor for failed requests
  static InterceptorsWrapper _createRetryInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        final shouldRetry = _shouldRetryRequest(error);

        if (shouldRetry) {
          final retryCount =
              error.requestOptions.extra['retry_count'] as int? ?? 0;

          if (retryCount < ApiConstants.maxRetryAttempts) {
            error.requestOptions.extra['retry_count'] = retryCount + 1;

            // Calculate delay with exponential backoff
            final delay = ApiConstants.retryDelay * (retryCount + 1);
            await Future.delayed(delay);

            debugLog(
              "Retrying request (attempt ${retryCount + 1}/${ApiConstants.maxRetryAttempts}): ${error.requestOptions.uri}",
              level: "INFO",
            );

            try {
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (e) {
              // If retry fails, continue with original error
              debugLog("Retry failed: $e", level: "ERROR");
            }
          }
        }

        handler.next(error);
      },
    );
  }

  /// Determine if a request should be retried
  static bool _shouldRetryRequest(DioException error) {
    // Don't retry on client errors (4xx)
    if (error.response?.statusCode != null &&
        error.response!.statusCode! >= 400 &&
        error.response!.statusCode! < 500) {
      return false;
    }

    // Retry on network errors, timeouts, and server errors
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError ||
        (error.response?.statusCode != null &&
            error.response!.statusCode! >= 500);
  }

  /// Update auth token
  static void updateToken(String? token) {
    _currentToken = token;
    debugLog("Auth token updated", level: "INFO");
  }

  /// Clear auth token
  static void clearToken() {
    _currentToken = null;
    debugLog("Auth token cleared", level: "INFO");
  }

  /// Check if the device is connected to the internet using web-compatible method
  static Future<bool> isConnected() async {
    try {
      if (kIsWeb) {
        // For web platforms, use HTTP request to check connectivity
        return await _checkWebConnectivity();
      } else {
        // For mobile platforms, use socket-based detection
        return await _checkMobileConnectivity();
      }
    } catch (e) {
      debugLog("Network connectivity check failed: $e", level: "ERROR");
      return false;
    }
  }

  /// Web-compatible connectivity check using HTTP requests
  static Future<bool> _checkWebConnectivity() async {
    try {
      final testUrls = [
        'https://www.google.com/favicon.ico',
        'https://www.cloudflare.com/favicon.ico',
      ];

      for (final url in testUrls) {
        try {
          final dio = Dio();
          dio.options.connectTimeout = const Duration(seconds: 3);
          dio.options.receiveTimeout = const Duration(seconds: 3);

          final response = await dio.head(url);
          if (response.statusCode != null && response.statusCode! < 400) {
            debugLog("Web connectivity confirmed via $url", level: "DEBUG");
            return true;
          }
        } catch (e) {
          debugLog("Failed to connect to $url: $e", level: "DEBUG");
          continue;
        }
      }

      debugLog("No web connectivity detected", level: "WARNING");
      return false;
    } catch (e) {
      debugLog("Web connectivity check failed: $e", level: "ERROR");
      return false;
    }
  }

  /// Mobile connectivity check using socket-based detection
  static Future<bool> _checkMobileConnectivity() async {
    try {
      // Try to connect to multiple reliable hosts for better accuracy
      const hosts = [
        'google.com',
        'cloudflare.com',
        '8.8.8.8', // Google DNS
      ];

      for (final host in hosts) {
        try {
          final result = await InternetAddress.lookup(
            host,
          ).timeout(const Duration(seconds: 3));

          if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
            debugLog(
              "Network connectivity confirmed via $host",
              level: "DEBUG",
            );
            return true;
          }
        } on SocketException catch (_) {
          debugLog("Failed to connect to $host", level: "DEBUG");
          continue;
        } on TimeoutException catch (_) {
          debugLog("Timeout connecting to $host", level: "DEBUG");
          continue;
        }
      }

      debugLog("No network connectivity detected", level: "WARNING");
      return false;
    } catch (e) {
      debugLog("Network connectivity check failed: $e", level: "ERROR");
      return false;
    }
  }

  /// Get network status with detailed information using platform-appropriate detection
  static Future<Map<String, dynamic>> getNetworkStatus() async {
    final isConnected = await ApiService.isConnected();

    // Test connection speed to different hosts
    Map<String, int?> hostLatencies = {};

    if (isConnected) {
      if (kIsWeb) {
        // For web, test HTTP request latencies
        final testUrls = [
          'https://www.google.com/favicon.ico',
          'https://www.cloudflare.com/favicon.ico',
        ];

        for (final url in testUrls) {
          try {
            final stopwatch = Stopwatch()..start();
            final dio = Dio();
            dio.options.connectTimeout = const Duration(seconds: 2);
            dio.options.receiveTimeout = const Duration(seconds: 2);

            await dio.head(url);
            stopwatch.stop();

            hostLatencies[url] = stopwatch.elapsedMilliseconds;
          } catch (e) {
            hostLatencies[url] = null;
          }
        }
      } else {
        // For mobile, use socket-based detection
        const testHosts = ['google.com', 'cloudflare.com'];

        for (final host in testHosts) {
          try {
            final stopwatch = Stopwatch()..start();
            final result = await InternetAddress.lookup(
              host,
            ).timeout(const Duration(seconds: 2));
            stopwatch.stop();

            if (result.isNotEmpty) {
              hostLatencies[host] = stopwatch.elapsedMilliseconds;
            }
          } catch (e) {
            hostLatencies[host] = null;
          }
        }
      }
    }

    final validLatencies = hostLatencies.values
        .where((latency) => latency != null)
        .map((latency) => latency!);

    return {
      'isConnected': isConnected,
      'hostLatencies': hostLatencies,
      'averageLatency': validLatencies.isNotEmpty
          ? validLatencies.fold<double>(0, (sum, latency) => sum + latency) /
              validLatencies.length
          : null,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
      'method': kIsWeb ? 'http_based' : 'socket_based',
    };
  }

  /// Force-refresh cache for a specific endpoint
  static Future<void> invalidateCache(String endpoint) async {
    try {
      if (_cacheOptions?.store != null) {
        final key = endpoint; // Use simple endpoint as key for now
        await _cacheOptions!.store!.delete(key);
        debugLog("Cache invalidated for endpoint: $endpoint", level: "INFO");
      }
    } catch (e) {
      debugLog("Failed to invalidate cache for $endpoint: $e", level: "ERROR");
    }
  }

  /// Clear all cached data
  static Future<void> clearAllCache() async {
    try {
      if (_cacheOptions?.store != null) {
        await _cacheOptions!.store!.clean();
        debugLog("All cache cleared", level: "INFO");
      }
    } catch (e) {
      debugLog("Failed to clear cache: $e", level: "ERROR");
    }
  }

  /// Get cache information
  static Future<Map<String, dynamic>> getCacheInfo() async {
    try {
      if (_cacheOptions?.store != null) {
        // For MemCacheStore, we can't get exact size, but we can provide basic info
        return {
          'cacheEnabled': true,
          'maxSize': '10MB',
          'policy': _cacheOptions!.policy.toString(),
          'maxStale': _cacheOptions!.maxStale.toString(),
        };
      }
      return {'cacheEnabled': false};
    } catch (e) {
      debugLog("Failed to get cache info: $e", level: "ERROR");
      return {'cacheEnabled': false, 'error': e.toString()};
    }
  }

  /// Download a file from a URL to a local path with enhanced error handling
  static Future<NetworkResponse<String>> downloadFile({
    required String url,
    required String savePath,
    Function(int, int)? onReceiveProgress,
    CancelToken? cancelToken,
    Map<String, String>? headers,
  }) async {
    try {
      // Ensure we're initialized
      if (!_isInitialized) {
        await initialize();
      }

      // Check connectivity
      if (!await isConnected()) {
        return NetworkResponse(false, null, message: 'No internet connection');
      }

      // Validate URL
      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasAbsolutePath) {
        return NetworkResponse(false, null, message: 'Invalid URL format');
      }

      // Create directory if it doesn't exist
      final file = File(savePath);
      await file.parent.create(recursive: true);

      final stopwatch = Stopwatch()..start();

      final response = await _dio.download(
        url,
        savePath,
        onReceiveProgress: onReceiveProgress,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      );

      stopwatch.stop();
      debugLog(
        "File Download Latency: ${stopwatch.elapsedMilliseconds}ms for $url",
        level: "INFO",
      );

      if (response.statusCode == 200) {
        // Verify file was actually downloaded
        if (await file.exists() && await file.length() > 0) {
          return NetworkResponse(
            true,
            savePath,
            message: "File downloaded successfully",
            statusCode: response.statusCode ?? 200,
          );
        } else {
          return NetworkResponse(
            false,
            null,
            message: "File download failed: File not created or empty",
          );
        }
      } else {
        return NetworkResponse(
          false,
          null,
          message: "Download failed with status: ${response.statusCode}",
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      debugLog("Download error: $e", level: "ERROR");
      return NetworkResponse(false, null, message: "Download failed: $e");
    }
  }

  /// Upload a file to the server with enhanced validation and error handling
  static Future<NetworkResponse<T>> uploadFile<T>({
    required String endpoint,
    required File? file,
    required String? fieldName,
    File? file2,
    String? fieldName2,
    File? file3,
    String? fieldName3,
    Map<String, dynamic>? extraData,
    required T Function(Map<String, dynamic>) fromJson,
    Function(int, int)? onSendProgress,
    CancelToken? cancelToken,
    Map<String, String>? headers,
    List<String>? allowedExtensions,
    int? maxFileSizeBytes,
  }) async {
    try {
      // Ensure we're initialized
      if (!_isInitialized) {
        await initialize();
      }

      // Check connectivity
      if (!await isConnected()) {
        return NetworkResponse(false, null, message: 'No internet connection');
      }

      // Collect all files to validate - at least one file must be provided
      final filesToValidate = <File>[];
      if (file != null) filesToValidate.add(file);
      if (file2 != null) filesToValidate.add(file2);
      if (file3 != null) filesToValidate.add(file3);

      // Ensure at least one file is provided
      if (filesToValidate.isEmpty) {
        return NetworkResponse(false, null,
            message: 'At least one file must be provided');
      }

      // Validate that files have corresponding field names
      if (file != null && fieldName == null) {
        return NetworkResponse(false, null,
            message: 'Field name is required when file is provided');
      }
      if (file2 != null && fieldName2 == null) {
        return NetworkResponse(false, null,
            message: 'Field name2 is required when file2 is provided');
      }
      if (file3 != null && fieldName3 == null) {
        return NetworkResponse(false, null,
            message: 'Field name3 is required when file3 is provided');
      }

      // Validate all files exist
      for (int i = 0; i < filesToValidate.length; i++) {
        final currentFile = filesToValidate[i];
        if (!await currentFile.exists()) {
          return NetworkResponse(false, null,
              message: 'File ${i + 1} does not exist');
        }
      }

      // Validate file sizes if specified
      if (maxFileSizeBytes != null) {
        for (int i = 0; i < filesToValidate.length; i++) {
          final currentFile = filesToValidate[i];
          final fileSize = await currentFile.length();
          if (fileSize > maxFileSizeBytes) {
            return NetworkResponse(
              false,
              null,
              message:
                  'File ${i + 1} size exceeds maximum allowed size (${maxFileSizeBytes} bytes)',
            );
          }
        }
      }

      // Validate file extensions if specified
      if (allowedExtensions != null) {
        for (int i = 0; i < filesToValidate.length; i++) {
          final currentFile = filesToValidate[i];
          final extension = currentFile.path.split('.').last.toLowerCase();
          if (!allowedExtensions.contains(extension)) {
            return NetworkResponse(
              false,
              null,
              message:
                  'File ${i + 1} type not allowed. Allowed types: ${allowedExtensions.join(', ')}',
            );
          }
        }
      }

      // Create form data with all files
      final formDataMap = <String, dynamic>{
        ...?extraData,
      };

      // Add first file if provided
      if (file != null && fieldName != null) {
        formDataMap[fieldName] = await MultipartFile.fromFile(
          file.path,
          filename: file.path.split('/').last,
        );
      }

      // Add second file if provided
      if (file2 != null && fieldName2 != null) {
        formDataMap[fieldName2] = await MultipartFile.fromFile(
          file2.path,
          filename: file2.path.split('/').last,
        );
      }

      // Add third file if provided
      if (file3 != null && fieldName3 != null) {
        formDataMap[fieldName3] = await MultipartFile.fromFile(
          file3.path,
          filename: file3.path.split('/').last,
        );
      }

      final formData = FormData.fromMap(formDataMap);

      final stopwatch = Stopwatch()..start();

      final response = await _dio.post(
        endpoint,
        data: formData,
        onSendProgress: onSendProgress,
        cancelToken: cancelToken,
        options: Options(headers: headers),
      );

      stopwatch.stop();

      // Create file list for logging
      final fileList = <String>[];
      if (file != null) fileList.add(file.path);
      if (file2 != null) fileList.add(file2.path);
      if (file3 != null) fileList.add(file3.path);

      debugLog(
        "File Upload Latency: ${stopwatch.elapsedMilliseconds}ms for POST $endpoint (${fileList.length} files: ${fileList.join(', ')})",
        level: "COMPLETE",
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.data is Map<String, dynamic>) {
          final responseData = response.data as Map<String, dynamic>;
          final parsedData = fromJson(responseData);
          return NetworkResponse(
            true,
            parsedData,
            message: "Upload successful",
            statusCode: response.statusCode ?? 200,
          );
        } else {
          return NetworkResponse(
            false,
            null,
            message: 'Invalid response format from server',
            statusCode: response.statusCode ?? 500,
          );
        }
      } else {
        return NetworkResponse(
          false,
          null,
          message: response.data['message'] as String? ?? 'Upload failed',
          rawResponse: response.data is Map<String, dynamic>
              ? response.data as Map<String, dynamic>
              : {},
          statusCode: response.statusCode ?? 500,
        );
      }
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      debugLog("Upload error: $e", level: "ERROR");
      return NetworkResponse(false, null, message: "Upload failed: $e");
    }
  }

  /// Generic API Request Method with enhanced features
  static Future<NetworkResponse<T>> makeRequest<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool encodeJson = false,
    bool useCache = false,
    bool forceRefresh = false,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    int successStatus = 200,
    bool isFormData = false,
    Map<String, String?>? headers,
    Function(int, int)? onSendProgress,
    Function(int, int)? onReceiveProgress,
    Duration? timeout,
    bool validateResponse = true,
  }) async {
    try {
      // Ensure we're initialized
      if (!_isInitialized) {
        await initialize();
      }

      // Check internet connectivity first
      if (!await isConnected()) {
        return NetworkResponse(
          false,
          null,
          message: 'No internet connection',
          statusCode: 0,
        );
      }

      // Validate endpoint
      if (endpoint.isEmpty) {
        return NetworkResponse(
          false,
          null,
          message: 'Endpoint cannot be empty',
          statusCode: 400,
        );
      }

      // Set additional headers if provided
      final requestHeaders = <String, dynamic>{..._dio.options.headers};
      if (headers != null) {
        requestHeaders.addAll(headers);
      }

      // Set cache options if needed
      final cacheOptions = useCache && _cacheOptions != null
          ? _cacheOptions!.copyWith(
              policy: forceRefresh
                  ? CachePolicy.refreshForceCache
                  : CachePolicy.request,
            )
          : null;

      final options = Options(
        headers: requestHeaders,
        sendTimeout: timeout ?? _dio.options.sendTimeout,
        receiveTimeout: timeout ?? _dio.options.receiveTimeout,
      );

      if (cacheOptions != null) {
        options.extra = {...options.extra ?? {}, ...cacheOptions.toExtra()};
      }

      // Prepare request data
      dynamic requestData;
      if (body != null) {
        if (isFormData) {
          requestData = FormData.fromMap(body);
        } else if (encodeJson) {
          requestData = jsonEncode(body);
          requestHeaders['Content-Type'] = 'application/json';
        } else {
          requestData = body;
        }
      }

      final stopwatch = Stopwatch()..start();
      Response response;

      // Handle different HTTP methods with proper validation
      switch (method.toUpperCase()) {
        case 'GET':
          response = await _dio.get(
            endpoint,
            queryParameters: queryParameters,
            cancelToken: cancelToken,
            options: options,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'POST':
          response = await _dio.post(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'PUT':
          response = await _dio.put(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'PATCH':
          response = await _dio.patch(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'DELETE':
          response = await _dio.delete(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
          );
          break;
        default:
          throw UnsupportedError('HTTP method $method is not supported');
      }

      stopwatch.stop();
      debugLog(
        "Request Latency: ${stopwatch.elapsedMilliseconds}ms for ${method.toUpperCase()} $endpoint",
        level: "COMPLETE",
      );

      // Enhanced response handling
      return _processResponse<T>(
        response,
        fromJson,
        successStatus,
        method,
        validateResponse,
      );
    } on SocketException catch (e) {
      return _handleNetworkError(e);
    } on TimeoutException catch (e) {
      return _handleNetworkError(e);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      debugLog('Unexpected error in makeRequest: $e', level: "ERROR");
      return NetworkResponse(
        false,
        null,
        message: 'Unexpected error ${kDebugMode ? ": $e" : ""}',
        statusCode: 500,
      );
    }
  }

  /// Process response with enhanced validation
  static NetworkResponse<T> _processResponse<T>(
    Response response,
    T Function(Map<String, dynamic>) fromJson,
    int successStatus,
    String method,
    bool validateResponse,
  ) {
    try {
      // Check status code
      if (response.statusCode != successStatus) {
        return _handleErrorResponse(response);
      }

      debugLog("Response Data: ${response.data}", level: "COMPLETE");

      // Handle DELETE requests (usually no content)
      if (method.toUpperCase() == 'DELETE') {
        return NetworkResponse(
          true,
          null,
          message: "Success",
          statusCode: response.statusCode ?? 200,
        );
      }

      // Validate response data structure
      if (validateResponse && response.data == null) {
        return NetworkResponse(
          false,
          null,
          message: 'Empty response from server',
          statusCode: response.statusCode ?? 500,
        );
      }

      if (response.data is Map<String, dynamic>) {
        final responseData = response.data as Map<String, dynamic>;

        try {
          final parsedData = fromJson(responseData);
          return NetworkResponse(
            true,
            parsedData,
            message: "Success",
            statusCode: response.statusCode ?? 200,
            rawResponse: responseData,
          );
        } catch (parseError) {
          debugLog("JSON parsing error: $parseError", level: "ERROR");
          return NetworkResponse(
            false,
            null,
            message: 'Failed to parse response data',
            statusCode: response.statusCode ?? 500,
            rawResponse: responseData,
          );
        }
      } else {
        return NetworkResponse(
          false,
          null,
          message: 'Invalid response format from server',
          statusCode: response.statusCode ?? 500,
          rawResponse: {'data': response.data},
        );
      }
    } catch (e) {
      debugLog("Error processing response: $e", level: "ERROR");
      return NetworkResponse(
        false,
        null,
        message: 'Error processing server response',
        statusCode: response.statusCode ?? 500,
      );
    }
  }

  /// Enhanced List Response API Request Method
  static Future<NetworkResponse<List<T>>> makeListRequest<T>({
    required String endpoint,
    required String method,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool useCache = false,
    bool forceRefresh = false,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    int successStatus = 200,
    bool isFormData = false,
    Map<String, String?>? headers,
    Function(int, int)? onSendProgress,
    Function(int, int)? onReceiveProgress,
    Duration? timeout,
    String?
        dataKey, // Key to extract list from response (e.g., 'data', 'items')
    bool validateItems = true,
  }) async {
    try {
      // Ensure we're initialized
      if (!_isInitialized) {
        await initialize();
      }

      // Check internet connectivity first
      if (!await isConnected()) {
        return NetworkResponse(
          false,
          null,
          message: 'No internet connection',
          statusCode: 0,
        );
      }

      // Validate endpoint
      if (endpoint.isEmpty) {
        return NetworkResponse(
          false,
          null,
          message: 'Endpoint cannot be empty',
          statusCode: 400,
        );
      }

      // Set headers
      final requestHeaders = <String, dynamic>{..._dio.options.headers};
      if (headers != null) {
        requestHeaders.addAll(headers);
      }

      // Set cache options if needed
      final cacheOptions = useCache && _cacheOptions != null
          ? _cacheOptions!.copyWith(
              policy: forceRefresh
                  ? CachePolicy.refreshForceCache
                  : CachePolicy.request,
            )
          : null;

      final options = Options(
        headers: requestHeaders,
        sendTimeout: timeout ?? _dio.options.sendTimeout,
        receiveTimeout: timeout ?? _dio.options.receiveTimeout,
      );

      if (cacheOptions != null) {
        options.extra = {...options.extra ?? {}, ...cacheOptions.toExtra()};
      }

      // Prepare request data
      dynamic requestData;
      if (body != null) {
        requestData = isFormData ? FormData.fromMap(body) : body;
      }

      final stopwatch = Stopwatch()..start();
      Response response;

      // Handle different HTTP methods
      switch (method.toUpperCase()) {
        case 'GET':
          response = await _dio.get(
            endpoint,
            queryParameters: queryParameters,
            cancelToken: cancelToken,
            options: options,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'POST':
          response = await _dio.post(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        case 'PUT':
          response = await _dio.put(
            endpoint,
            queryParameters: queryParameters,
            data: requestData,
            cancelToken: cancelToken,
            options: options,
            onSendProgress: onSendProgress,
            onReceiveProgress: onReceiveProgress,
          );
          break;
        default:
          throw UnsupportedError(
            'HTTP method $method is not supported for list requests',
          );
      }

      stopwatch.stop();
      debugLog(
        "List Request Latency: ${stopwatch.elapsedMilliseconds}ms for ${method.toUpperCase()} $endpoint",
        level: "COMPLETE",
      );

      // Enhanced list response processing
      return _processListResponse<T>(
        response,
        fromJson,
        successStatus,
        dataKey,
        validateItems,
      );
    } on SocketException catch (e) {
      return _handleNetworkError(e);
    } on TimeoutException catch (e) {
      return _handleNetworkError(e);
    } on DioException catch (e) {
      return _handleDioError(e);
    } catch (e) {
      debugLog('Unexpected error in makeListRequest: $e', level: "ERROR");
      return NetworkResponse(
        false,
        null,
        message: 'Unexpected error: ${kDebugMode ? e.toString() : ""}',
        statusCode: 500,
      );
    }
  }

  /// Process list response with enhanced validation and error handling
  static NetworkResponse<List<T>> _processListResponse<T>(
    Response response,
    T Function(Map<String, dynamic>) fromJson,
    int successStatus,
    String? dataKey,
    bool validateItems,
  ) {
    try {
      // Check status code
      if (response.statusCode != successStatus) {
        return _handleErrorResponse(response);
      }

      final responseData = response.data;
      debugLog("List Response Data: $responseData", level: "COMPLETE");

      if (responseData == null) {
        return NetworkResponse(
          false,
          null,
          message: 'Empty response from server',
          statusCode: response.statusCode ?? 500,
        );
      }

      List<dynamic>? dataList;

      // Extract list from different response formats
      if (responseData is List) {
        dataList = responseData;
      } else if (responseData is Map<String, dynamic>) {
        if (dataKey != null && responseData.containsKey(dataKey)) {
          final extractedData = responseData[dataKey];
          if (extractedData is List) {
            dataList = extractedData;
          } else {
            return NetworkResponse(
              false,
              null,
              message:
                  'Expected list but found ${extractedData.runtimeType} in key "$dataKey"',
              rawResponse: responseData,
              statusCode: response.statusCode ?? 500,
            );
          }
        } else if (responseData.containsKey('data')) {
          final extractedData = responseData['data'];
          if (extractedData is List) {
            dataList = extractedData;
          } else {
            return NetworkResponse(
              false,
              null,
              message:
                  'Expected list but found ${extractedData.runtimeType} in "data" field',
              rawResponse: responseData,
              statusCode: response.statusCode ?? 500,
            );
          }
        } else {
          return NetworkResponse(
            false,
            null,
            message:
                'No list data found in response. Available keys: ${responseData.keys.join(', ')}',
            rawResponse: responseData,
            statusCode: response.statusCode ?? 500,
          );
        }
      } else {
        return NetworkResponse(
          false,
          null,
          message: 'Unexpected response format: ${responseData.runtimeType}',
          rawResponse: {'data': responseData},
          statusCode: response.statusCode ?? 500,
        );
      }

      // Parse the list items
      final List<T> parsedData = [];
      for (int i = 0; i < dataList.length; i++) {
        final item = dataList[i];

        if (validateItems && item is! Map<String, dynamic>) {
          debugLog(
            "Invalid item at index $i: expected Map<String, dynamic>, got ${item.runtimeType}",
            level: "WARNING",
          );
          continue; // Skip invalid items instead of failing
        }

        try {
          final parsedItem = fromJson(item as Map<String, dynamic>);
          parsedData.add(parsedItem);
        } catch (parseError) {
          debugLog(
            "Failed to parse item at index $i: $parseError",
            level: validateItems ? "WARNING" : "ERROR",
          );

          if (validateItems) {
            continue; // Skip invalid items
          } else {
            throw parseError; // Fail fast if validation is disabled
          }
        }
      }

      return NetworkResponse(
        true,
        parsedData,
        message: "Success (${parsedData.length} items)",
        statusCode: response.statusCode ?? 200,
        rawResponse: responseData is Map<String, dynamic>
            ? responseData
            : {'data': responseData},
      );
    } catch (e) {
      debugLog("Error processing list response: $e", level: "ERROR");
      return NetworkResponse(
        false,
        null,
        message: 'Error processing server response: ${e.toString()}',
        statusCode: response.statusCode ?? 500,
      );
    }
  }

  /// Enhanced Dio error handler with detailed error mapping
  static NetworkResponse<T> _handleDioError<T>(DioException e) {
    debugLog("Handling DioException: ${e.type} - ${e.message}", level: "ERROR");

    // Handle cancellation
    if (e.type == DioExceptionType.cancel) {
      return NetworkResponse(
        false,
        null,
        message: "Request was canceled",
        statusCode: 0,
      );
    }

    // Handle timeout errors
    if (e.type == DioExceptionType.connectionTimeout) {
      return NetworkResponse(
        false,
        null,
        message: 'Connection timeout. Please check your internet connection.',
        statusCode: 0,
      );
    }

    if (e.type == DioExceptionType.sendTimeout) {
      return NetworkResponse(
        false,
        null,
        message: 'Request timeout. The server took too long to respond.',
        statusCode: 0,
      );
    }

    if (e.type == DioExceptionType.receiveTimeout) {
      return NetworkResponse(
        false,
        null,
        message: 'Response timeout. The server response was incomplete.',
        statusCode: 0,
      );
    }

    // Handle connection errors
    if (e.type == DioExceptionType.connectionError) {
      return NetworkResponse(
        false,
        null,
        message: 'Connection failed. Please check your internet connection.',
        statusCode: 0,
      );
    }

    // Handle bad response errors with detailed status code handling
    if (e.type == DioExceptionType.badResponse && e.response != null) {
      return _handleHttpError<T>(e.response!);
    }

    // Handle unknown/other errors
    return NetworkResponse(
      false,
      null,
      message: 'Network error: ${e.message ?? "Unknown error occurred"}',
      statusCode: e.response?.statusCode ?? 0,
    );
  }

  /// Handle HTTP status code errors with detailed responses
  static NetworkResponse<T> _handleHttpError<T>(Response response) {
    final statusCode = response.statusCode ?? 0;
    Map<String, dynamic>? errorData;

    try {
      errorData = response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : null;
    } catch (e) {
      debugLog("Failed to parse error response data: $e", level: "WARNING");
    }

    final serverMessage = errorData?['message'] as String?;
    final errors = errorData?['errors'] as Map<String, dynamic>?;

    switch (statusCode) {
      case 400:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Bad request: Invalid data provided',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 401:
        // Clear token on unauthorized
        clearToken();
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Unauthorized: Please login again',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 403:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Access denied: Insufficient permissions',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 404:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Resource not found',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 409:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Conflict: Resource already exists',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 422:
        String validationMessage = serverMessage ?? 'Validation error';

        // Enhanced validation error handling
        if (errors != null) {
          final fieldErrors = <String>[];
          errors.forEach((field, messages) {
            if (messages is List) {
              fieldErrors.add('$field: ${messages.join(', ')}');
            } else {
              fieldErrors.add('$field: $messages');
            }
          });

          if (fieldErrors.isNotEmpty) {
            validationMessage = fieldErrors.join('; ');
          }
        }

        return NetworkResponse(
          false,
          null,
          message: validationMessage,
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 429:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Too many requests: Please try again later',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 500:
        return NetworkResponse(
          false,
          null,
          message:
              serverMessage ?? 'Internal server error: Please try again later',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 501:
        return NetworkResponse(
          false,
          null,
          message: serverMessage ?? 'Service not implemented',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 502:
        return NetworkResponse(
          false,
          null,
          message:
              serverMessage ?? 'Bad gateway: Server is temporarily unavailable',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 503:
        return NetworkResponse(
          false,
          null,
          message:
              serverMessage ?? 'Service unavailable: Please try again later',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      case 504:
        return NetworkResponse(
          false,
          null,
          message:
              serverMessage ?? 'Gateway timeout: Server response was too slow',
          statusCode: statusCode,
          rawResponse: errorData ?? {},
        );

      default:
        if (statusCode >= 400 && statusCode < 500) {
          return NetworkResponse(
            false,
            null,
            message: serverMessage ?? 'Client error (${statusCode})',
            statusCode: statusCode,
            rawResponse: errorData ?? {},
          );
        } else if (statusCode >= 500) {
          return NetworkResponse(
            false,
            null,
            message: serverMessage ??
                'Server error (${statusCode}): Please try again later',
            statusCode: statusCode,
            rawResponse: errorData ?? {},
          );
        } else {
          return NetworkResponse(
            false,
            null,
            message: serverMessage ?? 'Unexpected response (${statusCode})',
            statusCode: statusCode,
            rawResponse: errorData ?? {},
          );
        }
    }
  }

  /// Enhanced error response handler
  static NetworkResponse<T> _handleErrorResponse<T>(Response response) {
    return _handleHttpError<T>(response);
  }

  // Enhanced convenience methods for common API requests

  /// Makes a GET request with enhanced options
  static Future<NetworkResponse<T>> get<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    bool useCache = true,
    bool forceRefresh = false,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String?>? headers,
    Duration? timeout,
    bool validateResponse = true,
  }) {
    return makeRequest<T>(
      endpoint: endpoint,
      method: 'GET',
      queryParameters: queryParameters,
      useCache: useCache,
      successStatus: 200,
      forceRefresh: forceRefresh,
      fromJson: fromJson,
      cancelToken: cancelToken,
      headers: headers,
      timeout: timeout,
      validateResponse: validateResponse,
    );
  }

  /// Makes a POST request with enhanced options
  static Future<NetworkResponse<T>> post<T>({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool encodeJson = true,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String?>? headers,
    bool isFormData = false,
    Function(int, int)? onSendProgress,
    Duration? timeout,
    bool validateResponse = true,
    int? successStatus,
  }) {
    return makeRequest<T>(
      endpoint: endpoint,
      method: 'POST',
      successStatus: successStatus ?? 201,
      body: body,
      queryParameters: queryParameters,
      encodeJson: encodeJson,
      fromJson: fromJson,
      cancelToken: cancelToken,
      headers: headers,
      isFormData: isFormData,
      onSendProgress: onSendProgress,
      timeout: timeout,
      validateResponse: validateResponse,
    );
  }

  /// Makes a PUT request with enhanced options
  static Future<NetworkResponse<T>> put<T>({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool encodeJson = true,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String?>? headers,
    bool isFormData = false,
    Function(int, int)? onSendProgress,
    Duration? timeout,
    bool validateResponse = true,
    int? successStatus,
  }) {
    return makeRequest<T>(
      endpoint: endpoint,
      method: 'PUT',
      body: body,
      queryParameters: queryParameters,
      encodeJson: encodeJson,
      fromJson: fromJson,
      cancelToken: cancelToken,
      successStatus: successStatus ?? 200,
      headers: headers,
      isFormData: isFormData,
      onSendProgress: onSendProgress,
      timeout: timeout,
      validateResponse: validateResponse,
    );
  }

  /// Makes a PATCH request with enhanced options
  static Future<NetworkResponse<T>> patch<T>({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    bool encodeJson = true,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String?>? headers,
    bool isFormData = false,
    Function(int, int)? onSendProgress,
    Duration? timeout,
    bool validateResponse = true,
  }) {
    return makeRequest<T>(
      endpoint: endpoint,
      method: 'PATCH',
      body: body,
      queryParameters: queryParameters,
      encodeJson: encodeJson,
      fromJson: fromJson,
      cancelToken: cancelToken,
      headers: headers,
      isFormData: isFormData,
      onSendProgress: onSendProgress,
      timeout: timeout,
      validateResponse: validateResponse,
    );
  }

  /// Makes a DELETE request with enhanced options
  static Future<NetworkResponse<dynamic>> delete({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
    Map<String, String?>? headers,
    Duration? timeout,
  }) {
    return makeRequest<dynamic>(
      endpoint: endpoint,
      method: 'DELETE',
      body: body,
      successStatus: 200,
      queryParameters: queryParameters,
      fromJson: (json) => json,
      cancelToken: cancelToken,
      headers: headers,
      timeout: timeout,
      validateResponse: false, // DELETE often returns empty responses
    );
  }

  /// Makes a GET request that returns a list with enhanced options
  static Future<NetworkResponse<List<T>>> getList<T>({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    bool useCache = true,
    bool forceRefresh = false,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String>? headers,
    Duration? timeout,
    String? dataKey,
    bool validateItems = true,
  }) {
    return makeListRequest<T>(
      endpoint: endpoint,
      method: 'GET',
      queryParameters: queryParameters,
      useCache: useCache,
      forceRefresh: forceRefresh,
      fromJson: fromJson,
      cancelToken: cancelToken,
      headers: headers,
      timeout: timeout,
      dataKey: dataKey,
      validateItems: validateItems,
    );
  }

  /// Makes a POST request that returns a list with enhanced options
  static Future<NetworkResponse<List<T>>> postList<T>({
    required String endpoint,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
    required T Function(Map<String, dynamic>) fromJson,
    CancelToken? cancelToken,
    Map<String, String>? headers,
    bool isFormData = false,
    Duration? timeout,
    String? dataKey,
    bool validateItems = true,
  }) {
    return makeListRequest<T>(
      endpoint: endpoint,
      method: 'POST',
      body: body,
      queryParameters: queryParameters,
      fromJson: fromJson,
      cancelToken: cancelToken,
      headers: headers,
      isFormData: isFormData,
      timeout: timeout,
      dataKey: dataKey,
      validateItems: validateItems,
    );
  }

  // Additional utility methods

  /// Create a cancel token for request cancellation
  static CancelToken createCancelToken() {
    return CancelToken();
  }

  /// Check if a cancel token is cancelled
  static bool isCancelled(CancelToken? token) {
    return token?.isCancelled ?? false;
  }

  /// Get service status and health information
  static Future<Map<String, dynamic>> getServiceStatus() async {
    final isOnline = await isConnected();
    final networkStatus = await getNetworkStatus();
    final cacheInfo = await getCacheInfo();
    final apiServerReachable = await canReachApiServer();

    return {
      'isInitialized': _isInitialized,
      'isOnline': isOnline,
      'apiServerReachable': apiServerReachable,
      'hasToken': _currentToken != null,
      'baseUrl': _dio.options.baseUrl,
      'network': networkStatus,
      'cache': cacheInfo,
      'timestamp': DateTime.now().toIso8601String(),
      'diagnostics': await getNetworkDiagnostics(),
    };
  }

  /// Reset the service to initial state
  static Future<void> reset() async {
    try {
      _dio.close();
      _dio.interceptors.clear();
      await clearAllCache();
      clearToken();
      _isInitialized = false;
      debugLog("ApiService reset successfully", level: "INFO");
    } catch (e) {
      debugLog("Error resetting ApiService: $e", level: "ERROR");
    }
  }

  /// Configure request/response logging level
  static void setLoggingLevel({
    bool logRequests = true,
    bool logResponses = true,
    bool logErrors = true,
    bool logResponseData = false,
  }) {
    // This would be implemented based on your debug_log_helper capabilities
    debugLog(
      "Logging configuration: requests=$logRequests, responses=$logResponses, errors=$logErrors, data=$logResponseData",
      level: "INFO",
    );
  }

  /// Test connection to a specific host with detailed timing
  static Future<Map<String, dynamic>> testHostConnection(
    String host, {
    Duration timeout = const Duration(seconds: 5),
    int port = 80,
  }) async {
    final stopwatch = Stopwatch()..start();

    try {
      // Try DNS lookup first
      final addresses = await InternetAddress.lookup(host).timeout(timeout);
      final dnsTime = stopwatch.elapsedMilliseconds;

      if (addresses.isEmpty) {
        return {
          'host': host,
          'success': false,
          'error': 'DNS resolution failed',
          'dnsTime': dnsTime,
          'connectionTime': null,
          'totalTime': dnsTime,
        };
      }

      // Try to establish socket connection
      stopwatch.reset();
      stopwatch.start();

      final socket = await Socket.connect(
        addresses.first,
        port,
        timeout: timeout,
      );

      final connectionTime = stopwatch.elapsedMilliseconds;
      await socket.close();

      stopwatch.stop();

      return {
        'host': host,
        'success': true,
        'address': addresses.first.address,
        'dnsTime': dnsTime,
        'connectionTime': connectionTime,
        'totalTime': dnsTime + connectionTime,
        'port': port,
      };
    } on SocketException catch (e) {
      stopwatch.stop();
      return {
        'host': host,
        'success': false,
        'error': 'Socket error: ${e.message}',
        'dnsTime': null,
        'connectionTime': null,
        'totalTime': stopwatch.elapsedMilliseconds,
        'socketError': e.osError?.errorCode,
      };
    } on TimeoutException catch (_) {
      stopwatch.stop();
      return {
        'host': host,
        'success': false,
        'error': 'Connection timeout',
        'dnsTime': null,
        'connectionTime': null,
        'totalTime': stopwatch.elapsedMilliseconds,
      };
    } catch (e) {
      stopwatch.stop();
      return {
        'host': host,
        'success': false,
        'error': 'Unknown error: $e',
        'dnsTime': null,
        'connectionTime': null,
        'totalTime': stopwatch.elapsedMilliseconds,
      };
    }
  }

  /// Check if we can reach the API server specifically
  static Future<bool> canReachApiServer() async {
    try {
      final baseUri = Uri.parse(_dio.options.baseUrl);
      final host = baseUri.host;
      final port = baseUri.port != 0
          ? baseUri.port
          : (baseUri.scheme == 'https' ? 443 : 80);

      final result = await testHostConnection(host, port: port);
      return result['success'] as bool;
    } catch (e) {
      debugLog("Failed to test API server connection: $e", level: "ERROR");
      return false;
    }
  }

  /// Get comprehensive network diagnostics
  static Future<Map<String, dynamic>> getNetworkDiagnostics() async {
    final diagnostics = <String, dynamic>{
      'timestamp': DateTime.now().toIso8601String(),
      'basicConnectivity': await isConnected(),
      'apiServerReachable': await canReachApiServer(),
      'hostTests': <String, dynamic>{},
    };

    // Test multiple hosts for comprehensive analysis
    const testHosts = [
      {'host': 'google.com', 'port': 80},
      {'host': 'cloudflare.com', 'port': 80},
      {'host': '8.8.8.8', 'port': 53}, // Google DNS
      {'host': '1.1.1.1', 'port': 53}, // Cloudflare DNS
    ];

    for (final hostConfig in testHosts) {
      final host = hostConfig['host'] as String;
      final port = hostConfig['port'] as int;

      diagnostics['hostTests'][host] = await testHostConnection(
        host,
        port: port,
        timeout: const Duration(seconds: 3),
      );
    }

    return diagnostics;
  }

  /// Enhanced network error handler for socket exceptions
  static NetworkResponse<T> _handleNetworkError<T>(dynamic error) {
    if (error is SocketException) {
      String message = 'Network connection failed';
      int errorCode = 0;

      // Provide more specific error messages based on OS error codes
      if (error.osError != null) {
        errorCode = error.osError!.errorCode;

        switch (errorCode) {
          case 7: // No address associated with hostname (DNS failure)
            message =
                'DNS resolution failed. Please check your internet connection.';
            break;
          case 61: // Connection refused
            message = 'Connection refused. The server may be down.';
            break;
          case 64: // Host is down
            message = 'Server is unreachable. Please try again later.';
            break;
          case 65: // No route to host
            message =
                'Network route not available. Check your internet connection.';
            break;
          case 110: // Connection timed out
            message =
                'Connection timed out. Please check your internet connection.';
            break;
          case 111: // Connection refused
            message = 'Connection refused by server.';
            break;
          default:
            message = 'Network error: ${error.message}';
        }
      }

      debugLog(
        "SocketException: ${error.message} (Error code: $errorCode)",
        level: "ERROR",
      );

      return NetworkResponse(
        false,
        null,
        message: message,
        statusCode: 0,
        rawResponse: {
          'networkError': true,
          'socketError': true,
          'errorCode': errorCode,
          'originalMessage': error.message,
        },
      );
    } else if (error is TimeoutException) {
      return NetworkResponse(
        false,
        null,
        message: 'Request timed out. Please check your internet connection.',
        statusCode: 0,
        rawResponse: {
          'networkError': true,
          'timeoutError': true,
          'originalMessage': error.message,
        },
      );
    } else {
      return NetworkResponse(
        false,
        null,
        message: 'Network error: ${error.toString()}',
        statusCode: 0,
        rawResponse: {
          'networkError': true,
          'unknownError': true,
          'originalMessage': error.toString(),
        },
      );
    }
  }
}
