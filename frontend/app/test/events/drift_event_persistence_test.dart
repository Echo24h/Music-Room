import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';

import 'package:chihuahua/chihuahua.dart';
import 'package:app/core/database/database.dart' hide Event;
import 'package:app/gen/music_room/v1/dto/event.model.dart' as $e;
import 'package:app/gen/music_room/v1/services/event/drift_event_persistence.dart';
import 'package:app/gen/music_room/v1/services/event/event_state.dart';

void main() {
  late AppDatabase db;
  late DriftEventPersistenceAdapter<AppDatabase> events;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    await db.init();
    events = DriftEventPersistenceAdapter<AppDatabase>(db);
  });

  tearDown(() async {
    await db.close();
  });

  $e.QueueEntry entry(String id, {String key = 'a0'}) => $e.QueueEntry(
        id: Int64.ZERO,
        publicId: 'pub-$id',
        eventId: Int64.ZERO,
        voteCount: Int64(3),
        scoreReachedAt: Int64(100),
        suggestedById: Int64(42),
        viewerHasVoted: true,
        isDeleted: false,
        lamportClock: Int64(1),
        clientId: 'c1',
        queueEntryPublicId: id,
        fractionalKey: key,
      );

  EventState eventState(String id, List<$e.QueueEntry> entries) => EventState(
        aggregateId: id,
        isDeleted: false,
        status: $e.EventLifeCycleState.EVENT_STATUS_SCHEDULED,
        lamportClock: (clock: Int64(1), clientId: 'c1'),
        voteLicense: 'everyone',
        voteCount: Int64(5),
        currentTrackId: 'track-current',
        isPaused: false,
        positionMs: 12000,
        queueEntries: entries,
      );

  group('DriftEventPersistenceAdapter', () {
    test('canonical snapshot returns a typed List<QueueEntry>', () async {
      await events.upsertClock(
        id: 'e1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await events.insertEvent(
        aggregateId: 'e1',
        isDeleted: false,
        status: $e.EventLifeCycleState.EVENT_STATUS_SCHEDULED,
        voteLicense: 'everyone',
        voteCount: Int64(5),
        currentTrackId: 'track-1',
        isPaused: false,
        positionMs: 0,
        isLoading: false,
      );
      await events.upsertClock(
        id: 'e1:q1',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await events.insertQueueEntry(
        queueEntryPublicId: 'q1',
        eventId: 'e1',
        publicId: 'pub-q1',
        voteCount: Int64(3),
        scoreReachedAt: Int64(100),
        suggestedById: Int64(7),
        viewerHasVoted: true,
        isDeleted: false,
        fractionalKey: 'a0',
      );

      final loaded = await events.loadEventCanonicalSnapshot('e1');

      expect(loaded, isNotNull);
      expect(loaded!.aggregateId, 'e1');
      expect(loaded.queueEntries, isA<List<$e.QueueEntry>>());
      expect(loaded.queueEntries.single.queueEntryPublicId, 'q1');
      expect(loaded.queueEntries.single.voteCount, Int64(3));
      expect(loaded.queueEntries.single.viewerHasVoted, isTrue);
    });

    test('view snapshot round-trips with typed queue entries', () async {
      await events.saveEventViewSnapshot(eventState('e1', [
        entry('q1', key: 'a0'),
        entry('q2', key: 'a1'),
      ]));

      final loaded = await events.loadEventViewSnapshot('e1');

      expect(loaded, isNotNull);
      expect(loaded!.aggregateId, 'e1');
      expect(loaded.queueEntries, isA<List<$e.QueueEntry>>());
      expect(loaded.queueEntries.map((q) => q.queueEntryPublicId), unorderedEquals(['q1', 'q2']));
    });

    test('saving a view snapshot twice replaces previous entries', () async {
      await events.saveEventViewSnapshot(eventState('e1', [
        entry('q1', key: 'a0'),
        entry('q2', key: 'a1'),
      ]));
      await events.saveEventViewSnapshot(eventState('e1', [
        entry('q1', key: 'a0'),
      ]));

      final loaded = await events.loadEventViewSnapshot('e1');
      expect(loaded!.queueEntries.map((q) => q.queueEntryPublicId), ['q1']);
    });

    test('deleteEventViewSnapshot removes view row and queue entries', () async {
      await events.saveEventViewSnapshot(eventState('e1', [entry('q1')]));

      expect(await events.loadEventViewSnapshot('e1'), isNotNull);

      await events.deleteEventViewSnapshot('e1');
      expect(await events.loadEventViewSnapshot('e1'), isNull);
    });

    test('deleteEvent removes canonical row', () async {
      await events.insertEvent(
        aggregateId: 'e1',
        isDeleted: false,
        status: $e.EventLifeCycleState.EVENT_STATUS_SCHEDULED,
        voteLicense: 'everyone',
        voteCount: Int64.ZERO,
        currentTrackId: '',
        isPaused: false,
        positionMs: 0,
        isLoading: false,
      );

      await events.deleteEvent('e1');
      expect(await events.loadEventCanonicalSnapshot('e1'), isNull);
    });

    test('resetAllViewsToCanonical repopulates view tables from canonical', () async {
      await events.upsertClock(
        id: 'e1:root',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await events.insertEvent(
        aggregateId: 'e1',
        isDeleted: false,
        status: $e.EventLifeCycleState.EVENT_STATUS_SCHEDULED,
        voteLicense: 'everyone',
        voteCount: Int64.ZERO,
        currentTrackId: 'track-canon',
        isPaused: false,
        positionMs: 0,
        isLoading: false,
      );
      await events.upsertClock(
        id: 'e1:q1',
        barrier: (clock: Int64(1), clientId: 'c1'),
      );
      await events.insertQueueEntry(
        queueEntryPublicId: 'q1',
        eventId: 'e1',
        publicId: 'pub-q1',
        voteCount: Int64(5),
        scoreReachedAt: Int64(50),
        suggestedById: Int64(10),
        viewerHasVoted: false,
        isDeleted: false,
        fractionalKey: 'a0',
      );

      // Save a different view state
      await events.saveEventViewSnapshot(eventState('e1', [entry('view-only')]));

      // Reset to canonical
      await events.resetAllViewsToCanonical();

      final reloaded = await events.loadEventViewSnapshot('e1');
      expect(reloaded, isNotNull);
      expect(reloaded!.queueEntries.map((q) => q.queueEntryPublicId), ['q1']);
    });

    test('runInTransaction handles void and typed returns', () async {
      await expectLater(
        events.runInTransaction<void>(() async {}),
        completes,
      );

      final val = await events.runInTransaction<String>(() async => 'event-tx');
      expect(val, 'event-tx');
    });

    test('updateEventCanonicalCapabilities updates capabilities in canonical table', () async {
      await events.insertEvent(
        aggregateId: 'e1',
        isDeleted: false,
        positionMs: 0,
        isPaused: true,
        currentTrackId: 't1',
        status: $e.EventLifeCycleState.EVENT_STATUS_LIVE,
        voteLicense: 'everyone',
        voteCount: Int64.ZERO,
        isLoading: false,
      );

      final caps = LocalCapabilities(permissions: {'can_vote'});
      await events.updateEventCanonicalCapabilities(
        aggregateId: 'e1',
        capabilities: caps,
      );

      final row = await (db.select(db.events)..where((t) => t.aggregateId.equals('e1'))).getSingleOrNull();
      expect(row, isNotNull);
      expect(row!.capabilities.toJson(), caps.toJson());
    });

    test('getPendingCommandsForAggregate returns empty list when none enqueued', () async {
      final commands = await events.getPendingCommandsForAggregate('e1');
      expect(commands, isEmpty);
    });
  });
}
