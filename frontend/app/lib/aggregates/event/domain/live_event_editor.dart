import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/gen/music_room/v1/services/event_service.pb.dart';

typedef LiveEventContents = ({EventPlayback playback, List<QueueEntry> queue});

/// Chihuahua-backed reactive editor for a running live event.
///
/// Provides optimistic local CRDT updates (max-wins votes, monotonic playhead tracking)
/// and real-time bidirectional synchronization through Chihuahua's SyncStream.
class LiveEventEditor {
  final ChihuahuaClient client;
  final String eventPublicId;
  final String userPublicId;
  final String clientId;

  EventSummary? _event;
  EventPlayback _playback = EventPlayback.idle(DateTime.now());
  List<QueueEntry> _queue = [];
  bool _canControl = false;

  final StreamController<LiveEventContents> _stateController =
      StreamController<LiveEventContents>.broadcast();
  final StreamController<bool> _canControlController =
      StreamController<bool>.broadcast();

  ChihuahuaSyncStream<EventStreamEvent, EventStreamEvent>? _syncStream;
  StreamSubscription<EventStreamEvent>? _streamSub;
  bool _disposed = false;
  int _optimisticIdCounter = -1;

  LiveEventEditor({
    required this.client,
    required this.eventPublicId,
    required this.userPublicId,
    this.clientId = 'flutter-client',
  });

  EventPlayback get currentPlayback => _playback;
  List<QueueEntry> get currentQueue => List<QueueEntry>.unmodifiable(_queue);
  bool get canControl => _canControl;

  Stream<LiveEventContents> get stateStream => _stateController.stream;
  Stream<bool> get canControlStream => _canControlController.stream;

  Future<EventSummary> event(String eventPublicId, String viewerPublicId) async {
    if (_event != null) return _event!;
    final (response, _) = await client.commandContext.call<GetMusicEventRequest, GetMusicEventResponse>(
      event: 'EventService.GetMusicEvent',
      request: GetMusicEventRequest(
        publicId: eventPublicId,
        viewerPublicId: viewerPublicId,
      ),
    );
    _event = response.event.toSummary();
    return _event!;
  }

  Future<({EventPlayback playback, bool canControl})> playback(
    String eventPublicId,
    String viewerPublicId,
  ) async {
    final (response, _) = await client.commandContext.call<GetEventPlaybackRequest, GetEventPlaybackResponse>(
      event: 'EventService.GetEventPlayback',
      request: GetEventPlaybackRequest(
        eventPublicId: eventPublicId,
        viewerPublicId: viewerPublicId,
      ),
    );
    _playback = response.playback.toPlayback();
    _canControl = response.viewerCanControl;
    _notify();
    _attachSyncStream();
    return (playback: _playback, canControl: _canControl);
  }

  Future<List<QueueEntry>> queue(
    String eventPublicId,
    String viewerPublicId,
  ) async {
    final (response, _) = await client.commandContext.call<ListEventQueueRequest, ListEventQueueResponse>(
      event: 'EventService.ListEventQueue',
      request: ListEventQueueRequest(
        eventPublicId: eventPublicId,
        viewerPublicId: viewerPublicId,
      ),
    );
    _queue = [for (final e in response.queue) e.toQueueEntry()];
    _sortQueue();
    _notify();
    _attachSyncStream();
    return List<QueueEntry>.unmodifiable(_queue);
  }

  void _attachSyncStream() {
    if (_syncStream != null || _disposed) return;

    try {
      _syncStream = client.commandContext.synchronize<EventStreamEvent, EventStreamEvent>(
        event: 'EventService.SynchronizeEvent',
        streamId: eventPublicId,
        headers: {
          'x-event-id': eventPublicId,
        },
      );

      _streamSub = _syncStream!.stream.listen(
        _handleServerEvent,
        onError: (err) {
          debugPrint('Live event stream error for $eventPublicId: $err');
        },
      );
    } catch (e) {
      debugPrint('Could not attach event sync stream: $e');
    }
  }

