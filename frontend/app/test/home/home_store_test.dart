import 'package:flutter_test/flutter_test.dart';
import 'package:chihuahua/chihuahua.dart';
import 'package:drift/native.dart';

import 'package:app/shell/stores/home_store.dart';
import 'package:app/core/database/database.dart' hide Playlist, Event, User;
import 'package:app/gen/music_room/v1/dto/playlist.model.dart';
import 'package:app/gen/music_room/v1/dto/event.model.dart';
import 'package:app/core/chihuahua/app_chihuahua_config.dart';
import 'package:app/core/chihuahua/app_internet_provider.dart';
import 'package:app/core/chihuahua/app_auth_provider.dart';
import 'package:app/core/storage/token_storage_service.dart';
import '../mocks/mock_flutter_secure_storage.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase appDatabase;
  late ChihuahuaClient client;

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
  });

  tearDown(() async {
    await appDatabase.close();
  });

  test('HomeStore streams playlists and events directly from database watch streams without summary network calls', () async {
    final homeStore = HomeStore(
      client,
      'user-1',
      db: appDatabase,
    );

    await homeStore.start();
    await pumpEventQueue();

    // Initially empty
    expect(homeStore.playlists.value.data, isEmpty);
    expect(homeStore.events.value.data?.current, isEmpty);

    // Insert a playlist into db.playlists
    await appDatabase.into(appDatabase.playlists).insert(
      PlaylistsCompanion.insert(
        aggregateId: 'pl-100',
        status: PlaylistLifeCycleState.STATUS_ALIVE,
        title: 'Offline Rock Playlist',
      ),
    );
    await pumpEventQueue();

    // Verify HomeStore playlists was reactively updated
    expect(homeStore.playlists.value.data, isNotEmpty);
    expect(homeStore.playlists.value.data!.first.publicId, equals('pl-100'));
    expect(homeStore.playlists.value.data!.first.name, equals('Offline Rock Playlist'));

    // Insert an event into db.events
    await appDatabase.into(appDatabase.events).insert(
      EventsCompanion.insert(
        aggregateId: 'ev-200',
        status: EventLifeCycleState.EVENT_STATUS_LIVE,
      ),
    );
    await pumpEventQueue();

    // Verify HomeStore events was reactively updated
    expect(homeStore.events.value.data, isNotNull);
    final allEvents = [
      ...homeStore.events.value.data!.past,
      ...homeStore.events.value.data!.current,
      ...homeStore.events.value.data!.upcoming,
    ];
    expect(allEvents.any((e) => e.publicId == 'ev-200'), isTrue);

    homeStore.stop();
  });
}
