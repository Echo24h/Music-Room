import 'package:app/core/models/event/event_playback.dart';

/// The speaker: makes the sound match what the server says the event is
/// playing.
///
/// It never decides anything. The server holds the playback state and every
/// button goes there; this only follows the result ([follow]), so the app that
/// plays and the apps that press buttons cannot disagree about what is on
/// (docs/todo.md §4, "one app plays the sound, every other app is a remote").
/// An interface so the live event store can be tested without a player.
abstract interface class Audio {
  /// Plays [playback]'s track from its live position, or stops when nothing
  /// plays. Call it with every new state; it only acts on what changed.
  void follow(EventPlayback playback);

  void dispose();
}
