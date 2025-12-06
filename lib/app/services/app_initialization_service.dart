/// This file contains functionality for managing application initialization
/// including configuration loading, environment setup, and startup tasks.

import 'dart:async';
import 'package:flutter/widgets.dart';
import 'cache_service.dart';
import 'user_service.dart';

/// Service dependency graph and initialization manager.
///
/// This class allows defining service dependencies and handles
/// optimal initialization order.
class ServiceDependencyManager {
  // Service status tracking
  final Map<String, bool> _initializedServices = {};

  // Define dependencies between services
  final Map<String, Set<String>> _dependencies = {};

  /// Registers a service with its dependencies.
  ///
  /// [serviceName] The name of the service.
  /// [dependsOn] Optional list of services this service depends on.
  void registerService(String serviceName, {List<String>? dependsOn}) {
    if (!_dependencies.containsKey(serviceName)) {
      _dependencies[serviceName] = <String>{};
    }

    if (dependsOn != null && dependsOn.isNotEmpty) {
      _dependencies[serviceName]!.addAll(dependsOn);
    }
  }

  /// Checks if a service is initialized.
  bool isInitialized(String serviceName) {
    return _initializedServices[serviceName] == true;
  }

  /// Marks a service as initialized.
  void markInitialized(String serviceName) {
    _initializedServices[serviceName] = true;
  }

  /// Resets the initialization state of a service.
  void resetService(String serviceName) {
    _initializedServices[serviceName] = false;
  }

  /// Resets all services' initialization states.
  void resetAll() {
    _initializedServices.clear();
  }

  /// Gets a list of services that must be initialized before the given service.
  List<String> getDependenciesFor(String serviceName) {
    return _dependencies[serviceName]?.toList() ?? [];
  }

  /// Gets a list of services that can be initialized in parallel
  /// (have no dependencies or all dependencies are already initialized).
  List<String> getParallelizableServices() {
    final result = <String>[];

    for (final entry in _dependencies.entries) {
      final service = entry.key;
      final dependencies = entry.value;

      // Skip already initialized services
      if (isInitialized(service)) continue;

      // Check if all dependencies are initialized
      bool allDependenciesInitialized = true;
      for (final dependency in dependencies) {
        if (!isInitialized(dependency)) {
          allDependenciesInitialized = false;
          break;
        }
      }

      if (allDependenciesInitialized) {
        result.add(service);
      }
    }

    return result;
  }
}

/// A service that handles application initialization tasks.
///
/// This class provides methods for:
/// * Coordinating the initialization of all application services
/// * Managing application configuration
/// * Providing a single entry point for app startup
/// * Supporting both sequential and parallel initialization
///
/// Example usage:
/// ```dart
/// // Initialize the app with default settings (in splash screen)
/// await AppInitializationService.instance.initialize();
///
/// // Initialize with custom options and parallel execution
/// await AppInitializationService.instance.initialize(
///   enableAnalytics: true,
///   debugMode: true,
///   useParallelInitialization: true
/// );
/// ```
class AppInitializationService {
  // Private constructor
  AppInitializationService._() {
    // Register service dependencies
    _dependencyManager.registerService('flutter_binding');
    _dependencyManager.registerService('cache', dependsOn: ['flutter_binding']);
    _dependencyManager.registerService('user', dependsOn: ['cache']);
    // Register other services and their dependencies here
  }

  // Singleton instance
  static final AppInitializationService _instance = AppInitializationService._();

  // Getter for the instance
  static AppInitializationService get instance => _instance;

  // Service dependency manager
  final ServiceDependencyManager _dependencyManager = ServiceDependencyManager();

  // Initialization state
  bool _isInitialized = false;

  // App configuration
  final Map<String, dynamic> _config = {};

  /// Whether the app has been initialized
  bool get isInitialized => _isInitialized;

  /// The current app configuration
  Map<String, dynamic> get config => Map.unmodifiable(_config);

  /// Get the initialization status of each service
  Map<String, bool> get serviceStatus => _dependencyManager._initializedServices;

