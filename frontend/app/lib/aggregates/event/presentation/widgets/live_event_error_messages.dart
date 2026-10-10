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

/// User-facing text for a vote that failed.
String voteErrorMessage(AppError error) {
  return switch (error) {
    // Not a member, outside the vote window, or a location_time event: the
    // app sends no location yet (docs/todo.md §10).
    UnauthorizedError() => "You can't vote in this event.",
    // Gone from the queue: it started playing (LiveEventStore.vote).
    NotFoundError() => 'That song has already left the queue.',
    NetworkError() => 'Cannot reach the server. Check your connection.',
    _ => 'Something went wrong. Please try again.',
  };
}

/// User-facing text for a suggestion that failed.
String suggestErrorMessage(AppError error) {
  return switch (error) {
    // ALREADY_EXISTS: queued or playing right now. It can come back once it
    // has played.
    ConflictError() => 'That song is already in the queue.',
    // Suggesting follows the vote licence (docs/permissions.md §11).
    UnauthorizedError() => "You can't suggest songs in this event.",
    NetworkError() => 'Cannot reach the server. Check your connection.',
    _ => 'Something went wrong. Please try again.',
  };
}
