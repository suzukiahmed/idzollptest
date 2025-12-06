/// API related constants
class ApiConstants {
  ApiConstants._();

  // Base URL - Update this to your actual API base URL
  static const String baseUrl = 'https://idzolite.idzo.in/';

  static const String baseFileUrl = 'https://idzolite.idzo.in/storage/';

  // Timeout durations
  static const Duration connectTimeout = Duration(minutes: 30);
  static const Duration receiveTimeout = Duration(minutes: 30);
  static const Duration sendTimeout = Duration(minutes: 30);

  // Error codes
  static const String networkErrorCode = 'NETWORK_ERROR';
  static const String timeoutErrorCode = 'TIMEOUT_ERROR';
  static const String serverErrorCode = 'SERVER_ERROR';
  static const String unauthorizedErrorCode = 'UNAUTHORIZED';
  static const String forbiddenErrorCode = 'FORBIDDEN';
  static const String notFoundErrorCode = 'NOT_FOUND';
  static const String validationErrorCode = 'VALIDATION_ERROR';
  static const String rateLimitErrorCode = 'RATE_LIMIT_EXCEEDED';
  static const String unknownErrorCode = 'UNKNOWN_ERROR';

  // Cache keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';
  static const String appSettingsKey = 'app_settings';

  // Request retry configuration
  static const int maxRetryAttempts = 0;
  static const Duration retryDelay = Duration(seconds: 1);
}
