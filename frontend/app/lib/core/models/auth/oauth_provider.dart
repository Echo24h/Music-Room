/// The identity providers the server can exchange a code with
/// (backend/internal/auth/oauth). A provider whose credentials are missing
/// from the server's env is not registered there, and OAuthLogin answers
/// INVALID_ARGUMENT for it.
enum OAuthProvider {
  google('google', 'Google', 'G'),
  facebook('facebook', 'Facebook', 'f'),
  intra42('intra42', '42', '42');

  /// The `provider` string OAuthLoginRequest expects: the server's
  /// `Provider.Name()`, which is also the oauth_provider enum value in the DB.
  final String wireName;
  final String label;

  /// What the button's badge shows, since there are no brand logos in the app.
  final String badge;

  const OAuthProvider(this.wireName, this.label, this.badge);
}
