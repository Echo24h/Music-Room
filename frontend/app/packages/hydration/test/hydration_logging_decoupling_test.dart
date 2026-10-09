import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration.dart';

class CustomTestLogger implements HydrationLogger {
  final List<({String context, String message, HydrationLogLevel level})> logs = [];

  @override
  void log(String context, String message, {
    HydrationLogLevel level = HydrationLogLevel.info,
    Map<String, dynamic>? metadata,
  }) {
    logs.add((context: context, message: message, level: level));
  }

  @override
  void info(String context, String message, [Map<String, dynamic>? metadata]) {
    log(context, message, level: HydrationLogLevel.info, metadata: metadata);
  }

  @override
  void warning(String context, String message, [Map<String, dynamic>? metadata]) {
    log(context, message, level: HydrationLogLevel.warning, metadata: metadata);
  }

  @override
  void error(String context, String message, [Map<String, dynamic>? metadata]) {
    log(context, message, level: HydrationLogLevel.error, metadata: metadata);
  }

  @override
  void success(String context, String message, [Map<String, dynamic>? metadata]) {
    log(context, message, level: HydrationLogLevel.success, metadata: metadata);
  }
}

void main() {
  group('HydrationLogger Decoupling Contract', () {
    test('HydrationLogger.shared can be swapped with custom implementations', () {
      final customLogger = CustomTestLogger();
      HydrationLogger.shared = customLogger;

      HydrationLogger.shared.info('Startup', 'Application boot initialized');
      HydrationLogger.shared.warning('Network', 'Packet latency high');
      HydrationLogger.shared.error('Database', 'Constraint violation');
      HydrationLogger.shared.success('Snapshot', 'Snapshot baseline installed');

      expect(customLogger.logs.length, equals(4));
      expect(customLogger.logs[0].level, equals(HydrationLogLevel.info));
      expect(customLogger.logs[1].level, equals(HydrationLogLevel.warning));
      expect(customLogger.logs[2].level, equals(HydrationLogLevel.error));
      expect(customLogger.logs[3].level, equals(HydrationLogLevel.success));
    });
  });
}
