// Test for the API client functionality
import 'package:flutter_test/flutter_test.dart';
import 'package:bakery_frontend/src/services/api_client.dart';
import 'package:bakery_frontend/src/config/api_config.dart';

void main() {
  group('ApiClient Tests', () {
    test('ApiClient singleton instance', () {
      final instance1 = ApiClient();
      final instance2 = ApiClient();

      expect(instance1, equals(instance2));
    });

    test('API base URL configuration', () {
      // This test checks that we can access the base URL
      expect(ApiConfig.baseUrl, isNotEmpty);
    });

    test('ApiException creation', () {
      final exception = ApiException('Test error message');

      expect(exception.message, equals('Test error message'));
      expect(exception.statusCode, isNull);
      expect(exception.errorCode, isNull);
    });

    test('ApiException with status code', () {
      final exception =
          ApiException('Test error', statusCode: 404, errorCode: 'NOT_FOUND');

      expect(exception.message, equals('Test error'));
      expect(exception.statusCode, equals(404));
      expect(exception.errorCode, equals('NOT_FOUND'));
    });
  });
}
