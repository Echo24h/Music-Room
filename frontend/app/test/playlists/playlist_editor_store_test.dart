import 'package:flutter_test/flutter_test.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:drift/native.dart';

import 'package:app/aggregates/playlist/domain/playlist.dart';
import 'package:app/aggregates/playlist/presentation/stores/playlist_editor_store.dart';
import 'package:app/core/database/database.dart' hide Playlist;
import 'package:app/core/models/event/event_playback.dart';
import 'package:app/core/chihuahua/app_chihuahua_config.dart';
import 'package:app/core/chihuahua/app_internet_provider.dart';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/storage/token_storage_service.dart';
import 'package:app/gen/music_room/v1/dto/playlist.model.dart' as $m;
import 'package:app/gen/music_room/v1/services/playlist/drift_playlist_persistence.dart';
import 'package:app/gen/music_room/v1/services/playlist/playlist_repository.dart';
import '../mocks/mock_flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDatabase;
  late ChihuahuaClient client;
  late LocalClockManager clockManager;
  late PlaylistEditor editor;
  late PlaylistEditorStore store;

  setUp(() async {
    FlutterSecureStoragePlatform.instance = FakeFlutterSecureStoragePlatform();
    final tokenStorage = TokenStorageService();
    final authProvider = AppAuthProvider(storage: tokenStorage);
    await authProvider.init();

    appDatabase = AppDatabase(NativeDatabase.memory());
    await appDatabase.init();

    final config = AppChihuahuaConfig(serverUri: Uri.parse('http://127.0.0.1:8080'));
    final internetProvider = AppInternetProvider();
    client = Client(
      config: config,
      internetProvider: internetProvider,
      authProvider: authProvider,
      storage: appDatabase,
    );
    authProvider.attachClient(client);

    clockManager = LocalClockManager(clientId: 'user-123', initialClock: Int64.ZERO);

    // Initial playlist with a track that has an EMPTY fractionalKey (reproducing user scenario)
    final initialTrack = $m.Track(
      trackId: '1001',
      title: 'Existing Song',
      artist: 'Existing Artist',
      durationMs: Int64(180000),
      positionMs: Int64.ZERO,
      isDeleted: false,
      isArchived: false,
      lamportClock: Int64.ZERO,
      clientId: 'user-123',
      isOver: Int64.ZERO,
      restoreSequence: Int64.ZERO,
      fractionalKey: '', // Empty fractionalKey!
      voteCount: Int64.ZERO,
    );

    final playlist = Playlist(
      aggregateId: 'playlist-1',
      clockManager: clockManager,
      title: 'My Playlist',
      tracks: [initialTrack],
    );

    final persistence = DriftPlaylistPersistenceAdapter(appDatabase);
    editor = PlaylistEditor(playlist, client, persistence);

    store = PlaylistEditorStore(
      editor: editor,
      clockManager: clockManager,
      userPublicId: 'user-123',
      db: appDatabase,
    );
    await store.start();
  });

  tearDown(() async {
    store.stop();
    await appDatabase.close();
  });

  test('adding a song to a playlist with empty fractionalKey does not crash with RangeError', () async {
    const newSong = EventTrack(
      deezerId: 2002,
      title: 'New Deezer Song',
      artist: 'New Artist',
      duration: Duration(seconds: 210),
      coverUrl: 'https://cdn-images.deezer.com/images/cover/abc.jpg',
    );

    // Should complete successfully without RangeError
    await expectLater(store.add(newSong), completes);
    await pumpEventQueue();

    // Verify track was added to aggregate and store
    final songs = store.songs.value.data ?? [];
    expect(songs.length, equals(2));

    final addedEntry = songs.firstWhere((e) => e.track.deezerId == 2002);
    expect(addedEntry.track.title, equals('New Deezer Song'));
    expect(addedEntry.track.coverUrl, equals('https://cdn-images.deezer.com/images/cover/abc.jpg'));
    expect(addedEntry.fractionalKey, isNotEmpty);
  });

  test('album cover is preserved and displayed for newly added tracks', () async {
    const trackWithCover = EventTrack(
      deezerId: 3003,
      title: 'Song with Cover',
      artist: 'Artist',
      duration: Duration(seconds: 180),
      coverUrl: 'https://e-cdns-images.dzcdn.net/images/cover/123/250x250-000000-80-0-0.jpg',
    );

    await store.add(trackWithCover);
    await pumpEventQueue();

    final songs = store.songs.value.data ?? [];
    final entry = songs.firstWhere((e) => e.track.deezerId == 3003);
    expect(entry.track.coverUrl, equals('https://e-cdns-images.dzcdn.net/images/cover/123/250x250-000000-80-0-0.jpg'));
  });

  test('moving a song when tracks have empty fractionalKey does not crash', () async {
    // Add two tracks
    const song1 = EventTrack(
      deezerId: 4001,
      title: 'Song 1',
      artist: 'Artist 1',
      duration: Duration(seconds: 150),
    );
    const song2 = EventTrack(
      deezerId: 4002,
      title: 'Song 2',
      artist: 'Artist 2',
      duration: Duration(seconds: 160),
    );

    await store.add(song1);
    await store.add(song2);
    await pumpEventQueue();

    // Moving index 0 to 1 should not crash
    await expectLater(store.move(0, 1), completes);
    await pumpEventQueue();
  });

  test('covers are cached into session_metadata in database and restored on start', () async {
    const trackWithCover = EventTrack(
      deezerId: 5005,
      title: 'Cached Song',
      artist: 'Cached Artist',
      duration: Duration(seconds: 200),
      coverUrl: 'https://cdn.example.com/cover5005.jpg',
    );

    await store.add(trackWithCover);
    await pumpEventQueue();

    // Verify written to database session_metadata
    final metaRow = await (appDatabase.select(appDatabase.sessionMetadata)
          ..where((t) => t.key.equals('cover:5005')))
        .getSingleOrNull();
    expect(metaRow, isNotNull);
    expect(metaRow!.value, equals('https://cdn.example.com/cover5005.jpg'));

    // Verify a fresh store restores from database session_metadata on start
    final freshStore = PlaylistEditorStore(
      editor: editor,
      clockManager: clockManager,
      userPublicId: 'user-123',
      db: appDatabase,
    );
    await freshStore.start();

    final songs = freshStore.songs.value.data ?? [];
    final entry = songs.firstWhere((e) => e.track.deezerId == 5005);
    expect(entry.track.coverUrl, equals('https://cdn.example.com/cover5005.jpg'));
    freshStore.stop();
  });
}
