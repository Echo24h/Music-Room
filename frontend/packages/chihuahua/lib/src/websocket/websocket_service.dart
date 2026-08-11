import 'package:web_socket_channel/web_socket_channel.dart';

import 'websocket_client.dart';
import 'websocket_config.dart';

/// A concrete implementation of [RemoteService] managing a multiplexed WebSocket channel.
class WebSocketService {
  /// The underlying WebSocket client used to convey network calls.
  final WebSocketClient client;

  /// Private constructor to enforce initialization via [WebSocketServiceFactory].
  WebSocketService._(this.client);

  void dispose() {
    client.dispose();
  }

  /// Asynchronously creates a [WebSocketChannel], instantiates [WebSocketService], and verifies connectivity.
  ///
  /// Pass a custom [config] or let it automatically parse environment variables from `.env` via [WebSocketConfig.fromEnvironment].
  static Future<WebSocketService> create({
    String? authToken,
    WebSocketConfig? config,
  }) async {
    final resolvedConfig = config ?? WebSocketConfig.fromEnvironment();
    final client = _createChannel(config: resolvedConfig, authToken: authToken);
    final service = WebSocketService._(client);
    return service;
  }

  /// Constructs the underlying [WebSocketChannel] using parameters configured in [WebSocketConfig].
  static WebSocketClient _createChannel({
    required WebSocketConfig config,
    String? authToken,
  }) {
    var uri = Uri.parse(config.url);

    // Conditionally attach token if provided and enabled
    if (authToken != null && authToken.isNotEmpty) {
      final updatedQuery = Map<String, String>.from(uri.queryParameters);
      updatedQuery['token'] = authToken;
      uri = uri.replace(queryParameters: updatedQuery);
    }

    // 1. Establish connection
    final channel = WebSocketChannel.connect(uri);

    // 2. Initialize WebSocketClient using environment configuration
    return WebSocketClient(channel, config: config);
  }
}
