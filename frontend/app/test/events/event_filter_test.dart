import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/core/mapping/event.mapping.dart';
import 'package:app/core/models/event/event_settings.dart';
import 'package:app/core/models/event/event_summary.dart';
import 'package:app/gen/music_room/v1/dto/event.pb.dart';
import 'package:app/globals/app_router.dart';

EventSummary event(
  String id, {
  String name = 'event',
  String status = 'scheduled',
  DateTime? startsAt,
  DateTime? endsAt,
  DateTime? createdAt,
  EventVisibility visibility = EventVisibility.public,
  String voteLicense = 'everyone',
}) =>
    EventSummary(
      publicId: id,
      name: name,
      status: status,
      startsAt: startsAt,
      endsAt: endsAt,
      createdAt: createdAt ?? startsAt ?? DateTime(2026),
      visibility: visibility,
      voteLicense: voteLicense,
    );

void main() {
  final now = DateTime(2026, 10, 15, 20, 30);
  DateTime hours(int h) => now.add(Duration(hours: h));

  group('EventFilter', () {
    test('the address names every pill but Current, the default', () {
      expect(EventFilter.values.map((f) => f.label), ['Current', 'Upcoming', 'Previous']);
      expect(EventFilter.current.queryValue, isNull);
      expect(EventFilter.upcoming.queryValue, 'upcoming');
      expect(EventFilter.fromQuery('previous'), EventFilter.previous);
      expect(EventFilter.fromQuery(null), EventFilter.current);
      expect(EventFilter.fromQuery('nonsense'), EventFilter.current);
    });

    final events = [
      event('ends-late', startsAt: hours(-1), endsAt: hours(5)),
      event('ends-soon', startsAt: hours(-2), endsAt: hours(1)),
      event('paused', status: 'paused', createdAt: DateTime(2026)),
      event('next-week', startsAt: hours(24 * 7), endsAt: hours(24 * 7 + 3)),
      event('tomorrow', startsAt: hours(24), endsAt: hours(27)),
      event('undated', createdAt: DateTime(2026, 10, 1)),
      event('last-month', startsAt: hours(-24 * 30), endsAt: hours(-24 * 30 + 3)),
      event('yesterday', startsAt: hours(-24), endsAt: hours(-21)),
      event('ended', status: 'ended', createdAt: DateTime(2026, 9, 20)),
    ];
    List<String> ids(EventFilter filter) =>
        filter.pick(events, now).map((e) => e.publicId).toList();

    test('Current: what runs now, the one ending soonest first', () {
      // An undated live event sorts by when it was created.
      expect(ids(EventFilter.current), ['paused', 'ends-soon', 'ends-late']);
    });

    test('Upcoming: what has not started, the soonest first', () {
      expect(ids(EventFilter.upcoming), ['undated', 'tomorrow', 'next-week']);
    });

    test('Previous: what is over, the most recent first', () {
      expect(ids(EventFilter.previous), ['yesterday', 'ended', 'last-month']);
    });
  });

  test('eventPathFor opens the live screen, the recap or the info page', () {
    expect(eventPathFor(event('a', status: 'live'), now), '/events/a/live');
    expect(eventPathFor(event('b', startsAt: hours(-1), endsAt: hours(1)), now), '/events/b/live');
    expect(eventPathFor(event('c', status: 'ended'), now), '/events/c/recap');
    expect(eventPathFor(event('d', startsAt: hours(1), endsAt: hours(2)), now), '/events/d');
  });

  group('visibility', () {
    test('maps from the wire; an unknown value is public, the server default', () {
      MusicEventDTO dto(String visibility) =>
          MusicEventDTO(publicId: 'e', name: 'E', visibility: visibility, createdAt: Int64(1));

      expect(dto('private').toSummary().visibility, EventVisibility.private);
      expect(dto('public').toSummary().visibility, EventVisibility.public);
      expect(dto('').toSummary().visibility, EventVisibility.public);
    });

    test('is part of an event summary\'s equality', () {
      expect(event('a'), event('a'));
      expect(event('a'), isNot(event('a', visibility: EventVisibility.private)));
    });
  });
}
