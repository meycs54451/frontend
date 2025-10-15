import 'package:flutter/foundation.dart';

/// API Configuration Manager
/// Handles environment-based URL configuration, platform detection,
/// and other API-related configuration constants
class ApiConfig {
  // Private constructor to prevent instantiation
  ApiConfig._();

  /// Get the base URL based on the platform and environment
  static String get baseUrl {
    // Web platform - use environment variable or default
    if (kIsWeb) {
      // Note: In Flutter web, environment variables are set at compile time
      // You would build with: flutter build web --dart-define=API_URL=https://your-api.com
      return const String.fromEnvironment(
        'API_URL',
        defaultValue: 'http://localhost:3000',
      );
    }

    // Mobile/Desktop - use default or could load from a config file
    return 'http://localhost:3000';
  }

  /// Default timeout for API requests
  static const Duration timeout = Duration(seconds: 30);

  /// Maximum number of retry attempts for failed requests
  static const int maxRetries = 3;

  /// Health check interval for periodic connection status checks
  static const Duration healthCheckInterval = Duration(minutes: 5);

  /// Get retry delay based on attempt number (exponential backoff)
  static Duration getRetryDelay(int attemptNumber) {
    // Exponential backoff: 1s, 2s, 4s, etc.
    return Duration(seconds: 1 << (attemptNumber - 1));
  }

  /// Check if we're in development mode
  static bool get isDevelopment {
    return const bool.fromEnvironment('dart.vm.product') == false;
  }

  /// Check if we're in production mode
  static bool get isProduction {
    return const bool.fromEnvironment('dart.vm.product') == true;
  }
}
