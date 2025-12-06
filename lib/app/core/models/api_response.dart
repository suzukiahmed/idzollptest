import 'package:idzo_lite/app/screens/orders/model/order_listing_res_mdl.dart';

/// Enhanced Network Response model with better error handling and metadata
class NetworkResponse<Data> {
  /// Whether the request was successful
  bool isSuccessful;

  /// The response data (null if request failed)
  final Data? data;

  /// User-friendly message describing the result
  final String message;

  /// HTTP status code
  final int statusCode;

  /// Raw response data for debugging and detailed error handling
  final Map<String, dynamic>? rawResponse;

  /// Timestamp when the response was created
  final DateTime timestamp;

  /// Additional metadata about the response
  final Map<String, dynamic>? metadata;

  NetworkResponse(
    this.isSuccessful,
    this.data, {
    this.message = '',
    this.statusCode = 500,
    this.rawResponse,
    DateTime? timestamp,
    this.metadata,
  }) : timestamp = timestamp ?? DateTime.now();

  /// Create a successful response
  factory NetworkResponse.success(
    Data data, {
    String message = 'Success',
    int statusCode = 200,
    Map<String, dynamic>? rawResponse,
    Map<String, dynamic>? metadata,
  }) {
    return NetworkResponse(
      true,
      data,
      message: message,
      statusCode: statusCode,
      rawResponse: rawResponse,
      metadata: metadata,
    );
  }

  /// Create a failed response
  factory NetworkResponse.failure(
    String message, {
    int statusCode = 500,
    Map<String, dynamic>? rawResponse,
    Map<String, dynamic>? metadata,
  }) {
    return NetworkResponse(
      false,
      null,
      message: message,
      statusCode: statusCode,
      rawResponse: rawResponse,
      metadata: metadata,
    );
  }

  /// Create a network error response
  factory NetworkResponse.networkError(String message) {
    return NetworkResponse(
      false,
      null,
      message: message,
      statusCode: 0,
      metadata: {'error_type': 'network'},
    );
  }

  /// Create a timeout error response
  factory NetworkResponse.timeoutError(String message) {
    return NetworkResponse(
      false,
      null,
      message: message,
      statusCode: 0,
      metadata: {'error_type': 'timeout'},
    );
  }

  /// Check if the response represents a network error
  bool get isNetworkError => statusCode == 0;

  /// Check if the response represents a client error (4xx)
  bool get isClientError => statusCode >= 400 && statusCode < 500;

  /// Check if the response represents a server error (5xx)
  bool get isServerError => statusCode >= 500;

  /// Get error type from metadata
  String? get errorType => metadata?['error_type'] as String?;

  /// Convert to a map for serialization
  Map<String, dynamic> toMap() {
    return {
      'isSuccessful': isSuccessful,
      'data': data,
      'message': message,
      'statusCode': statusCode,
      'rawResponse': rawResponse,
      'timestamp': timestamp.toIso8601String(),
      'metadata': metadata,
    };
  }

  /// Create from a map (for deserialization)
  factory NetworkResponse.fromMap(Map<String, dynamic> map) {
    return NetworkResponse(
      map['isSuccessful'] as bool,
      map['data'] as Data?,
      message: map['message'] as String? ?? '',
      statusCode: map['statusCode'] as int? ?? 500,
      rawResponse: map['rawResponse'] as Map<String, dynamic>?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() {
    return 'NetworkResponse(isSuccessful: $isSuccessful, message: $message, statusCode: $statusCode, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NetworkResponse<Data> &&
        other.isSuccessful == isSuccessful &&
        other.data == data &&
        other.message == message &&
        other.statusCode == statusCode;
  }

  @override
  int get hashCode {
    return isSuccessful.hashCode ^
        data.hashCode ^
        message.hashCode ^
        statusCode.hashCode;
  }

  NetworkResponse<OrderListingResMdl>? copyWith({required data}) {}
}
