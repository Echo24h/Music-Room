import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'package:app/core/models/event/event_playback.dart';

/// Plays Deezer previews on this device, outside any event: a playlist from
/// the song tapped in it. The mini player bar and its sheet show it
/// (song_player_sheet.dart).
///
/// One for the whole app (main.dart), so the music keeps playing while the
/// user moves between tabs. Local only: the server knows nothing about it,
/// unlike an event's playback (event_audio_output.dart).
class SongPlayer extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  /// The songs of the playlist being played, the playable ones only.
  List<EventTrack> _queue = const [];
  int _index = 0;

  /// The song loaded, playing or paused; null before the first one.
  EventTrack? get current => _queue.isEmpty ? null : _queue[_index];

  bool get playing => _player.playing;
  Duration get position => _player.position;
  Stream<Duration> get positionStream => _player.positionStream;
  bool get hasNext => _index + 1 < _queue.length;

  SongPlayer() {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && _player.playing) {
        // The preview ran out: on to the next song, or back to the start of
        // the last one, paused.
        if (hasNext) {
          _load(_index + 1);
        } else {
          _player.pause();
          _player.seek(Duration.zero);
        }
      }
      notifyListeners();
    });
  }

  /// Plays [tracks] from [index]. Songs with no preview are skipped.
  Future<void> playAll(List<EventTrack> tracks, int index) async {
    final start = tracks[index];
    _queue = tracks.where((t) => t.previewUrl != null).toList();
    final at = _queue.indexOf(start);
    if (at < 0) return;
    await _load(at);
  }

  Future<void> _load(int index) async {
    _index = index;
    notifyListeners();
    try {
      await _player.setUrl(current!.previewUrl!);
      // play() completes when playback stops, not when it starts.
      _player.play();
    } catch (error) {
      // An expired Deezer URL or no network: the song shows, silent.
      debugPrint('Song player: $error');
    }
  }

  void toggle() => _player.playing ? _player.pause() : _player.play();

  Future<void> next() async {
    if (hasNext) await _load(_index + 1);
  }

  /// Back to the start of the song, or to the previous one when already
  /// near the start, as most players do.
  Future<void> previous() async {
    if (_player.position < const Duration(seconds: 3) && _index > 0) {
      await _load(_index - 1);
    } else {
      await seek(Duration.zero);
    }
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
    notifyListeners();
  }

  /// Stops this player, for when an event's speaker takes over.
  Future<void> pause() => _player.pause();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
