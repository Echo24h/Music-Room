import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:chihuahua/chihuahua.dart';
import 'package:app/core/database/database.dart' hide Playlist;
import 'package:app/gen/music_room/v1/dto/playlist.model.dart' as $m;
import 'package:app/gen/music_room/v1/services/playlist/drift_playlist_persistence.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_state.dart';

/// The generated Drift adapters hold their database as `dynamic`, so a wrong
/// type (`List<dynamic>` vs `List<Track>`, `Future<dynamic>` vs `Future<Null>`)
/// or a bad primary key only fails at runtime. These tests run them for real.
void main() {
  late AppDatabase db;
  late DriftPlaylistPersistenceAdapter<AppDatabase> playlists;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.init();
    playlists = DriftPlaylistPersistenceAdapter<AppDatabase>(db);
  });

  tearDown(() async {
    await db.close();
  });

  $m.Track track(String id, {String key = 'a0'}) => $m.Track(
        trackId: id,
        title: 'Song $id',
        artist: 'Artist',
        durationMs: Int64(30000),
        positionMs: Int64.ZERO,
        isDeleted: false,
        isArchived: false,
        lamportClock: Int64(1),
        clientId: 'c1',
        isOver: Int64.ZERO,
        restoreSequence: Int64.ZERO,
        fractionalKey: key,
        voteCount: Int64.ZERO,
      );

  PlaylistState state(String id, List<$m.Track> tracks) => PlaylistState(
        aggregateId: id,
        isDeleted: false,
        status: $m.PlaylistLifeCycleState.STATUS_ALIVE,
        lamportClock: (clock: Int64(1), clientId: 'c1'),
        visibility: 'public',
        editLicense: 'everyone',
        title: 'Playlist $id',
        tracks: tracks,
      );

  group('playlist adapter', () {
    test('canonical snapshot returns a typed List<Track>', () async {
      await playlists.upsertClock(
        id: 'p1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await playlists.insertPlaylist(
        aggregateId: 'p1',
        isDeleted: false,
        status: $m.PlaylistLifeCycleState.STATUS_ALIVE,
        title: 'P1',
        visibility: 'public',
        editLicense: 'everyone',
        isLoading: false,
      );
      await playlists.upsertClock(
        id: 'p1:t1',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await playlists.insertTrack(
        trackId: 't1',
        playlistId: 'p1',
        title: 'Song',
        artist: 'Artist',
        durationMs: Int64(30000),
        positionMs: Int64.ZERO,
        isDeleted: false,
        isArchived: false,
        isOver: Int64.ZERO,
        restoreSequence: Int64.ZERO,
        fractionalKey: 'a0',
      );

      final loaded = await playlists.loadPlaylistCanonicalSnapshot('p1');

      expect(loaded, isNotNull);
      expect(loaded!.tracks, isA<List<$m.Track>>());
      expect(loaded.tracks.single.trackId, 't1');
    });

    test('view snapshot round-trips with a typed List<Track>', () async {
      await playlists.savePlaylistViewSnapshot(state('p1', [track('t1')]));

      final loaded = await playlists.loadPlaylistViewSnapshot('p1');

      expect(loaded!.tracks, isA<List<$m.Track>>());
      expect(loaded.tracks.single.trackId, 't1');
    });

    test('the same track can live in two playlists', () async {
      await playlists.savePlaylistViewSnapshot(state('p1', [track('shared')]));
      await playlists.savePlaylistViewSnapshot(state('p2', [track('shared')]));

      expect((await playlists.loadPlaylistViewSnapshot('p1'))!.tracks, hasLength(1));
      expect((await playlists.loadPlaylistViewSnapshot('p2'))!.tracks, hasLength(1));
    });

    test('saving a view snapshot twice replaces the tracks', () async {
      await playlists.savePlaylistViewSnapshot(state('p1', [track('t1'), track('t2', key: 'a1')]));
      await playlists.savePlaylistViewSnapshot(state('p1', [track('t1')]));

      final loaded = await playlists.loadPlaylistViewSnapshot('p1');
      expect(loaded!.tracks.map((t) => t.trackId), ['t1']);
    });
    test('deletePlaylistViewSnapshot removes view row and track views', () async {
      await playlists.savePlaylistViewSnapshot(state('p1', [track('t1')]));

      expect(await playlists.loadPlaylistViewSnapshot('p1'), isNotNull);

      await playlists.deletePlaylistViewSnapshot('p1');
      expect(await playlists.loadPlaylistViewSnapshot('p1'), isNull);
    });

    test('deletePlaylist removes canonical playlist', () async {
      await playlists.insertPlaylist(
        aggregateId: 'p1',
        isDeleted: false,
        status: $m.PlaylistLifeCycleState.STATUS_ALIVE,
        title: 'P1',
        visibility: 'public',
        editLicense: 'everyone',
        isLoading: false,
      );

      await playlists.deletePlaylist('p1');
      expect(await playlists.loadPlaylistCanonicalSnapshot('p1'), isNull);
    });

    test('resetAllViewsToCanonical repopulates playlist views from canonical tables', () async {
      await playlists.upsertClock(
        id: 'p1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await playlists.insertPlaylist(
        aggregateId: 'p1',
        isDeleted: false,
        status: $m.PlaylistLifeCycleState.STATUS_ALIVE,
        title: 'Canon P1',
        visibility: 'public',
        editLicense: 'everyone',
        isLoading: false,
      );
      await playlists.upsertClock(
        id: 'p1:t1',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await playlists.insertTrack(
        trackId: 't1',
        playlistId: 'p1',
        title: 'Canon Song',
        artist: 'Artist',
        durationMs: Int64(30000),
        positionMs: Int64.ZERO,
        isDeleted: false,
        isArchived: false,
        isOver: Int64.ZERO,
        restoreSequence: Int64.ZERO,
        fractionalKey: 'a0',
      );

      // Save a different view state
      await playlists.savePlaylistViewSnapshot(state('p1', [track('view-only')]));

      // Reset to canonical
      await playlists.resetAllViewsToCanonical();

      final reloaded = await playlists.loadPlaylistViewSnapshot('p1');
      expect(reloaded, isNotNull);
      expect(reloaded!.title, 'Canon P1');
      expect(reloaded.tracks.map((t) => t.trackId), ['t1']);
    });

    test('updatePlaylistCanonicalCapabilities updates capabilities in canonical table', () async {
      await playlists.insertPlaylist(
        aggregateId: 'p1',
        isDeleted: false,
        status: $m.PlaylistLifeCycleState.STATUS_ALIVE,
        title: 'P1',
        visibility: 'public',
        editLicense: 'everyone',
        isLoading: false,
      );

      final caps = LocalCapabilities(permissions: {'can_add'});
      await playlists.updatePlaylistCanonicalCapabilities(
        aggregateId: 'p1',
        capabilities: caps,
      );

      final row = await (db.select(db.playlists)..where((t) => t.aggregateId.equals('p1'))).getSingleOrNull();
      expect(row, isNotNull);
      expect(row!.capabilities.toJson(), caps.toJson());
    });

    test('getPendingCommandsForAggregate returns empty list when none enqueued', () async {
      final commands = await playlists.getPendingCommandsForAggregate('p1');
      expect(commands, isEmpty);
    });

    test('runInTransaction accepts a void callback (T inferred as Null)', () async {
      await expectLater(
        playlists.runInTransaction<void>(() async {}),
        completes,
      );
    });

    test('runInTransaction returns the callback value with the right type', () async {
      final value = await playlists.runInTransaction<int>(() async => 42);
      expect(value, 42);
    });
  });
}
