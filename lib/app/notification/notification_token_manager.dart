import 'package:flutter/foundation.dart';
import 'package:idzo_lite/app/notification/notification_service.dart';
import 'package:idzo_lite/app/services/cache_service.dart';

/// A utility class for managing FCM tokens.
///
/// This class provides methods for:
/// * Storing and retrieving FCM tokens
/// * Handling token refresh
/// * Sending tokens to your backend API
class NotificationTokenManager {
  // Private constructor
  NotificationTokenManager._();

  // Singleton instance
  static final NotificationTokenManager _instance =
      NotificationTokenManager._();

  // Getter for the instance
  static NotificationTokenManager get instance => _instance;

  // Constants for token storage
  static const String _tokenKey = 'fcm_token';
  static const String _tokenSentKey = 'fcm_token_sent_to_server';

  /// Initialize the token manager (iOS and Android only)
  Future<void> initialize() async {
    if (kIsWeb) {
      // Skip token management on web
      return;
    }

    // Get the token and store it
    final token = await NotificationService.instance.getToken();
    if (token != null) {
      await saveToken(token);
    }
  }

  /// Save the FCM token to local storage
  Future<void> saveToken(String token) async {
    await CacheService.instance.setValue(_tokenKey, token);
  }

  /// Get the stored FCM token
  Future<String?> getToken() async {
    return await CacheService.instance.getValue<String>(_tokenKey);
  }

  /// Mark whether the token has been sent to server
  Future<void> setTokenSentToServer(bool sent) async {
    await CacheService.instance.setValue(_tokenSentKey, sent.toString());
  }

  /// Check if token has been sent to server
  Future<bool> isTokenSentToServer() async {
    final sent = await CacheService.instance.getValue<String>(_tokenSentKey);
    return sent == 'true';
  }

  /// Send FCM token to your backend server (iOS and Android only)
  /// Update this method with your API endpoint
  Future<bool> sendTokenToServer() async {
    if (kIsWeb) {
      // Skip token sending on web
      return true;
    }

    final token = await getToken();
    if (token == null) return false;

    try {
      // TODO: Replace with your actual API call
      // Example:
      // final response = await http.post(
      //   Uri.parse('https://yourapi.com/register-device'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({
      //     'token': token,
      //     'userId': currentUserId,
      //     'platform': Platform.isAndroid ? 'android' : 'ios',
      //   }),
      // );

      // If successful:
      await setTokenSentToServer(true);
      return true;
    } catch (e) {
      await setTokenSentToServer(false);
      return false;
    }
  }

  /// Register new token and send to server
  Future<void> registerToken(String? token) async {
    if (token == null) return;

    final storedToken = await getToken();

    if (storedToken != token) {
      // Token has changed, update local storage and server
      await saveToken(token);
      await setTokenSentToServer(false);
      await sendTokenToServer();
    }
  }
}
