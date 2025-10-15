import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'api_client.dart';

/// Connection Status Manager
/// Manages backend connection status with periodic health checks
class ConnectionStatus with ChangeNotifier {
  static final Logger _logger = Logger('ConnectionStatus');
  static final ConnectionStatus _instance = ConnectionStatus._internal();

  factory ConnectionStatus() => _instance;

  ConnectionStatus._internal()
      : _isConnected = false,
        _lastChecked = null,
        _errorMessage = null;

  bool _isConnected;
  DateTime? _lastChecked;
  String? _errorMessage;
  Timer? _periodicCheckTimer;

  /// Whether the backend is currently connected
  bool get isConnected => _isConnected;

  /// The last time the connection was checked
  DateTime? get lastChecked => _lastChecked;

  /// Error message if there was a connection error
  String? get errorMessage => _errorMessage;

  /// Checks the connection status by performing a health check
  Future<void> checkConnection() async {
    _logger.fine('Checking connection status');
    _lastChecked = DateTime.now();

    try {
      final client = ApiClient();
      final isConnected = await client.checkHealth();

      _isConnected = isConnected;
      _errorMessage = isConnected ? null : 'Bağlantı hatası';

      _logger.info(
          'Connection status: ${isConnected ? "connected" : "disconnected"}');
    } catch (e) {
      _isConnected = false;
      _errorMessage = 'Bağlantı kontrolü başarısız oldu';
      _logger.warning('Connection check failed: $e');
    }

    notifyListeners();
  }

  /// Starts periodic connection checks
  void startPeriodicCheck({Duration interval = const Duration(minutes: 5)}) {
    _logger.info('Starting periodic connection checks with interval $interval');

    // Cancel any existing timer
    _periodicCheckTimer?.cancel();

    // Start new periodic timer
    _periodicCheckTimer = Timer.periodic(interval, (timer) async {
      await checkConnection();
    });
  }

  /// Stops periodic connection checks
  void stopPeriodicCheck() {
    _logger.info('Stopping periodic connection checks');
    _periodicCheckTimer?.cancel();
    _periodicCheckTimer = null;
  }

  @override
  void dispose() {
    stopPeriodicCheck();
    super.dispose();
  }
}
