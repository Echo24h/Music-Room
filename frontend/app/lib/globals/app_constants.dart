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

  // ---------------------------------------------------------------------------
  // OAuth (features/auth/data/oauth_browser_flow.dart, docs/auth-client.md)
  // ---------------------------------------------------------------------------
  // Client IDs are public: they go in the provider's login URL. The secrets
  // stay on the backend (APP_OAUTH_*_CLIENT_SECRET). An empty ID leaves that
  // provider's button disabled.

  static const String oauthGoogleClientId =
      String.fromEnvironment('OAUTH_GOOGLE_CLIENT_ID', defaultValue: '');
  static const String oauthFacebookClientId =
      String.fromEnvironment('OAUTH_FACEBOOK_CLIENT_ID', defaultValue: '');
  static const String oauthIntra42ClientId =
      String.fromEnvironment('OAUTH_INTRA42_CLIENT_ID', defaultValue: '');

  /// Where providers send the browser back: the backend's bounce page, which
  /// forwards the code to [oauthCallbackScheme]. Must be registered, exactly,
  /// with every provider, and is also sent to OAuthLogin, which passes it on
  /// to the provider's token endpoint (they must match).
  static const String oauthRedirectUri = String.fromEnvironment(
    'OAUTH_REDIRECT_URI',
    defaultValue: 'http://localhost:8081/oauth/callback',
  );

  /// The app's own URL scheme, the one the bounce page redirects to
  /// (backend APP_OAUTH_APP_CALLBACK=musicroom://oauth). Not configurable:
  /// android/app/src/main/AndroidManifest.xml declares it too.
  static const String oauthCallbackScheme = 'musicroom';
}
