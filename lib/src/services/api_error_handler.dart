import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import 'api_client.dart';

/// API Error Handler
/// Transforms various types of errors into user-friendly messages in Turkish
class ApiErrorHandler {
  static final Logger _logger = Logger('ApiErrorHandler');

  /// Private constructor to prevent instantiation
  ApiErrorHandler._();

  /// Transforms an error into a user-friendly ApiException with Turkish messages
  static ApiException transformError(dynamic error) {
    _logger.fine('Transforming error: $error');

    // Handle ApiException (already transformed)
    if (error is ApiException) {
      return error;
    }

    // Handle network errors
    if (error is SocketException) {
      return ApiException('İnternet bağlantınızı kontrol edin',
          originalError: error);
    }

    // Handle timeout errors
    if (error is TimeoutException) {
      return ApiException('Sunucu yanıt vermiyor, lütfen tekrar deneyin',
          originalError: error);
    }

    // Handle generic errors
    return ApiException('Bir hata oluştu, lütfen tekrar deneyin',
        originalError: error);
  }

  /// Gets a user-friendly error message in Turkish
  static String getErrorMessage(dynamic error) {
    final apiException = transformError(error);
    return apiException.message;
  }

  /// Logs an error for debugging purposes
  static void logError(dynamic error, {String? context}) {
    _logger.severe(
        'API Error${context != null ? ' in $context' : ''}: $error', error);
  }
}
