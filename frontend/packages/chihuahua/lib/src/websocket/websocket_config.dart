import 'dart:io';

/// Holds WebSocket configuration parsed from environment variables (.env).
class WebSocketConfig {
  /// Base WebSocket server URL (e.g., `ws://localhost:8080/ws` or `wss://api.example.com/ws`).
  final String url;

  /// Default timeout duration for unary requests in seconds.
  final Duration timeout;

  /// Controls whether internal WebSocket client logging is enabled.
  final bool enableLogging;

  const WebSocketConfig({
    required this.url,
    this.timeout = const Duration(seconds: 15),
    this.enableLogging = false,
  });

  /// Factory constructor that parses configuration from [Platform.environment].
  factory WebSocketConfig.fromEnvironment() {
    final env = Platform.environment;

    final rawUrl = env['CHIHUAHUA_URL'];
    if (rawUrl == null || rawUrl.isEmpty) {
      throw StateError(
        'Missing required environment variable "CHIHUAHUA_URL". '
        'Ensure your .env file is loaded before initializing ChihuahuaService.',
      );
    }

    final timeoutSeconds = int.tryParse(env['CHIHUAHUA_TIMEOUT'] ?? '') ?? 15;
    final logging = env['CHIHUAHUA_LOGGING']?.toLowerCase() == 'true';

    return WebSocketConfig(
      url: rawUrl,
      timeout: Duration(seconds: timeoutSeconds),
      enableLogging: logging,
    );
  }
}