  /// Initializes the application and all required services.
  ///
  /// This method should be called when the app starts, before any other operations.
  /// It initializes all dependent services in the correct order.
  ///
  /// [enableAnalytics] Whether to enable analytics tracking.
  /// [debugMode] Whether to run the app in debug mode with additional logging.
  /// [customConfig] Optional custom configuration to override defaults.
  /// [useParallelInitialization] Whether to initialize independent services in parallel.
  ///
  /// Returns a [Future] that completes when initialization is done.
  Future<void> initialize({
    bool enableAnalytics = false,
    bool debugMode = false,
    Map<String, dynamic>? customConfig,
    bool useParallelInitialization = false,
  }) async {
    // Don't re-initialize if already initialized
    if (_isInitialized) {
      return;
    }

    try {
      // Set configuration
      _config.clear();
      _config.addAll({
        'enableAnalytics': enableAnalytics,
        'debugMode': debugMode,
        'appVersion': '1.0.0',
        'apiVersion': 'v1',
        ...?customConfig,
      });

      // Initialize Flutter bindings first
      if (!_dependencyManager.isInitialized('flutter_binding')) {
        WidgetsFlutterBinding.ensureInitialized();
        _dependencyManager.markInitialized('flutter_binding');
      }

      if (useParallelInitialization) {
        await _initializeServicesInParallel();
      } else {
        await _initializeServicesSequentially();
      }

      // Mark the app as initialized
      _isInitialized = true;
    } catch (e) {
      _isInitialized = false;
      rethrow;
    }
  }

  /// Initializes services sequentially in dependency order.
  Future<void> _initializeServicesSequentially() async {
    // 1. Cache Service
    if (!_dependencyManager.isInitialized('cache')) {
      await CacheService.instance.init();
      _dependencyManager.markInitialized('cache');
    }

    // 2. User Service (depends on cache)
    if (!_dependencyManager.isInitialized('user')) {
      await UserService.instance.init();
      _dependencyManager.markInitialized('user');
    }

    // 3. Add other services here in dependency order
    // if (!_dependencyManager.isInitialized('your_service')) {
    //   await YourService.instance.init();
    //   _dependencyManager.markInitialized('your_service');
    // }
  }

  /// Initializes services in parallel when possible based on dependencies.
  Future<void> _initializeServicesInParallel() async {
    // Keep track of services we still need to initialize
    final Set<String> pendingServices = {
      'cache',
      'user',
      // Add other services here
    };

    // Continue until all services are initialized
    while (pendingServices.isNotEmpty) {
      // Get services that can be initialized in parallel
      final parallelizableServices = _dependencyManager.getParallelizableServices().where((s) => pendingServices.contains(s)).toList();

      if (parallelizableServices.isEmpty) {
        throw Exception('Circular dependency detected or missing dependency registration');
      }

      // Initialize these services in parallel
      await Future.wait(parallelizableServices.map((service) => _initializeService(service)));

      // Remove initialized services from pending list
      pendingServices.removeAll(parallelizableServices);
    }
  }

  /// Initializes a specific service by name.
  Future<void> _initializeService(String serviceName) async {
    switch (serviceName) {
      case 'cache':
        await CacheService.instance.init();
        break;
      case 'user':
        await UserService.instance.init();
        break;
      // Add other services here
    }
    _dependencyManager.markInitialized(serviceName);
  }

  /// Resets the application to an uninitialized state.
  ///
  /// [serviceNames] Optional list of service names to reset. If null, all services are reset.
  void reset([List<String>? serviceNames]) {
    if (serviceNames == null) {
      _dependencyManager.resetAll();
      _isInitialized = false;
      _config.clear();
    } else {
      for (final service in serviceNames) {
        _dependencyManager.resetService(service);
      }

      // If any critical service is reset, mark the app as not initialized
      if (serviceNames.contains('cache') || serviceNames.contains('user') || serviceNames.contains('flutter_binding')) {
        _isInitialized = false;
      }
    }
  }

  /// Checks if a specific feature is enabled in the current configuration.
  ///
  /// [featureName] The name of the feature to check.
  ///
  /// Returns true if the feature is enabled, false otherwise.
  bool isFeatureEnabled(String featureName) {
    return _config[featureName] == true;
  }

  /// Updates a configuration value.
  ///
  /// [key] The configuration key to update.
  /// [value] The new value to set.
  void updateConfig(String key, dynamic value) {
    _config[key] = value;
  }

  /// Checks if a specific service has been initialized.
  ///
  /// [serviceName] The name of the service to check.
  ///
  /// Returns true if the service is initialized, false otherwise.
  bool isServiceInitialized(String serviceName) {
    return _dependencyManager.isInitialized(serviceName);
  }
}