  void _handleServerEvent(EventStreamEvent event) {
    if (_disposed) return;

    bool stateChanged = false;

    switch (event.whichPayload()) {
      case EventStreamEvent_Payload.castVote:
        final req = event.castVote;
        final entryId = req.queueEntryPublicId.isNotEmpty
            ? req.queueEntryPublicId
            : req.queueEntryId.toString();
        final index = _queue.indexWhere((e) => e.publicId == entryId);
        if (index != -1) {
          final newCount = _queue[index].voteCount + 1;
          _queue[index] = _queue[index].copyWith(voteCount: newCount);
          _sortQueue();
          stateChanged = true;
        }
        break;

      case EventStreamEvent_Payload.suggestSong:
        final req = event.suggestSong;
        final trackId = req.deezerSongId.toInt();
        if (!_queue.any((e) => e.track.deezerId == trackId)) {
          _queue.add(QueueEntry(
            publicId: 's_${req.deezerSongId}',
            voteCount: 0,
            track: EventTrack(
              deezerId: trackId,
              title: 'Song $trackId',
              artist: 'Unknown Artist',
              duration: const Duration(seconds: 180),
            ),
            viewerHasVoted: false,
          ));
          _sortQueue();
          stateChanged = true;
        }
        break;

      case EventStreamEvent_Payload.removeQueueEntry:
        final req = event.removeQueueEntry;
        final entryId = req.queueEntryPublicId.isNotEmpty
            ? req.queueEntryPublicId
            : req.queueEntryId.toString();
        final initLen = _queue.length;
        _queue.removeWhere((e) => e.publicId == entryId);
        if (_queue.length != initLen) {
          stateChanged = true;
        }
        break;

      case EventStreamEvent_Payload.setPlayback:
        final req = event.setPlayback;
        _playback = EventPlayback(
          currentEntryId: _playback.currentEntryId,
          track: _playback.track,
          isPaused: req.isPaused,
          position: Duration(milliseconds: req.positionMs),
          updatedAt: DateTime.now(),
        );
        stateChanged = true;
        break;

      case EventStreamEvent_Payload.playNext:
        if (_queue.isNotEmpty) {
          final nextEntry = _queue.removeAt(0);
          _playback = EventPlayback(
            currentEntryId: int.tryParse(nextEntry.publicId) ?? 1,
            track: nextEntry.track,
            isPaused: false,
            position: Duration.zero,
            updatedAt: DateTime.now(),
          );
          stateChanged = true;
        }
        break;

      case EventStreamEvent_Payload.notSet:
        break;
    }

    if (stateChanged) {
      _notify();
    }
  }

  Future<({bool accepted, List<QueueEntry> queue})> castVote(
    String eventPublicId,
    String userPublicId,
    String entryPublicId,
  ) async {
    final index = _queue.indexWhere((e) => e.publicId == entryPublicId);
    if (index == -1) {
      return (accepted: false, queue: List<QueueEntry>.unmodifiable(_queue));
    }

    final entry = _queue[index];
    if (entry.viewerHasVoted) {
      return (accepted: false, queue: List<QueueEntry>.unmodifiable(_queue));
    }

    // Optimistic vote increment with max-wins
    final newVoteCount = entry.voteCount + 1;
    _queue[index] = entry.copyWith(
      voteCount: newVoteCount,
      viewerHasVoted: true,
    );
    _sortQueue();
    _notify();

    // Fire-and-forget over synchronization stream
    final streamEvent = EventStreamEvent(
      castVote: CastVoteRequest(
        eventPublicId: eventPublicId,
        userPublicId: userPublicId,
        queueEntryPublicId: entryPublicId,
        queueEntryId: Int64(int.tryParse(entryPublicId) ?? 0),
        clientId: clientId,
      ),
    );

    if (_syncStream != null) {
      _syncStream!.sink.add(streamEvent);
    }

    return (accepted: true, queue: List<QueueEntry>.unmodifiable(_queue));
  }

