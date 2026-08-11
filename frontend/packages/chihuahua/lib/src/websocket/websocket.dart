import 'package:protobuf/protobuf.dart';

export 'websocket_client.dart';
export 'websocket_service.dart';
export 'websocket_config.dart';

/// Returns the fully qualified Protobuf type name (e.g., 'app.v1.WatchSongsRequest').
String getWebsocketEvent({required GeneratedMessage request}) {
  return request.info_.qualifiedMessageName;
}