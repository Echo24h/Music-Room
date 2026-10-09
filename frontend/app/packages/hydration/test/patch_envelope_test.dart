import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydration/hydration.dart';
import 'fakes/fake_hydration_database.dart';

void main() {
  group('PatchEnvelope Protocol & Tombstone Semantics', () {
    test('strictly checks is_deleted == true and ignores legacy aliases', () {
      final validTombstone = PatchEnvelope.fromMap({
        'id': 'rec_1',
        'is_deleted': true,
      });
      expect(validTombstone.isDeleted, isTrue);
      expect(validTombstone.isTombstone, isTrue);

      final falseDeletion = PatchEnvelope.fromMap({
        'id': 'rec_2',
        'is_deleted': false,
      });
      expect(falseDeletion.isDeleted, isFalse);
      expect(falseDeletion.isTombstone, isFalse);

      final legacyTombstone = PatchEnvelope.fromMap({
        'id': 'rec_3',
        'tombstone': true,
      });
      expect(legacyTombstone.isDeleted, isFalse);
      expect(legacyTombstone.isTombstone, isFalse);

      final legacyDeleted = PatchEnvelope.fromMap({
        'id': 'rec_4',
        'deleted': true,
      });
      expect(legacyDeleted.isDeleted, isFalse);
      expect(legacyDeleted.isTombstone, isFalse);

      final stringTombstone = PatchEnvelope.fromMap({
        'id': 'rec_5',
        'is_deleted': 'true',
      });
      expect(stringTombstone.isDeleted, isFalse);
      expect(stringTombstone.isTombstone, isFalse);
    });

    test('validates ID non-emptiness and presence', () {
      final valid = PatchEnvelope.fromMap({'id': 'song_123', 'title': 'Halo'});
      expect(valid.isValid, isTrue);
      expect(valid.id, equals('song_123'));
      expect(valid.idOrNull, equals('song_123'));

      final missingId = PatchEnvelope.fromMap({'title': 'Halo'});
      expect(missingId.isValid, isFalse);
      expect(missingId.idOrNull, isNull);

      final emptyId = PatchEnvelope.fromMap({'id': '', 'title': 'Halo'});
      expect(emptyId.isValid, isFalse);
      expect(emptyId.idOrNull, isNull);
    });

    test('extracts integer, Int64, and string sequence IDs correctly', () {
      final intSeq = PatchEnvelope.fromMap({'id': '1', 'sequence_id': 105});
      expect(intSeq.sequenceId, equals(Int64(105)));

      final int64Seq = PatchEnvelope.fromMap({'id': '2', 'sequence_id': Int64(205)});
      expect(int64Seq.sequenceId, equals(Int64(205)));

      final strSeq = PatchEnvelope.fromMap({'id': '3', 'sequence_id': '305'});
      expect(strSeq.sequenceId, equals(Int64(305)));

      final noSeq = PatchEnvelope.fromMap({'id': '4'});
      expect(noSeq.sequenceId, isNull);
    });

    test('extracts schema fields and filters out unspecified columns', () {
      final raw = {
        'id': 'song_99',
        'title': 'Starlight',
        'artist': 'Muse',
        'lyrics': 'Hold you in my arms',
        'extra_untracked': 12345,
      };

      final envelope = PatchEnvelope.fromMap(raw);

      const titleField = TestDatabaseField(tableName: 'songs', columnName: 'title');
      const artistField = TestDatabaseField(tableName: 'songs', columnName: 'artist');
      const lyricsField = TestDatabaseField(tableName: 'songs', columnName: 'lyrics');

      final fields = [titleField, artistField, lyricsField];

      final extracted = envelope.extractFields(fields);

      expect(extracted[titleField], equals('Starlight'));
      expect(extracted[artistField], equals('Muse'));
      expect(extracted[lyricsField], equals('Hold you in my arms'));
      expect(extracted.keys.map((k) => k.columnName), isNot(contains('extra_untracked')));
    });

    test('type-safe accessor returns null when field key is not found', () {
      final envelope = PatchEnvelope.fromMap({'id': 'song_1'});
      const bpmField = TestDatabaseField(tableName: 'songs', columnName: 'bpm');

      expect(envelope.hasField(bpmField), isFalse);
      expect(envelope.getFieldValue(bpmField), isNull);
    });

    test('toMap serializes back to standard payload structure', () {
      final envelope = PatchEnvelope.fromMap({
        'id': 'rec_9',
        'is_deleted': true,
        'sequence_id': 42,
        'custom_key': 'val',
      });

      final serialized = envelope.toMap();
      expect(serialized['id'], equals('rec_9'));
      expect(serialized['is_deleted'], isTrue);
      expect(serialized['sequence_id'], equals(42));
      expect(serialized['custom_key'], equals('val'));
    });
  });
}
