import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:logging/logging.dart';
import '../config/api_config.dart';

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;
  final dynamic originalError;

  ApiException(this.message,
      {this.statusCode, this.errorCode, this.originalError});

  @override
  String toString() {
    return 'ApiException: $message (status: $statusCode, code: $errorCode)';
  }
}

/// HTTP Client Wrapper with retry mechanism, timeout handling, and error transformation
class ApiClient {
  static final Logger _logger = Logger('ApiClient');
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() => _instance;

  ApiClient._internal();

  /// Performs a GET request with retry mechanism
  Future<http.Response> get(String path, {Map<String, String>? headers}) async {
    return _makeRequest(
      method: 'GET',
      path: path,
      headers: headers,
    );
  }

  /// Performs a POST request with retry mechanism
  Future<http.Response> post(String path,
      {dynamic body, Map<String, String>? headers}) async {
    return _makeRequest(
      method: 'POST',
      path: path,
      body: body,
      headers: headers,
    );
  }

  /// Performs a PUT request with retry mechanism
  Future<http.Response> put(String path,
      {dynamic body, Map<String, String>? headers}) async {
    return _makeRequest(
      method: 'PUT',
      path: path,
      body: body,
      headers: headers,
    );
  }

  /// Performs a DELETE request with retry mechanism
  Future<http.Response> delete(String path,
      {Map<String, String>? headers}) async {
    return _makeRequest(
      method: 'DELETE',
      path: path,
      headers: headers,
    );
  }

  /// Makes an HTTP request with retry mechanism and error handling
  Future<http.Response> _makeRequest({
    required String method,
    required String path,
    dynamic body,
    Map<String, String>? headers,
  }) async {
    // Inject common headers
    final Map<String, String> finalHeaders = {
      'Content-Type': 'application/json',
      if (headers != null) ...headers,
    };

    final Uri url = Uri.parse('${ApiConfig.baseUrl}$path');
    _logger.fine('Making $method request to $url');

    // Try up to maxRetries times
    for (int attempt = 1; attempt <= ApiConfig.maxRetries; attempt++) {
      try {
        final http.Response response = await _performRequest(
          method: method,
          url: url,
          body: body,
          headers: finalHeaders,
        ).timeout(ApiConfig.timeout);

        // Check if we should retry based on status code
        if (_shouldRetry(response.statusCode) &&
            attempt < ApiConfig.maxRetries) {
          final delay = ApiConfig.getRetryDelay(attempt);
          _logger.warning(
              'Request failed with status ${response.statusCode}, retrying in $delay (attempt $attempt)');
          await Future.delayed(delay);
          continue;
        }

        // Handle HTTP error responses (4xx and 5xx)
        if (response.statusCode >= 400) {
          String errorMessage = 'Bir hata oluştu, lütfen tekrar deneyin';
          String? errorCode;

          try {
            final errorData = jsonDecode(response.body);
            if (errorData is Map && errorData.containsKey('message')) {
              errorMessage = errorData['message'];
            }
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'];
            }
            if (errorData is Map && errorData.containsKey('code')) {
              errorCode = errorData['code'];
            }
          } catch (e) {
            // If we can't parse the error response, use the default message
            _logger.warning('Could not parse error response: $e');
          }

          throw ApiException(errorMessage,
              statusCode: response.statusCode, errorCode: errorCode);
        }

        return response;
      } on SocketException catch (e) {
        // Network error - retry if not the last attempt
        if (attempt < ApiConfig.maxRetries) {
          final delay = ApiConfig.getRetryDelay(attempt);
          _logger.warning(
              'Network error: ${e.message}, retrying in $delay (attempt $attempt)');
          await Future.delayed(delay);
          continue;
        }
        throw ApiException('İnternet bağlantınızı kontrol edin',
            originalError: e);
      } on TimeoutException catch (e) {
        // Timeout - don't retry
        _logger.severe('Request timeout: ${e.message}');
        throw ApiException('Sunucu yanıt vermiyor, lütfen tekrar deneyin',
            originalError: e);
      } catch (e) {
        // Re-throw ApiException as is
        if (e is ApiException) {
          rethrow;
        }

        // Other errors - don't retry
        _logger.severe('Request failed: $e');
        throw ApiException('Bir hata oluştu, lütfen tekrar deneyin',
            originalError: e);
      }
    }

    // This should never be reached
    throw ApiException('Maximum retry attempts exceeded');
  }

  /// Performs a single HTTP request
  Future<http.Response> _performRequest({
    required String method,
    required Uri url,
    dynamic body,
    required Map<String, String> headers,
  }) async {
    switch (method) {
      case 'GET':
        return await http.get(url, headers: headers);
      case 'POST':
        return await http.post(url, headers: headers, body: jsonEncode(body));
      case 'PUT':
        return await http.put(url, headers: headers, body: jsonEncode(body));
      case 'DELETE':
        return await http.delete(url, headers: headers);
      default:
        throw ApiException('Unsupported HTTP method: $method');
    }
  }

  /// Determines if a request should be retried based on status code
  bool _shouldRetry(int statusCode) {
    // Retry on server errors (5xx) and gateway errors
    // Don't retry on client errors (4xx) as they won't succeed
    return statusCode >= 500 && statusCode < 600;
  }

  /// Checks the health of the backend connection
  Future<bool> checkHealth() async {
    try {
      final response = await get('/health');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['ok'] == true;
      }
      return false;
    } catch (e) {
      _logger.warning('Health check failed: $e');
      return false;
    }
  }
}
