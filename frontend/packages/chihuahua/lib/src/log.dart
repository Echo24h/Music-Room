import 'dart:io';
import 'package:logging/logging.dart';

bool _isLoggingInitialized = false;

/// Optional helper for tests or CLI execution within the package itself.
void ensureLoggingInitialized() {
  if (_isLoggingInitialized) return;
  _isLoggingInitialized = true;

  final envLog = Platform.environment['CHIHUAHUA_LOG'] ??
      const String.fromEnvironment('CHIHUAHUA_LOG');

  if (envLog.toLowerCase() == 'true') {
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((record) {
      print('[${record.level.name}] ${record.loggerName}: ${record.message}');
      if (record.error != null) {
        print('  Error: ${record.error}');
      }
    });
  }
}

/// Creates a namespaced Logger for internal library classes.
Logger createLogger(String className) {
  ensureLoggingInitialized();
  return Logger('chihuahua.$className');
}