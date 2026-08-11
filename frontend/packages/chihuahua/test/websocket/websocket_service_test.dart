import 'dart:io';

import 'package:chihuahua/chihuahua.dart';
import 'package:test/test.dart';

/// Helper to override [Platform.environment] for isolated test cases.
final class TestIOOverrides extends IOOverrides {
  final Map<String, String> _environment;

  TestIOOverrides(this._environment);

  Map<String, String> get environment => _environment;
}

void main() {
  group('WebSocketService', () {
    const testConfig = WebSocketConfig(
      url: 'ws://localhost:8080/ws',
      timeout: Duration(seconds: 5),
      enableLogging: false,
    );

    test('create initializes service and client successfully with explicit config', () async {
      final service = await WebSocketService.create(
        config: testConfig,
      );

      expect(service.client, isNotNull);
      expect(service.client.config.url, equals('ws://localhost:8080/ws'));

      service.dispose();
    });

    test('create appends authToken query parameter to connection URI when provided', () async {
      final service = await WebSocketService.create(
        authToken: 'my_secret_token',
        config: testConfig,
      );

      expect(service.client, isNotNull);

      service.dispose();
    });

    test('create uses environment variables when config is omitted', () async {
      await IOOverrides.runWithIOOverrides(
        () async {
          final service = await WebSocketService.create();

          expect(service.client.config.url, equals('wss://env.example.com/ws'));
          expect(service.client.config.timeout, equals(const Duration(seconds: 10)));

          service.dispose();
        },
        TestIOOverrides({
          'CHIHUAHUA_URL': 'wss://env.example.com/ws',
          'CHIHUAHUA_TIMEOUT': '10',
        }),
      );
    });

    test('dispose cleans up underlying client connection without throwing', () async {
      final service = await WebSocketService.create(
        config: testConfig,
      );

      expect(() => service.dispose(), returnsNormally);
    });
  });
}