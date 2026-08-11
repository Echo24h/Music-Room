import 'package:logging/logging.dart';

/// Configures logging output for test runs and returns a named Logger instance.
Logger getTestLogger(String name, {Level level = Level.ALL}) {
  _ensureLoggingInitialized();
  return Logger(name)..level = level;
}

bool _isInitialized = false;

void _ensureLoggingInitialized() {
  if (_isInitialized) return;
  _isInitialized = true;

  // Enable individual log level assignments on non-root loggers
  hierarchicalLoggingEnabled = true;

  Logger.root.level = Level.ALL;
  Logger.root.onRecord.listen((record) {
    print('[${record.level.name}] ${record.loggerName}: ${record.message}');
    if (record.error != null) {
      print('  Error: ${record.error}');
    }
  });
}