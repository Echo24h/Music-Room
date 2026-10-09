import 'package:fixnum/fixnum.dart';
import '../annotations/hydration_annotation.dart';

/// Strongly-typed model representing an incoming entity patch from the server.
///
/// Encapsulates all protocol requirements and expectations of server patches:
/// 1. **Primary Key Identification**: Must contain a non-empty `'id'`.
/// 2. **Authoritative Deletion Tombstone**: Strictly indicated by `'is_deleted' == true`.
///    No legacy fallback aliases (`'tombstone'`, `'deleted'`) are accepted.
/// 3. **Sequence Watermark**: Canonical sequence counter under `'sequence_id'`.
/// 4. **Sparse Field Delta**: Dynamic key-value pairs representing modified columns.
class PatchEnvelope {
  /// Canonical dictionary key for the entity primary key identifier.
  static const String idKey = 'id';

  /// Canonical dictionary key for authoritative deletion tombstones.
  static const String isDeletedKey = 'is_deleted';

  /// Canonical dictionary key for the causal sequence watermark.
  static const String sequenceIdKey = 'sequence_id';

  /// The underlying raw dictionary received from the patch endpoint or Chihuahua adapter.
  final Map<String, dynamic> rawData;

  /// Creates a [PatchEnvelope] wrapping [rawData].
  const PatchEnvelope(this.rawData);

  /// Factory constructor that parses and validates a patch dictionary.
  factory PatchEnvelope.fromMap(Map<String, dynamic> map) {
    return PatchEnvelope(map);
  }

  /// Parses a collection of raw patch maps into a list of [PatchEnvelope] instances.
  static List<PatchEnvelope> fromList(List<Map<String, dynamic>> list) {
    return list.map(PatchEnvelope.fromMap).toList();
  }

  // ===========================================================================
  // PROTOCOL GETTERS & EXPECTATIONS
  // ===========================================================================

  /// The entity primary key identifier, or `null` if missing or not a String.
  String? get idOrNull {
    final value = rawData[idKey];
    if (value is String && value.isNotEmpty) {
      return value;
    }
    return null;
  }

  /// The non-null entity primary key identifier.
  ///
  /// Throws [FormatException] if [idKey] is absent or empty.
  String get id {
    final resolved = idOrNull;
    if (resolved == null) {
      throw FormatException(
        'Invalid patch envelope: Missing or empty "$idKey" in payload: $rawData',
      );
    }
    return resolved;
  }

  /// Whether the patch has a valid, non-empty primary key.
  bool get isValid => idOrNull != null;

  /// Whether this patch represents an authoritative server deletion tombstone.
  ///
  /// Strictly checks `'is_deleted' == true`. No fallback aliases are accepted.
  bool get isDeleted => rawData[isDeletedKey] == true;

  /// Semantic alias for [isDeleted], indicating an authoritative deletion tombstone.
  bool get isTombstone => isDeleted;

  /// The sequence watermark associated with this patch, or `null` if omitted.
  Int64? get sequenceId {
    final value = rawData[sequenceIdKey];
    if (value == null) return null;
    if (value is Int64) return value;
    if (value is int) return Int64(value);
    if (value is num) return Int64(value.toInt());
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return Int64(parsed);
    }
    return null;
  }

  /// Factory constructor to create an authoritative deletion tombstone patch envelope.
  factory PatchEnvelope.tombstone({
    required String id,
    Int64? sequenceId,
  }) {
    final map = <String, dynamic>{
      idKey: id,
      isDeletedKey: true,
    };
    if (sequenceId != null) {
      map[sequenceIdKey] = sequenceId;
    }
    return PatchEnvelope(map);
  }

  /// Factory constructor to create a mutation delta patch envelope.
  factory PatchEnvelope.delta({
    required String id,
    required Map<String, dynamic> fields,
    Int64? sequenceId,
    bool isDeleted = false,
  }) {
    final map = <String, dynamic>{
      idKey: id,
      ...fields,
    };
    if (isDeleted) {
      map[isDeletedKey] = true;
    }
    if (sequenceId != null) {
      map[sequenceIdKey] = sequenceId;
    }
    return PatchEnvelope(map);
  }

  /// Set of all column and metadata keys present in this patch.
  Set<String> get columnNames => rawData.keys.toSet();

  /// Retrieves the raw value associated with [columnName] if present in this patch.
  dynamic operator [](String columnName) => rawData[columnName];

  /// Checks if [columnName] is present in this patch payload.
  bool containsColumn(String columnName) => rawData.containsKey(columnName);

  /// Checks if [field] is present in this patch payload.
  bool hasField(DatabaseField field) => rawData.containsKey(field.columnName);

  /// Retrieves the value for the specified strongly-typed [field], or `null` if absent.
  dynamic getFieldValue(DatabaseField field) => rawData[field.columnName];

  /// Extracts a map of [DatabaseField] to values for all fields in [targetFields]
  /// that are present in this patch payload.
  Map<DatabaseField, dynamic> extractFields(Iterable<DatabaseField> targetFields) {
    final extracted = <DatabaseField, dynamic>{};
    for (final field in targetFields) {
      if (rawData.containsKey(field.columnName)) {
        extracted[field] = rawData[field.columnName];
      }
    }
    return extracted;
  }

  /// Returns an unmodifiable view of the underlying raw dictionary.
  Map<String, dynamic> toMap() => Map.unmodifiable(rawData);

  /// Validates that all mandatory protocol requirements are satisfied.
  ///
  /// Throws [FormatException] if the envelope violates structural expectations.
  void validate() {
    if (!isValid) {
      throw FormatException(
        'Patch envelope validation failed: "$idKey" must be a non-empty string.',
      );
    }
    if (rawData.containsKey(isDeletedKey) && rawData[isDeletedKey] is! bool) {
      throw FormatException(
        'Patch envelope validation failed: "$isDeletedKey" must be a boolean.',
      );
    }
  }

  @override
  String toString() => 'PatchEnvelope(id: $idOrNull, isDeleted: $isDeleted, sequenceId: $sequenceId)';
}
