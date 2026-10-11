import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/database/database.dart' hide User;
import 'package:app/gen/music_room/v1/services/user/drift_user_persistence.dart';
import 'package:app/gen/music_room/v1/services/user/user_state.dart';

void main() {
  late AppDatabase db;
  late DriftUserPersistenceAdapter<AppDatabase> users;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.init();
    users = DriftUserPersistenceAdapter<AppDatabase>(db);
  });

  tearDown(() async {
    await db.close();
  });

  UserState userState({
    String id = 'u1',
    String firstName = 'Ada',
    String lastName = 'Lovelace',
    String bio = 'Mathematician',
    String city = 'London',
    String countryCode = 'GB',
  }) =>
      UserState(
        aggregateId: id,
        isDeleted: false,
        firstName: firstName,
        lastName: lastName,
        bio: bio,
        birthDate: '1815-12-10',
        city: city,
        countryCode: countryCode,
        phoneNumber: '+44123456789',
        firstNameVisibility: 'public',
        lastNameVisibility: 'public',
        bioVisibility: 'public',
        birthDateVisibility: 'friends_only',
        locationVisibility: 'public',
        phoneVisibility: 'private',
        preferencesVisibility: 'public',
      );

  group('DriftUserPersistenceAdapter', () {
    test('canonical snapshot returns persisted user profile', () async {
      await users.upsertClock(
        id: 'u1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await users.insertUser(
        aggregateId: 'u1',
        isDeleted: false,
        firstName: 'Alan',
        lastName: 'Turing',
        bio: 'Cryptanalyst',
        birthDate: '1912-06-23',
        city: 'London',
        countryCode: 'GB',
        phoneNumber: '+44987654321',
        firstNameVisibility: 'public',
        lastNameVisibility: 'public',
        bioVisibility: 'public',
        birthDateVisibility: 'friends_only',
        locationVisibility: 'public',
        phoneVisibility: 'private',
        preferencesVisibility: 'public',
        isLoading: false,
      );

      final loaded = await users.loadUserCanonicalSnapshot('u1');

      expect(loaded, isNotNull);
      expect(loaded!.aggregateId, 'u1');
      expect(loaded.firstName, 'Alan');
      expect(loaded.lastName, 'Turing');
      expect(loaded.bio, 'Cryptanalyst');
      expect(loaded.city, 'London');
    });

    test('view snapshot round-trips with all visibility scopes', () async {
      await users.upsertClock(
        id: 'u1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await users.saveUserViewSnapshot(userState(
        id: 'u1',
        firstName: 'Ada',
        lastName: 'Lovelace',
        bio: 'First Programmer',
      ));

      final loaded = await users.loadUserViewSnapshot('u1');

      expect(loaded, isNotNull);
      expect(loaded!.aggregateId, 'u1');
      expect(loaded.firstName, 'Ada');
      expect(loaded.lastName, 'Lovelace');
      expect(loaded.bio, 'First Programmer');
      expect(loaded.birthDateVisibility, 'friends_only');
      expect(loaded.phoneVisibility, 'private');
    });

    test('saving view snapshot twice updates the profile fields', () async {
      await users.upsertClock(
        id: 'u1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await users.saveUserViewSnapshot(userState(id: 'u1', firstName: 'Ada'));
      await users.saveUserViewSnapshot(userState(id: 'u1', firstName: 'Augusta'));

      final loaded = await users.loadUserViewSnapshot('u1');
      expect(loaded!.firstName, 'Augusta');
    });

    test('deleteUserViewSnapshot removes user view row', () async {
      await users.upsertClock(
        id: 'u1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await users.saveUserViewSnapshot(userState(id: 'u1'));

      expect(await users.loadUserViewSnapshot('u1'), isNotNull);

      await users.deleteUserViewSnapshot('u1');
      expect(await users.loadUserViewSnapshot('u1'), isNull);
    });

    test('deleteUser removes canonical user row', () async {
      await users.insertUser(
        aggregateId: 'u1',
        isDeleted: false,
        firstName: 'Ada',
        lastName: 'Lovelace',
        bio: null,
        birthDate: null,
        city: null,
        countryCode: null,
        phoneNumber: null,
        firstNameVisibility: 'public',
        lastNameVisibility: 'public',
        bioVisibility: 'public',
        birthDateVisibility: 'public',
        locationVisibility: 'public',
        phoneVisibility: 'public',
        preferencesVisibility: 'public',
        isLoading: false,
      );

      await users.deleteUser('u1');
      expect(await users.loadUserCanonicalSnapshot('u1'), isNull);
    });

    test('resetAllViewsToCanonical repopulates user views from canonical table', () async {
      await users.upsertClock(
        id: 'u1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await users.insertUser(
        aggregateId: 'u1',
        isDeleted: false,
        firstName: 'Grace',
        lastName: 'Hopper',
        bio: 'Compiler Pioneer',
        birthDate: '1906-12-09',
        city: 'New York',
        countryCode: 'US',
        phoneNumber: null,
        firstNameVisibility: 'public',
        lastNameVisibility: 'public',
        bioVisibility: 'public',
        birthDateVisibility: 'public',
        locationVisibility: 'public',
        phoneVisibility: 'public',
        preferencesVisibility: 'public',
        isLoading: false,
      );

      // Overwrite view snapshot with different content
      await users.saveUserViewSnapshot(userState(id: 'u1', firstName: 'ViewOnly'));

      // Reset to canonical
      await users.resetAllViewsToCanonical();

      final reloaded = await users.loadUserViewSnapshot('u1');
      expect(reloaded, isNotNull);
      expect(reloaded!.firstName, 'Grace');
      expect(reloaded.lastName, 'Hopper');
    });

    test('updateUserCanonicalCapabilities updates aggregate capabilities in canonical table', () async {
      await users.insertUser(
        aggregateId: 'u1',
        isDeleted: false,
        firstName: 'Ada',
        lastName: 'Lovelace',
        bio: null,
        birthDate: null,
        city: null,
        countryCode: null,
        phoneNumber: null,
        firstNameVisibility: 'public',
        lastNameVisibility: 'public',
        bioVisibility: 'public',
        birthDateVisibility: 'public',
        locationVisibility: 'public',
        phoneVisibility: 'public',
        preferencesVisibility: 'public',
        isLoading: false,
      );

      final caps = LocalCapabilities(permissions: {'can_edit'});
      await users.updateUserCanonicalCapabilities(
        aggregateId: 'u1',
        capabilities: caps,
      );

      final row = await (db.select(db.users)..where((t) => t.aggregateId.equals('u1'))).getSingleOrNull();
      expect(row, isNotNull);
      expect(row!.capabilities.toJson(), caps.toJson());
    });

    test('runInTransaction handles void and typed returns', () async {
      await expectLater(
        users.runInTransaction<void>(() async {}),
        completes,
      );

      final result = await users.runInTransaction<int>(() async => 100);
      expect(result, 100);
    });

    test('getPendingCommandsForAggregate returns empty list when none enqueued', () async {
      final commands = await users.getPendingCommandsForAggregate('u1');
      expect(commands, isEmpty);
    });
  });
}
