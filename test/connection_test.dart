// Simple test to verify connection status functionality
import 'package:flutter_test/flutter_test.dart';
import 'package:bakery_frontend/src/services/connection_status.dart';

void main() {
  group('Connection Status Tests', () {
    test('ConnectionStatus singleton instance', () {
      final instance1 = ConnectionStatus();
      final instance2 = ConnectionStatus();

      expect(instance1, equals(instance2));
    });

    test('Initial connection status', () {
      final connectionStatus = ConnectionStatus();

      // Initially, we don't know the connection status
      expect(connectionStatus.isConnected, equals(false));
      expect(connectionStatus.lastChecked, isNull);
      expect(connectionStatus.errorMessage, isNull);
    });
  });
}
