/// This file contains functionality for managing user data across the application
/// and persisting user session information using CacheService.

import '../core/models/user.dart';
import 'cache_service.dart';

/// A service that manages user data and session information.
///
/// This class provides methods for:
/// * Storing and retrieving user credentials
/// * Persisting user data to cache
/// * Clearing user data on logout
///
/// Example usage:
/// ```dart
/// await UserService.instance.init();
/// print(UserService.instance.username);
/// print(UserService.instance.currentUser?.fullName);
/// ```
class UserService {
  // Private constructor
  UserService._();

  // Singleton instance
  static final UserService _instance = UserService._();

  // Getter for the instance
  static UserService get instance => _instance;

  // Store user data
  String? _username;
  String? _authId;
  User? _currentUser;

  // Cache keys
  static const String _usernameKey = 'user_username';
  static const String _authIdKey = 'user_authId';
  static const String _userKey = 'user_data';

  /// Initializes the service by loading user data from cache.
  ///
  /// This method should be called when the app starts.
  ///
  /// Returns a [Future] that completes when the initialization is done.
  Future<void> init() async {
    _username = await CacheService.instance.getValue<String>(_usernameKey);
    _authId = await CacheService.instance.getValue<String>(_authIdKey);
    _currentUser = await CacheService.instance.getValue<User>(_userKey, fromJson: User.fromJson);
  }

  /// The current user's username.
  ///
  /// Returns null if no user is logged in.
  String? get username => _username;

  /// The current user's authentication ID.
  ///
  /// Returns null if no user is logged in.
  String? get authId => _authId;

  /// The current user object containing all user information.
  ///
  /// Returns null if no user is logged in.
  User? get currentUser => _currentUser;

  /// Sets the username and persists it to cache.
  ///
  /// [username] The user's username to be stored.
  set username(String? username) {
    _username = username;
    if (username != null) {
      CacheService.instance.setValue<String>(_usernameKey, username);
    } else {
      CacheService.instance.removeValue(_usernameKey);
    }
  }

  /// Sets the authentication ID and persists it to cache.
  ///
  /// [authId] The authentication ID to be stored.
  set authId(String? authId) {
    _authId = authId;
    if (authId != null) {
      CacheService.instance.setValue<String>(_authIdKey, authId);
    } else {
      CacheService.instance.removeValue(_authIdKey);
    }
  }

  /// Sets the current user object and persists it to cache.
  ///
  /// [user] The user object to be stored.
  set currentUser(User? user) {
    _currentUser = user;
    if (user != null) {
      CacheService.instance.setValue<User>(_userKey, user);
    } else {
      CacheService.instance.removeValue(_userKey);
    }
  }

  /// Clears all user data from memory and cache.
  ///
  /// This should be called during logout.
  Future<void> clear() async {
    _username = null;
    _authId = null;
    _currentUser = null;
    await CacheService.instance.removeValue(_usernameKey);
    await CacheService.instance.removeValue(_authIdKey);
    await CacheService.instance.removeValue(_userKey);
  }
}
