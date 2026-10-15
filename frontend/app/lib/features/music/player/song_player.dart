import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'package:app/core/models/event/event_playback.dart';

/// Plays Deezer previews on this device, outside any event: a playlist from
/// the song tapped in it, in a loop. The mini player bar and its sheet show it
/// (song_player_sheet.dart).
///
/// One for the whole app (main.dart), so the music keeps playing while the
/// user moves between tabs. Local only: the server knows nothing about it,
/// unlike an event's playback (event_audio_output.dart).
class SongPlayer extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();

  /// The song again, from Deezer through the backend (SongSearchApi.getSong),
  /// for a fresh preview link: a stored one is signed for 15 minutes, and the
  /// demo data stores none. Null in tests.
  final Future<EventTrack> Function(int deezerId)? _refetch;

  /// The songs of the playlist being played, the playable ones only.
  List<EventTrack> _queue = const [];
  int _index = 0;

  /// The song loaded, playing or paused; null before the first one.
  EventTrack? get current => _queue.isEmpty ? null : _queue[_index];

  bool get playing => _player.playing;
  Duration get position => _player.position;
  Stream<Duration> get positionStream => _player.positionStream;

  SongPlayer({Future<EventTrack> Function(int deezerId)? refetch}) : _refetch = refetch {
    _player.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && _player.playing) {
        // The preview ran out: on to the next song, the first one after the
        // last. Never a "finished" state, which media_kit on Linux makes
        // awkward (a completed song reports 0 and ignores seeks).
        next();
      }
      notifyListeners();
    });
  }

  /// Plays [tracks] from [index]. Songs that cannot play are skipped: no
  /// preview and no Deezer id to ask for one.
  Future<void> playAll(List<EventTrack> tracks, int index) async {
    final start = tracks[index];
    _queue = tracks.where(canPlay).toList();
    final at = _queue.indexOf(start);
    if (at < 0) return;
    await _load(at);
  }

  Future<void> _load(int index) async {
    _index = index;
    notifyListeners();
    try {
      // Asked for here, when the song is about to play, not when the
      // playlist was opened: by the time a long playlist gets to a song, the
      // link it was listed with may have expired.
      var track = current!;
      if (!previewUsable(track.previewUrl, DateTime.now()) && _refetch != null && track.deezerId != 0) {
        final fresh = (await _refetch(track.deezerId)).previewUrl;
        track = EventTrack(
          deezerId: track.deezerId,
          title: track.title,
          artist: track.artist,
          album: track.album,
          coverUrl: track.coverUrl,
          previewUrl: fresh,
          duration: track.duration,
        );
        // Another song was picked while this one was being asked for.
        if (_index != index) return;
        _queue = [..._queue]..[index] = track;
      }
      final url = track.previewUrl;
      if (url == null) return;
      await _player.setUrl(url);
      // play() completes when playback stops, not when it starts.
      _player.play();
    } catch (error) {
      // An expired Deezer URL or no network: the song shows, silent.
      debugPrint('Song player: $error');
    }
  }

  void toggle() => _player.playing ? _player.pause() : _player.play();

  /// The next song, the first one after the last.
  Future<void> next() => _load((_index + 1) % _queue.length);

  /// Back to the start of the song, or to the previous one (the last one
  /// before the first) when already near the start, as most players do.
  Future<void> previous() async {
    if (_player.position < const Duration(seconds: 3)) {
      await _load((_index - 1 + _queue.length) % _queue.length);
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

/// Whether [track] can be played: it has a preview link, or a Deezer id to
/// ask for one.
bool canPlay(EventTrack track) => track.previewUrl != null || track.deezerId != 0;

/// Whether [track] is the same song as [other], whatever their preview links
/// (they change: [SongPlayer] refreshes them).
bool sameSong(EventTrack? track, EventTrack other) => track != null &&
    (track.deezerId != 0 ? track.deezerId == other.deezerId : track == other);

/// A link with at least a minute left. Deezer signs a preview link for 15
/// minutes ("...hdnea=exp=1760000000~acl=..."); a link with no expiry in it
/// is taken as good. Same rule as the backend's (internal/event/preview.go).
bool previewUsable(String? url, DateTime now) {
  if (url == null || url.isEmpty) return false;
  final match = RegExp(r'exp=(\d+)').firstMatch(url);
  if (match == null) return true;
  final expiry = int.parse(match.group(1)!);
  return now.millisecondsSinceEpoch ~/ 1000 < expiry - 60;
}
