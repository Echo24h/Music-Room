import 'package:app/core/network/auth/session_credentials.dart';
import 'package:app/core/network/grpc.dart';
import 'package:app/core/network/http.dart';
import 'package:app/core/network/websocket/websocket_service.dart';

/// Manages network service lifecycles and verifies connectivity across the application.
///
/// [AppNetwork] initializes network services when the application enters the foreground,
/// enabling early detection of server connection issues and offline states.
class AppNetwork {
  /// The underlying gRPC service instance managed by this network context.
  final GrpcService grpcService;
  final HttpService httpService;
  final WebSocketService websocketService;

  /// The session token attached to every gRPC call. Written by the auth feature.
  final SessionCredentials credentials;

  /// Private constructor to enforce initialization through [connect].
  AppNetwork._(this.grpcService, this.websocketService, this.httpService, this.credentials);

  /// Asynchronously initializes network services and verifies server connection.
  ///
  /// Call this method when the application starts or comes into view.
  static Future<AppNetwork> connect() async {
    final credentials = SessionCredentials();
    final grpcService = await GrpcServiceFactory.create(credentials);
    final httpService = await HttpServiceFactory.create();
    final webSocketService = await WebSocketServiceFactory.create();
    return AppNetwork._(grpcService, webSocketService, httpService, credentials);
  }
}
