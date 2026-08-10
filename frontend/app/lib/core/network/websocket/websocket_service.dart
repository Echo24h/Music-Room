import 'package:app/core/network/websocket/websocket_client.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../grpc.dart';


/// A concrete implementation of [RemoteService] managing a gRPC connection channel.
class WebSocketService implements RemoteService {
  /// The underlying gRPC channel used to convey network calls.
  final WebSocketClient client;

  /// Private constructor to enforce initialization via [GrpcServiceFactory].
  WebSocketService._(this.client);

  /// Verifies connectivity to the remote endpoint.
  @override
  Future<bool> canConnect() async => true; // TO modify later

  void dispose() {
     client.dispose();
  }
}

/// Factory responsible for creating, initializing, and verifying [GrpcService] instances.
class WebSocketServiceFactory implements RemoteServiceFactory<GrpcService> {
/// Asynchronously creates a [WebSocketChannel], instantiates [WebSocketService], and verifies connectivity.
  static Future<WebSocketService> create({String? authToken}) async {
    final client = _createChannel(authToken: authToken);
    final service = WebSocketService._(client);
    await service.canConnect();
    return service;
  }

  /// Constructs the underlying [WebSocketChannel] using parameters configured in [AppConstants].
  static WebSocketClient _createChannel({String? authToken}) {
    final baseUrl = 'ws://localhost:8080/ws';
    
    // Conditionally attach token if provided and enabled
    final uri = (authToken != null && authToken.isNotEmpty)
        ? Uri.parse(baseUrl).replace(queryParameters: {'token': authToken})
        : Uri.parse(baseUrl);

    // 1. Establish connection
    final channel = WebSocketChannel.connect(uri);

    final client = WebSocketClient(channel);

    // 3. Send a message to the backend
    channel.sink.add('Hello from Flutter client!');

    return client;
  }

}