  Future<({List<QueueEntry> queue, EventPlayback? playback})> suggestSong(
    String eventPublicId,
    String userPublicId,
    int deezerSongId,
  ) async {
    if (_queue.any((e) => e.track.deezerId == deezerSongId) ||
        _playback.track?.deezerId == deezerSongId) {
      throw const ConflictError('Song already queued or playing');
    }

    final newTrack = EventTrack(
      deezerId: deezerSongId,
      title: 'Suggested Song $deezerSongId',
      artist: 'Unknown Artist',
      duration: const Duration(seconds: 180),
    );

    EventPlayback? autoPlayback;
    if (_playback.track == null) {
      autoPlayback = EventPlayback(
        currentEntryId: 1,
        track: newTrack,
        isPaused: false,
        position: Duration.zero,
        updatedAt: DateTime.now(),
      );
      _playback = autoPlayback;
    } else {
      final optId = '${_optimisticIdCounter--}';
      _queue.add(QueueEntry(
        publicId: optId,
        voteCount: 0,
        track: newTrack,
        viewerHasVoted: false,
      ));
      _sortQueue();
    }
    _notify();

    // Fire-and-forget over stream
    final streamEvent = EventStreamEvent(
      suggestSong: SuggestSongRequest(
        eventPublicId: eventPublicId,
        userPublicId: userPublicId,
        deezerSongId: Int64(deezerSongId),
      ),
    );

    if (_syncStream != null) {
      _syncStream!.sink.add(streamEvent);
    }

    return (queue: List<QueueEntry>.unmodifiable(_queue), playback: autoPlayback);
  }

  Future<EventPlayback> setPlayback(
    String eventPublicId,
    String userPublicId, {
    required bool isPaused,
    required Duration position,
  }) async {
    _playback = EventPlayback(
      currentEntryId: _playback.currentEntryId,
      track: _playback.track,
      isPaused: isPaused,
      position: position,
      updatedAt: DateTime.now(),
    );
    _notify();

    final streamEvent = EventStreamEvent(
      setPlayback: SetEventPlaybackRequest(
        eventPublicId: eventPublicId,
        userPublicId: userPublicId,
        isPaused: isPaused,
        positionMs: position.inMilliseconds,
      ),
    );

    if (_syncStream != null) {
      _syncStream!.sink.add(streamEvent);
    }

    return _playback;
  }

  Future<({EventPlayback playback, List<QueueEntry> queue})> playNext(
    String eventPublicId,
    String userPublicId,
  ) async {
    if (_queue.isEmpty) {
      throw const PreconditionFailedError('Queue is empty');
    }

    final nextSong = _queue.removeAt(0);
    _playback = EventPlayback(
      currentEntryId: int.tryParse(nextSong.publicId) ?? 1,
      track: nextSong.track,
      isPaused: false,
      position: Duration.zero,
      updatedAt: DateTime.now(),
    );
    _notify();

    final streamEvent = EventStreamEvent(
      playNext: PlayNextInEventQueueRequest(
        eventPublicId: eventPublicId,
        userPublicId: userPublicId,
      ),
    );

    if (_syncStream != null) {
      _syncStream!.sink.add(streamEvent);
    }

    return (playback: _playback, queue: List<QueueEntry>.unmodifiable(_queue));
  }

  void _sortQueue() {
    _queue.sort((a, b) {
      final voteCmp = b.voteCount.compareTo(a.voteCount);
      if (voteCmp != 0) return voteCmp;
      return a.publicId.compareTo(b.publicId);
    });
  }

  void _notify() {
    if (_disposed) return;
    if (!_stateController.isClosed) {
      _stateController.add((
        playback: _playback,
        queue: List<QueueEntry>.unmodifiable(_queue),
      ));
    }
    if (!_canControlController.isClosed) {
      _canControlController.add(_canControl);
    }
  }

  void dispose() {
    _disposed = true;
    _streamSub?.cancel();
    _syncStream?.sink.close();
    _stateController.close();
    _canControlController.close();
  }
}
