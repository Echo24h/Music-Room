import 'package:app/core/errors/app_error.dart';

/// User-facing text for a failed playback button. Like
/// profile_error_messages.dart, the server's own strings are not shown: they
/// are written for developers.
enum PlaybackAction { playPause, next, seek }

String playbackErrorMessage(AppError error, PlaybackAction action) {
  return switch ((error, action)) {
    // PERMISSION_DENIED and UNAUTHENTICATED both arrive as UnauthorizedError
    // (ErrorMapper.fromGrpc). A lost session is handled by the session store
    // and sends the user to the login page, so here it means "not yours".
    (UnauthorizedError(), _) => 'Only the person in control can do that.',
    (PreconditionFailedError(), _) => 'The queue is empty: suggest some songs first.',
    (NetworkError(), _) => 'Cannot reach the server. Check your connection.',
    _ => 'Something went wrong. Please try again.',
  };
}
