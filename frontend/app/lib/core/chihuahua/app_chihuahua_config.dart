import 'package:flutter/foundation.dart';
import 'package:chihuahua/chihuahua.dart';

class AppMetadata implements ChihuahuaMetadata {
  @override
  final DeviceInfo deviceInfo;

  AppMetadata({DeviceInfo? deviceInfo})
      : deviceInfo = deviceInfo ??
            DeviceInfo(
              deviceId: 'flutter-client-${kIsWeb ? 'web' : 'native'}',
              model: kIsWeb ? 'WebBrowser' : 'FlutterApp',
              osVersion: '1.0',
              appVersion: '1.0.0',
              platform: kIsWeb
                  ? ClientPlatform.CLIENT_PLATFORM_FLUTTER_WEB
                  : ClientPlatform.CLIENT_PLATFORM_FLUTTER_DESKTOP,
            );
}

class AppChihuahuaConfig extends Config {
  /// Resolves the transport URI dynamically based on platform (WebSocket on web, gRPC on native).
  static Uri resolveServerUri({
    required String host,
    required int port,
    required bool secure,
  }) {
    if (kIsWeb) {
      return Uri.parse(secure ? 'wss://$host:$port' : 'ws://$host:$port');
    }
    return Uri.parse(secure ? 'grpcs://$host:$port' : 'grpc://$host:$port');
  }

  AppChihuahuaConfig({
    required super.serverUri,
    DeviceInfo? deviceInfo,
  }) : super(
          metadata: AppMetadata(deviceInfo: deviceInfo),
          retryPolicy: const DefaultRetryPolicy(),
          timeoutPolicy: const DefaultTimeoutPolicy(),
          queuePolicy: const DefaultQueuePolicy(),
        );
}
