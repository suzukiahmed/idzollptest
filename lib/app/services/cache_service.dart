/// This file provides caching functionality for storing and retrieving data
/// with automatic serialization/deserialization of complex objects.

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// A service that provides caching capabilities with support for various data types.
///
/// This class provides methods for:
/// * Storing and retrieving values by key
/// * Automatic serialization of complex objects
/// * Type-safe retrieval of cached values
///
/// Example usage:
/// ```dart
/// // Store a simple string
/// await CacheService.instance.setValue('simple_key', 'simple_value');
///
/// // Store a complex object
/// final user = User(id: 1, name: 'John');
/// await CacheService.instance.setValue('user', user);
///
/// // Retrieve values
/// final String? simpleValue = await CacheService.instance.getValue<String>('simple_key');
/// final User? user = await CacheService.instance.getValue<User>('user', fromJson: User.fromJson);
/// ```
class CacheService {
  // Private constructor
  CacheService._();

  // Singleton instance
  static final CacheService _instance = CacheService._();

  // Getter for the instance
  static CacheService get instance => _instance;

  // SharedPreferences instance cache
  SharedPreferences? _prefs;

  /// Type marker for cache entries to help with deserialization
  static const String _typeKey = 'type';
  static const String _valueKey = 'value';
  static const String _stringType = 'string';
  static const String _jsonType = 'json';

  /// Initializes the cache service by obtaining the SharedPreferences instance.
  ///
  /// This is automatically called by other methods when needed, but can be
  /// called manually for eager initialization.
  ///
  /// Returns a [Future<void>] that completes when initialization is done.
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Stores a value with the given key.
  ///
  /// [key] The key to store the value under.
  /// [value] The value to store. Can be a simple string or a complex object.
  ///
  /// Returns a [Future<bool>] that completes with the success of the operation.
  Future<bool> setValue<T>(String key, T value) async {
    await init();
    final prefs = _prefs!;

    // Handle different value types
    if (value is String) {
      final data = {_typeKey: _stringType, _valueKey: value};
      return await prefs.setString(key, jsonEncode(data));
    } else {
      try {
        final dynamic dynamicValue = value;
        final Map<String, dynamic> jsonData = dynamicValue.toJson();
        final data = {_typeKey: _jsonType, _valueKey: jsonData};
        return await prefs.setString(key, jsonEncode(data));
      } catch (e) {
        throw Exception('The value of type ${T.toString()} does not have a valid toJson method.');
      }
    }
  }

  /// Retrieves a value by key.
  ///
  /// [key] The key to retrieve the value for.
  /// [fromJson] A function to convert JSON back to the original type (for complex objects).
  ///
  /// Returns a [Future<T?>] that completes with the retrieved value, or null if not found.
  Future<T?> getValue<T>(String key, {Function? fromJson}) async {
    await init();
    final String? rawData = _prefs!.getString(key);
    if (rawData == null) return null;

    try {
      final Map<String, dynamic> data = jsonDecode(rawData);
      final String type = data[_typeKey] as String;

      if (type == _stringType && T == String) {
        return data[_valueKey] as T?;
      } else if (type == _jsonType) {
        if (fromJson == null) {
          throw Exception('The fromJson parameter is required for non-String types.');
        }
        return fromJson(data[_valueKey]);
      } else {
        throw Exception('Type mismatch. Stored type is $type but requested type is ${T.toString()}.');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('Failed to parse cached value for key: $key. Error: $e');
    }
  }

  /// Removes a value by key.
  ///
  /// [key] The key to remove.
  ///
  /// Returns a [Future<bool>] that completes with the success of the operation.
  Future<bool> removeValue(String key) async {
    await init();
    return await _prefs!.remove(key);
  }

  /// Clears all cached values.
  ///
  /// Returns a [Future<bool>] that completes with the success of the operation.
  Future<bool> clearAll() async {
    await init();
    return await _prefs!.clear();
  }
}
