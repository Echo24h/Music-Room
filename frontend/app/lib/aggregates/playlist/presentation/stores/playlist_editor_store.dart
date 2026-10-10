import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/models/playlist/playlist_details.dart';
import 'package:app/core/sources/source_state.dart';
import 'package:app/aggregates/playlist/domain/playlist_editor.dart';

/// The playlist page store: one playlist, its songs, and the edits to them.
///
/// Fully stream-driven via [PlaylistEditor]. No timers, no polling!
/// Optimistic CRDT updates flow reactively via [editor.contentsStream].
class PlaylistEditorStore {
  final PlaylistEditor editor;

  final ValueNotifier<ItemState<PlaylistDetails>> details = ValueNotifier(ItemState.initial());
  final ValueNotifier<ListState<PlaylistEntry>> songs = ValueNotifier(ListState.initial());
  final ValueNotifier<bool> canEdit = ValueNotifier(false);

  StreamSubscription<PlaylistContents>? _streamSub;
  StreamSubscription<bool>? _canEditSub;
  bool _stopped = false;

  PlaylistEditorStore(this.editor);

  Future<void> start() async {
    _streamSub = editor.contentsStream.listen((contents) {
      _show(contents, force: true);
    });
    _canEditSub = editor.canEditStream.listen((can) {
      _set(canEdit, can);
    });

    final cached = editor.currentContents;
    if (cached != null) {
      _show(cached);
    }
    _set(canEdit, editor.canEdit);

    await refresh();
  }

  void stop() {
    _stopped = true;
    _streamSub?.cancel();
    _canEditSub?.cancel();
    details.dispose();
    songs.dispose();
    canEdit.dispose();
  }

  Future<void> refresh() async {
    _set(details, ItemState.loading(details.value.data));
    _set(songs, ListState.loading(songs.value.data));
    try {
      final result = await editor.openPlaylist(editor.publicId, editor.userPublicId);
      _show((details: result.details, songs: result.songs), force: true);
      _set(canEdit, result.canEdit);
    } on AppError catch (error) {
      _set(details, ItemState.error(error, details.value.data));
      _set(songs, ListState.error(error, songs.value.data));
    }
  }

  Future<void> add(EventTrack track, {bool allowDuplicate = false}) async {
    await editor.addSong(
      editor.publicId,
      editor.userPublicId,
      track.deezerId,
      allowDuplicate: allowDuplicate,
    );
  }

  Future<void> remove(PlaylistEntry entry) async {
    await editor.removeSong(
      editor.publicId,
      editor.userPublicId,
      entry.id,
    );
  }

  Future<void> move(int from, int to) async {
    final shown = [...?songs.value.data];
    if (from == to || from < 0 || from >= shown.length || to < 0 || to >= shown.length) {
      return;
    }
    final entry = shown.removeAt(from);
    shown.insert(to, entry);
    _set(songs, _whole(shown));

    final after = to == 0 ? 0 : shown[to - 1].id;
    await editor.moveSong(
      editor.publicId,
      editor.userPublicId,
      entry.id,
      afterEntryId: after,
    );
  }

  bool _show(PlaylistContents contents, {bool force = false}) {
    final shown = details.value.data?.revision;
    if (!force && shown != null && contents.details.revision < shown) {
      _set(details, ItemState.success(details.value.data!));
      _set(songs, _whole(songs.value.data ?? const []));
      return false;
    }
    _set(details, ItemState.success(contents.details));
    _set(songs, _whole(contents.songs));
    return true;
  }

  static ListState<PlaylistEntry> _whole(List<PlaylistEntry> entries) =>
      ListState.success(entries, hasReachedEnd: true);

  void _set<T>(ValueNotifier<T> notifier, T value) {
    if (!_stopped) {
      notifier.value = value;
    }
  }
}
