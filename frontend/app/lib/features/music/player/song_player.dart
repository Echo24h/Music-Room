import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'package:app/core/models/event/event_playback.dart';

/// Plays one song's Deezer preview on this device, outside any event: a song
/// tapped in a playlist. The Player tab shows it.
///
/// One for the whole app (main.dart), so the music keeps playing while the
/// user moves between tabs. Local only: the server knows nothing about it,
/// unlike an event's playback (event_audio_output.dart).
class SongPlayer extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  EventTrack? _current;

  /// The song loaded, playing or paused; null before the first one.
  EventTrack? get current => _current;

  bool get playing => _player.playing;

  SongPlayer() {
    _player.playerStateStream.listen((state) {
      // The preview ran out: back to the start, paused, so play replays it.
      if (state.processingState == ProcessingState.completed) {
        _player.pause();
        _player.seek(Duration.zero);
      }
      notifyListeners();
    });
  }

  /// Plays [track] from the start. Does nothing for a song with no preview.
  Future<void> play(EventTrack track) async {
    final url = track.previewUrl;
    if (url == null) return;
    _current = track;
    notifyListeners();
    try {
      await _player.setUrl(url);
      // play() completes when playback stops, not when it starts.
      _player.play();
    } catch (error) {
      // An expired Deezer URL or no network: the song shows, silent.
      debugPrint('Song player: $error');
    }
  }

  void toggle() => _player.playing ? _player.pause() : _player.play();

  /// Stops this player, for when an event's speaker takes over.
  Future<void> pause() => _player.pause();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
