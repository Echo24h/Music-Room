import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/features/event/data/event_audio_output.dart';
import 'package:app/features/event/data/event_source.dart';

import '../home/fake_home_apis.dart' as home;

/// A 30-second song called [title].
EventTrack track(String title) =>
    EventTrack(title: title, artist: 'Artist of $title', duration: const Duration(seconds: 30));

QueueEntry entry(String id, {int votes = 0}) =>
    QueueEntry(publicId: id, voteCount: votes, track: track('Song $id'));

/// In-memory [LiveEventApi]. Answers with [eventSummary], [current],
/// [canControl] and [queued]; throws [failure] from every call, or
/// [nextFailure] from playNext only. Records what the buttons sent.
class FakeLiveEventApi implements LiveEventApi {
  EventSummary eventSummary = home.event('e1');
  EventPlayback current = EventPlayback.idle(DateTime(2026, 10, 3, 21));
  bool canControl = false;
  List<QueueEntry> queued = const [];

  /// What playNext answers with; the current playback if null.
  EventPlayback? afterNext;
  AppError? failure;
  AppError? nextFailure;

  int playbackReads = 0;
  int nextCalls = 0;
  final List<({bool isPaused, Duration position})> sent = [];

  void _fail() {
    if (failure != null) {
      throw failure!;
    }
  }

  @override
  Future<EventSummary> event(String eventPublicId, String viewerPublicId) async {
    _fail();
    return eventSummary;
  }

  @override
  Future<({EventPlayback playback, bool canControl})> playback(
    String eventPublicId,
    String viewerPublicId,
  ) async {
    _fail();
    playbackReads++;
    return (playback: current, canControl: canControl);
  }

  @override
  Future<List<QueueEntry>> queue(String eventPublicId, String viewerPublicId) async {
    _fail();
    return queued;
  }

  @override
  Future<({EventPlayback playback, List<QueueEntry> queue})> playNext(
    String eventPublicId,
    String userPublicId,
  ) async {
    _fail();
    nextCalls++;
    if (nextFailure != null) {
      throw nextFailure!;
    }
    current = afterNext ?? current;
    queued = queued.skip(1).toList();
    return (playback: current, queue: queued);
  }

  @override
  Future<EventPlayback> setPlayback(
    String eventPublicId,
    String userPublicId, {
    required bool isPaused,
    required Duration position,
  }) async {
    _fail();
    sent.add((isPaused: isPaused, position: position));
    current = EventPlayback(
      currentEntryId: current.currentEntryId,
      track: current.track,
      isPaused: isPaused,
      position: position,
      updatedAt: current.updatedAt,
    );
    return current;
  }
}

/// An [AudioOutput] that only remembers what it was told.
class FakeAudioOutput implements AudioOutput {
  final List<EventPlayback> followed = [];
  bool disposed = false;

  @override
  void follow(EventPlayback playback) => followed.add(playback);

  @override
  void dispose() => disposed = true;
}
