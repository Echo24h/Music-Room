/// Application-wide environment configuration constants.
///
/// Values are resolved at compile time using environment variables specified via
/// `--dart-define` or `--dart-define-from-file`.
///
/// example: flutter run --dart-define-from-file=.env
class AppConstants {
  /// Whether backend network calls should enforce SSL/TLS secure credentials.
  ///
  /// Defaults to `false` if `BACKEND_SECURE_CREDENTIALS` is omitted.
  static const bool backendSecureCredentials =
      bool.fromEnvironment('BACKEND_SECURE_CREDENTIALS', defaultValue: false);

  /// Target port number for the backend service.
  ///
  /// Defaults to `50051` if `BACKEND_PORT` is omitted.
  static const int backendPort =
      int.fromEnvironment('BACKEND_PORT', defaultValue: 50051);

  /// Target host address for the backend service.
  ///
  /// Defaults to `'localhost'` if `BACKEND_HOST` is omitted.
  static const String backendHost =
      String.fromEnvironment('BACKEND_HOST', defaultValue: 'localhost');

  /// Debug-only session token, used when no session is stored.
  ///
  /// Lets you work on screens behind login without logging in on every run:
  /// log in once with grpcurl, then pass `DEV_SESSION_TOKEN=<token>` in `.env`.
  /// Ignored in release builds (features/auth/data/session_repository.dart).
  static const String devSessionToken =
      String.fromEnvironment('DEV_SESSION_TOKEN', defaultValue: '');
}
