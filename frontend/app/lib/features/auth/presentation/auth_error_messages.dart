import 'package:app/core/errors/app_error.dart';

/// User-facing text for an auth failure.
///
/// The server's own messages are not shown: they are developer strings (some
/// in French) and several are deliberately vague so they do not reveal which
/// emails have accounts. The client knows which screen it is on and can say
/// something useful instead.
enum AuthAction { login, register, verifyEmail, resendCode }

String authErrorMessage(AppError error, AuthAction action) {
  return switch ((error, action)) {
    (UnauthorizedError(), AuthAction.login) => 'Wrong email or password.',
    (ConflictError(), AuthAction.register) => 'That email or display name is already taken.',
    (InvalidInputError(), AuthAction.register) =>
      'Check your email, display name, and password (at least 8 characters).',
    (InvalidInputError(), AuthAction.verifyEmail) =>
      'That code is wrong or has expired. Request a new one.',
    (UnauthorizedError(), _) => 'Your session has ended. Please sign in again.',
    (NetworkError(), _) => 'Cannot reach the server. Check your connection.',
    _ => 'Something went wrong. Please try again.',
  };
}
