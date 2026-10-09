/// Severity level for hydration event logs.
enum HydrationLogLevel {
  info,
  success,
  warning,
  error;

  String get label => name.toUpperCase();
}

/// Abstract contract for logging hydration engine events without tying
/// the core hydration logic to any UI dashboard, harness, or presentation framework.
abstract interface class HydrationLogger {
  /// Ambient shared logger used when no explicit instance is provided.
  /// Defaults to [NoOpHydrationLogger].
  static HydrationLogger shared = const NoOpHydrationLogger();

  /// Records a new hydration action in a specific context.
  void log(
    String context,
    String message, {
    HydrationLogLevel level = HydrationLogLevel.info,
    Map<String, dynamic>? metadata,
  });

  void info(String context, String message, [Map<String, dynamic>? metadata]);
  void success(String context, String message, [Map<String, dynamic>? metadata]);
  void warning(String context, String message, [Map<String, dynamic>? metadata]);
  void error(String context, String message, [Map<String, dynamic>? metadata]);
}

/// Silent no-op logger used as a zero-cost default.
class NoOpHydrationLogger implements HydrationLogger {
  const NoOpHydrationLogger();

  @override
  void log(
    String context,
    String message, {
    HydrationLogLevel level = HydrationLogLevel.info,
    Map<String, dynamic>? metadata,
  }) {}

  @override
  void info(String context, String message, [Map<String, dynamic>? metadata]) {}

  @override
  void success(String context, String message, [Map<String, dynamic>? metadata]) {}

  @override
  void warning(String context, String message, [Map<String, dynamic>? metadata]) {}

  @override
  void error(String context, String message, [Map<String, dynamic>? metadata]) {}
}
