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
  group('WebSocketConfig', () {
    test('default constructor initializes properties correctly', () {
      const config = WebSocketConfig(
        url: 'ws://localhost:8080/ws',
        timeout: Duration(seconds: 10),
        enableLogging: true,
      );

      expect(config.url, equals('ws://localhost:8080/ws'));
      expect(config.timeout, equals(const Duration(seconds: 10)));
      expect(config.enableLogging, isTrue);
    });

    test('default constructor uses default values for optional parameters', () {
      const config = WebSocketConfig(url: 'ws://localhost:8080/ws');

      expect(config.timeout, equals(const Duration(seconds: 15)));
      expect(config.enableLogging, isFalse);
    });

    group('fromEnvironment', () {
      test('parses environment variables successfully', () {
        IOOverrides.runWithIOOverrides(
          () {
            final config = WebSocketConfig.fromEnvironment();

            expect(config.url, equals('wss://api.example.com/ws'));
            expect(config.timeout, equals(const Duration(seconds: 30)));
            expect(config.enableLogging, isTrue);
          },
          TestIOOverrides({
            'CHIHUAHUA_URL': 'wss://api.example.com/ws',
            'CHIHUAHUA_TIMEOUT': '30',
            'CHIHUAHUA_LOGGING': 'true',
          }),
        );
      });

      test('uses default timeout and logging when optional env vars are missing', () {
        IOOverrides.runWithIOOverrides(
          () {
            final config = WebSocketConfig.fromEnvironment();

            expect(config.url, equals('ws://localhost:8080/ws'));
            expect(config.timeout, equals(const Duration(seconds: 15)));
            expect(config.enableLogging, isFalse);
          },
          TestIOOverrides({
            'CHIHUAHUA_URL': 'ws://localhost:8080/ws',
          }),
        );
      });

      test('falls back to default timeout when timeout string is invalid', () {
        IOOverrides.runWithIOOverrides(
          () {
            final config = WebSocketConfig.fromEnvironment();

            expect(config.timeout, equals(const Duration(seconds: 15)));
          },
          TestIOOverrides({
            'CHIHUAHUA_URL': 'ws://localhost:8080/ws',
            'CHIHUAHUA_TIMEOUT': 'invalid_number',
          }),
        );
      });

      test('throws StateError when CHIHUAHUA_URL is missing', () {
        IOOverrides.runWithIOOverrides(
          () {
            expect(
              () => WebSocketConfig.fromEnvironment(),
              throwsA(
                isA<StateError>().having(
                  (e) => e.message,
                  'message',
                  contains('Missing required environment variable "CHIHUAHUA_URL"'),
                ),
              ),
            );
          },
          TestIOOverrides({}),
        );
      });

      test('throws StateError when CHIHUAHUA_URL is empty', () {
        IOOverrides.runWithIOOverrides(
          () {
            expect(
              () => WebSocketConfig.fromEnvironment(),
              throwsA(isA<StateError>()),
            );
          },
          TestIOOverrides({
            'CHIHUAHUA_URL': '',
          }),
        );
      });
    });
  });
}