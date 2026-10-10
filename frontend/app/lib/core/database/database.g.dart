// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class Clocks extends Table with TableInfo<Clocks, Clock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Clocks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  late final GeneratedColumnWithTypeConverter<({String clientId, Int64 clock}),
      String> barrier = GeneratedColumn<String>('barrier', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          $customConstraints: 'NOT NULL')
      .withConverter<({String clientId, Int64 clock})>(
          Clocks.$converterbarrier);
  @override
  List<GeneratedColumn> get $columns => [id, barrier];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'clocks';
  @override
  VerificationContext validateIntegrity(Insertable<Clock> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Clock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Clock(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      barrier: Clocks.$converterbarrier.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}barrier'])!),
    );
  }

  @override
  Clocks createAlias(String alias) {
    return Clocks(attachedDatabase, alias);
  }

  static TypeConverter<({String clientId, Int64 clock}), String>
      $converterbarrier = const ClockBarrierConverter();
  @override
  bool get dontWriteConstraints => true;
}

class Clock extends DataClass implements Insertable<Clock> {
  final String id;
  final ({String clientId, Int64 clock}) barrier;
  const Clock({required this.id, required this.barrier});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['barrier'] =
          Variable<String>(Clocks.$converterbarrier.toSql(barrier));
    }
    return map;
  }

  ClocksCompanion toCompanion(bool nullToAbsent) {
    return ClocksCompanion(
      id: Value(id),
      barrier: Value(barrier),
    );
  }

  factory Clock.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Clock(
      id: serializer.fromJson<String>(json['id']),
      barrier: serializer
          .fromJson<({String clientId, Int64 clock})>(json['barrier']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'barrier': serializer.toJson<({String clientId, Int64 clock})>(barrier),
    };
  }

  Clock copyWith({String? id, ({String clientId, Int64 clock})? barrier}) =>
      Clock(
        id: id ?? this.id,
        barrier: barrier ?? this.barrier,
      );
  Clock copyWithCompanion(ClocksCompanion data) {
    return Clock(
      id: data.id.present ? data.id.value : this.id,
      barrier: data.barrier.present ? data.barrier.value : this.barrier,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Clock(')
          ..write('id: $id, ')
          ..write('barrier: $barrier')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, barrier);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Clock && other.id == this.id && other.barrier == this.barrier);
}

class ClocksCompanion extends UpdateCompanion<Clock> {
  final Value<String> id;
  final Value<({String clientId, Int64 clock})> barrier;
  final Value<int> rowid;
  const ClocksCompanion({
    this.id = const Value.absent(),
    this.barrier = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ClocksCompanion.insert({
    required String id,
    required ({String clientId, Int64 clock}) barrier,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        barrier = Value(barrier);
  static Insertable<Clock> custom({
    Expression<String>? id,
    Expression<String>? barrier,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (barrier != null) 'barrier': barrier,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ClocksCompanion copyWith(
      {Value<String>? id,
      Value<({String clientId, Int64 clock})>? barrier,
      Value<int>? rowid}) {
    return ClocksCompanion(
      id: id ?? this.id,
      barrier: barrier ?? this.barrier,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (barrier.present) {
      map['barrier'] =
          Variable<String>(Clocks.$converterbarrier.toSql(barrier.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClocksCompanion(')
          ..write('id: $id, ')
          ..write('barrier: $barrier, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class OutboxQueue extends Table with TableInfo<OutboxQueue, OutboxQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  OutboxQueue(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueSequenceMeta =
      const VerificationMeta('queueSequence');
  late final GeneratedColumn<int> queueSequence = GeneratedColumn<int>(
      'queue_sequence', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL UNIQUE');
  static const VerificationMeta _commandTypeMeta =
      const VerificationMeta('commandType');
  late final GeneratedColumn<String> commandType = GeneratedColumn<String>(
      'command_type', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _payloadBytesMeta =
      const VerificationMeta('payloadBytes');
  late final GeneratedColumn<Uint8List> payloadBytes =
      GeneratedColumn<Uint8List>('payload_bytes', aliasedName, false,
          type: DriftSqlType.blob,
          requiredDuringInsert: true,
          $customConstraints: 'NOT NULL');
  static const VerificationMeta _headersMeta =
      const VerificationMeta('headers');
  late final GeneratedColumn<String> headers = GeneratedColumn<String>(
      'headers', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns =>
      [queueSequence, id, commandType, payloadBytes, headers];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox_queue';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_sequence')) {
      context.handle(
          _queueSequenceMeta,
          queueSequence.isAcceptableOrUnknown(
              data['queue_sequence']!, _queueSequenceMeta));
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('command_type')) {
      context.handle(
          _commandTypeMeta,
          commandType.isAcceptableOrUnknown(
              data['command_type']!, _commandTypeMeta));
    } else if (isInserting) {
      context.missing(_commandTypeMeta);
    }
    if (data.containsKey('payload_bytes')) {
      context.handle(
          _payloadBytesMeta,
          payloadBytes.isAcceptableOrUnknown(
              data['payload_bytes']!, _payloadBytesMeta));
    } else if (isInserting) {
      context.missing(_payloadBytesMeta);
    }
    if (data.containsKey('headers')) {
      context.handle(_headersMeta,
          headers.isAcceptableOrUnknown(data['headers']!, _headersMeta));
    } else if (isInserting) {
      context.missing(_headersMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueSequence};
  @override
  OutboxQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxQueueData(
      queueSequence: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}queue_sequence'])!,
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      commandType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}command_type'])!,
      payloadBytes: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}payload_bytes'])!,
      headers: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}headers'])!,
    );
  }

  @override
  OutboxQueue createAlias(String alias) {
    return OutboxQueue(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class OutboxQueueData extends DataClass implements Insertable<OutboxQueueData> {
  final int queueSequence;
  final String id;
  final String commandType;
  final Uint8List payloadBytes;
  final String headers;
  const OutboxQueueData(
      {required this.queueSequence,
      required this.id,
      required this.commandType,
      required this.payloadBytes,
      required this.headers});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_sequence'] = Variable<int>(queueSequence);
    map['id'] = Variable<String>(id);
    map['command_type'] = Variable<String>(commandType);
    map['payload_bytes'] = Variable<Uint8List>(payloadBytes);
    map['headers'] = Variable<String>(headers);
    return map;
  }

  OutboxQueueCompanion toCompanion(bool nullToAbsent) {
    return OutboxQueueCompanion(
      queueSequence: Value(queueSequence),
      id: Value(id),
      commandType: Value(commandType),
      payloadBytes: Value(payloadBytes),
      headers: Value(headers),
    );
  }

  factory OutboxQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxQueueData(
      queueSequence: serializer.fromJson<int>(json['queue_sequence']),
      id: serializer.fromJson<String>(json['id']),
      commandType: serializer.fromJson<String>(json['command_type']),
      payloadBytes: serializer.fromJson<Uint8List>(json['payload_bytes']),
      headers: serializer.fromJson<String>(json['headers']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queue_sequence': serializer.toJson<int>(queueSequence),
      'id': serializer.toJson<String>(id),
      'command_type': serializer.toJson<String>(commandType),
      'payload_bytes': serializer.toJson<Uint8List>(payloadBytes),
      'headers': serializer.toJson<String>(headers),
    };
  }

  OutboxQueueData copyWith(
          {int? queueSequence,
          String? id,
          String? commandType,
          Uint8List? payloadBytes,
          String? headers}) =>
      OutboxQueueData(
        queueSequence: queueSequence ?? this.queueSequence,
        id: id ?? this.id,
        commandType: commandType ?? this.commandType,
        payloadBytes: payloadBytes ?? this.payloadBytes,
        headers: headers ?? this.headers,
      );
  OutboxQueueData copyWithCompanion(OutboxQueueCompanion data) {
    return OutboxQueueData(
      queueSequence: data.queueSequence.present
          ? data.queueSequence.value
          : this.queueSequence,
      id: data.id.present ? data.id.value : this.id,
      commandType:
          data.commandType.present ? data.commandType.value : this.commandType,
      payloadBytes: data.payloadBytes.present
          ? data.payloadBytes.value
          : this.payloadBytes,
      headers: data.headers.present ? data.headers.value : this.headers,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueData(')
          ..write('queueSequence: $queueSequence, ')
          ..write('id: $id, ')
          ..write('commandType: $commandType, ')
          ..write('payloadBytes: $payloadBytes, ')
          ..write('headers: $headers')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(queueSequence, id, commandType,
      $driftBlobEquality.hash(payloadBytes), headers);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxQueueData &&
          other.queueSequence == this.queueSequence &&
          other.id == this.id &&
          other.commandType == this.commandType &&
          $driftBlobEquality.equals(other.payloadBytes, this.payloadBytes) &&
          other.headers == this.headers);
}

class OutboxQueueCompanion extends UpdateCompanion<OutboxQueueData> {
  final Value<int> queueSequence;
  final Value<String> id;
  final Value<String> commandType;
  final Value<Uint8List> payloadBytes;
  final Value<String> headers;
  const OutboxQueueCompanion({
    this.queueSequence = const Value.absent(),
    this.id = const Value.absent(),
    this.commandType = const Value.absent(),
    this.payloadBytes = const Value.absent(),
    this.headers = const Value.absent(),
  });
  OutboxQueueCompanion.insert({
    this.queueSequence = const Value.absent(),
    required String id,
    required String commandType,
    required Uint8List payloadBytes,
    required String headers,
  })  : id = Value(id),
        commandType = Value(commandType),
        payloadBytes = Value(payloadBytes),
        headers = Value(headers);
  static Insertable<OutboxQueueData> custom({
    Expression<int>? queueSequence,
    Expression<String>? id,
    Expression<String>? commandType,
    Expression<Uint8List>? payloadBytes,
    Expression<String>? headers,
  }) {
    return RawValuesInsertable({
      if (queueSequence != null) 'queue_sequence': queueSequence,
      if (id != null) 'id': id,
      if (commandType != null) 'command_type': commandType,
      if (payloadBytes != null) 'payload_bytes': payloadBytes,
      if (headers != null) 'headers': headers,
    });
  }

  OutboxQueueCompanion copyWith(
      {Value<int>? queueSequence,
      Value<String>? id,
      Value<String>? commandType,
      Value<Uint8List>? payloadBytes,
      Value<String>? headers}) {
    return OutboxQueueCompanion(
      queueSequence: queueSequence ?? this.queueSequence,
      id: id ?? this.id,
      commandType: commandType ?? this.commandType,
      payloadBytes: payloadBytes ?? this.payloadBytes,
      headers: headers ?? this.headers,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueSequence.present) {
      map['queue_sequence'] = Variable<int>(queueSequence.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (commandType.present) {
      map['command_type'] = Variable<String>(commandType.value);
    }
    if (payloadBytes.present) {
      map['payload_bytes'] = Variable<Uint8List>(payloadBytes.value);
    }
    if (headers.present) {
      map['headers'] = Variable<String>(headers.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxQueueCompanion(')
          ..write('queueSequence: $queueSequence, ')
          ..write('id: $id, ')
          ..write('commandType: $commandType, ')
          ..write('payloadBytes: $payloadBytes, ')
          ..write('headers: $headers')
          ..write(')'))
        .toString();
  }
}

class SessionMetadata extends Table
    with TableInfo<SessionMetadata, SessionMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  SessionMetadata(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_metadata';
  @override
  VerificationContext validateIntegrity(
      Insertable<SessionMetadataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SessionMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionMetadataData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  SessionMetadata createAlias(String alias) {
    return SessionMetadata(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class SessionMetadataData extends DataClass
    implements Insertable<SessionMetadataData> {
  final String key;
  final String value;
  const SessionMetadataData({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SessionMetadataCompanion toCompanion(bool nullToAbsent) {
    return SessionMetadataCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SessionMetadataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionMetadataData(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SessionMetadataData copyWith({String? key, String? value}) =>
      SessionMetadataData(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SessionMetadataData copyWithCompanion(SessionMetadataCompanion data) {
    return SessionMetadataData(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionMetadataData(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionMetadataData &&
          other.key == this.key &&
          other.value == this.value);
}

class SessionMetadataCompanion extends UpdateCompanion<SessionMetadataData> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SessionMetadataCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SessionMetadataCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SessionMetadataData> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SessionMetadataCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SessionMetadataCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionMetadataCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Playlists extends Table with TableInfo<Playlists, Playlist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Playlists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _aggregateIdMeta =
      const VerificationMeta('aggregateId');
  late final GeneratedColumn<String> aggregateId = GeneratedColumn<String>(
      'aggregate_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  late final GeneratedColumnWithTypeConverter<PlaylistLifeCycleState, int>
      status = GeneratedColumn<int>('status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<PlaylistLifeCycleState>(Playlists.$converterstatus);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _visibilityMeta =
      const VerificationMeta('visibility');
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
      'visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _editLicenseMeta =
      const VerificationMeta('editLicense');
  late final GeneratedColumn<String> editLicense = GeneratedColumn<String>(
      'edit_license', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'everyone\'',
      defaultValue: const CustomExpression('\'everyone\''));
  static const VerificationMeta _isLoadingMeta =
      const VerificationMeta('isLoading');
  late final GeneratedColumn<bool> isLoading = GeneratedColumn<bool>(
      'is_loading', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  late final GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      capabilities = GeneratedColumn<String>('capabilities', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'{}\'',
              defaultValue: const CustomExpression('\'{}\''))
          .withConverter<LocalCapabilities>(Playlists.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        status,
        title,
        visibility,
        editLicense,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlists';
  @override
  VerificationContext validateIntegrity(Insertable<Playlist> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('aggregate_id')) {
      context.handle(
          _aggregateIdMeta,
          aggregateId.isAcceptableOrUnknown(
              data['aggregate_id']!, _aggregateIdMeta));
    } else if (isInserting) {
      context.missing(_aggregateIdMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
          _visibilityMeta,
          visibility.isAcceptableOrUnknown(
              data['visibility']!, _visibilityMeta));
    }
    if (data.containsKey('edit_license')) {
      context.handle(
          _editLicenseMeta,
          editLicense.isAcceptableOrUnknown(
              data['edit_license']!, _editLicenseMeta));
    }
    if (data.containsKey('is_loading')) {
      context.handle(_isLoadingMeta,
          isLoading.isAcceptableOrUnknown(data['is_loading']!, _isLoadingMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {aggregateId};
  @override
  Playlist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Playlist(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      status: Playlists.$converterstatus.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}status'])!),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      visibility: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visibility'])!,
      editLicense: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}edit_license'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: Playlists.$convertercapabilities.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  Playlists createAlias(String alias) {
    return Playlists(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlaylistLifeCycleState, int, int> $converterstatus =
      const EnumIndexConverter<PlaylistLifeCycleState>(
          PlaylistLifeCycleState.values);
  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class Playlist extends DataClass implements Insertable<Playlist> {
  final String aggregateId;
  final bool isDeleted;
  final PlaylistLifeCycleState status;
  final String title;
  final String visibility;
  final String editLicense;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const Playlist(
      {required this.aggregateId,
      required this.isDeleted,
      required this.status,
      required this.title,
      required this.visibility,
      required this.editLicense,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    {
      map['status'] = Variable<int>(Playlists.$converterstatus.toSql(status));
    }
    map['title'] = Variable<String>(title);
    map['visibility'] = Variable<String>(visibility);
    map['edit_license'] = Variable<String>(editLicense);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] = Variable<String>(
          Playlists.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  PlaylistsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistsCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      status: Value(status),
      title: Value(title),
      visibility: Value(visibility),
      editLicense: Value(editLicense),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory Playlist.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Playlist(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      status: Playlists.$converterstatus
          .fromJson(serializer.fromJson<int>(json['status'])),
      title: serializer.fromJson<String>(json['title']),
      visibility: serializer.fromJson<String>(json['visibility']),
      editLicense: serializer.fromJson<String>(json['edit_license']),
      isLoading: serializer.fromJson<bool>(json['is_loading']),
      capabilities:
          serializer.fromJson<LocalCapabilities>(json['capabilities']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'aggregate_id': serializer.toJson<String>(aggregateId),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'status':
          serializer.toJson<int>(Playlists.$converterstatus.toJson(status)),
      'title': serializer.toJson<String>(title),
      'visibility': serializer.toJson<String>(visibility),
      'edit_license': serializer.toJson<String>(editLicense),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  Playlist copyWith(
          {String? aggregateId,
          bool? isDeleted,
          PlaylistLifeCycleState? status,
          String? title,
          String? visibility,
          String? editLicense,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      Playlist(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        status: status ?? this.status,
        title: title ?? this.title,
        visibility: visibility ?? this.visibility,
        editLicense: editLicense ?? this.editLicense,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  Playlist copyWithCompanion(PlaylistsCompanion data) {
    return Playlist(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      status: data.status.present ? data.status.value : this.status,
      title: data.title.present ? data.title.value : this.title,
      visibility:
          data.visibility.present ? data.visibility.value : this.visibility,
      editLicense:
          data.editLicense.present ? data.editLicense.value : this.editLicense,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Playlist(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('visibility: $visibility, ')
          ..write('editLicense: $editLicense, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(aggregateId, isDeleted, status, title,
      visibility, editLicense, isLoading, capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Playlist &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.status == this.status &&
          other.title == this.title &&
          other.visibility == this.visibility &&
          other.editLicense == this.editLicense &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class PlaylistsCompanion extends UpdateCompanion<Playlist> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<PlaylistLifeCycleState> status;
  final Value<String> title;
  final Value<String> visibility;
  final Value<String> editLicense;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const PlaylistsCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.visibility = const Value.absent(),
    this.editLicense = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistsCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    required PlaylistLifeCycleState status,
    required String title,
    this.visibility = const Value.absent(),
    this.editLicense = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : aggregateId = Value(aggregateId),
        status = Value(status),
        title = Value(title);
  static Insertable<Playlist> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<int>? status,
    Expression<String>? title,
    Expression<String>? visibility,
    Expression<String>? editLicense,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (status != null) 'status': status,
      if (title != null) 'title': title,
      if (visibility != null) 'visibility': visibility,
      if (editLicense != null) 'edit_license': editLicense,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistsCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<PlaylistLifeCycleState>? status,
      Value<String>? title,
      Value<String>? visibility,
      Value<String>? editLicense,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return PlaylistsCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      status: status ?? this.status,
      title: title ?? this.title,
      visibility: visibility ?? this.visibility,
      editLicense: editLicense ?? this.editLicense,
      isLoading: isLoading ?? this.isLoading,
      capabilities: capabilities ?? this.capabilities,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (aggregateId.present) {
      map['aggregate_id'] = Variable<String>(aggregateId.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (status.present) {
      map['status'] =
          Variable<int>(Playlists.$converterstatus.toSql(status.value));
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (editLicense.present) {
      map['edit_license'] = Variable<String>(editLicense.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          Playlists.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistsCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('visibility: $visibility, ')
          ..write('editLicense: $editLicense, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Tracks extends Table with TableInfo<Tracks, TrackData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Tracks(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta =
      const VerificationMeta('trackId');
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
      'track_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _playlistIdMeta =
      const VerificationMeta('playlistId');
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
      'playlist_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES playlists(aggregate_id)ON DELETE CASCADE');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
      'artist', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> durationMs =
      GeneratedColumn<String>('duration_ms', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(Tracks.$converterdurationMs);
  late final GeneratedColumnWithTypeConverter<Int64, String> positionMs =
      GeneratedColumn<String>('position_ms', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(Tracks.$converterpositionMs);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> isOver =
      GeneratedColumn<String>('is_over', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(Tracks.$converterisOver);
  late final GeneratedColumnWithTypeConverter<Int64, String> restoreSequence =
      GeneratedColumn<String>('restore_sequence', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(Tracks.$converterrestoreSequence);
  static const VerificationMeta _fractionalKeyMeta =
      const VerificationMeta('fractionalKey');
  late final GeneratedColumn<String> fractionalKey = GeneratedColumn<String>(
      'fractional_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [
        trackId,
        playlistId,
        title,
        artist,
        durationMs,
        positionMs,
        isDeleted,
        isArchived,
        isOver,
        restoreSequence,
        fractionalKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tracks';
  @override
  VerificationContext validateIntegrity(Insertable<TrackData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta,
          trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
          _playlistIdMeta,
          playlistId.isAcceptableOrUnknown(
              data['playlist_id']!, _playlistIdMeta));
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(_artistMeta,
          artist.isAcceptableOrUnknown(data['artist']!, _artistMeta));
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    } else if (isInserting) {
      context.missing(_isDeletedMeta);
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    } else if (isInserting) {
      context.missing(_isArchivedMeta);
    }
    if (data.containsKey('fractional_key')) {
      context.handle(
          _fractionalKeyMeta,
          fractionalKey.isAcceptableOrUnknown(
              data['fractional_key']!, _fractionalKeyMeta));
    } else if (isInserting) {
      context.missing(_fractionalKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  TrackData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackData(
      trackId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      playlistId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}playlist_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artist: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist'])!,
      durationMs: Tracks.$converterdurationMs.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}duration_ms'])!),
      positionMs: Tracks.$converterpositionMs.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}position_ms'])!),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      isOver: Tracks.$converterisOver.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}is_over'])!),
      restoreSequence: Tracks.$converterrestoreSequence.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}restore_sequence'])!),
      fractionalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fractional_key'])!,
    );
  }

  @override
  Tracks createAlias(String alias) {
    return Tracks(attachedDatabase, alias);
  }

  static TypeConverter<Int64, String> $converterdurationMs =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterpositionMs =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterisOver =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterrestoreSequence =
      const Int64StringConverter();
  @override
  bool get dontWriteConstraints => true;
}

class TrackData extends DataClass implements Insertable<TrackData> {
  final String trackId;
  final String playlistId;
  final String title;
  final String artist;
  final Int64 durationMs;
  final Int64 positionMs;
  final bool isDeleted;
  final bool isArchived;
  final Int64 isOver;
  final Int64 restoreSequence;
  final String fractionalKey;
  const TrackData(
      {required this.trackId,
      required this.playlistId,
      required this.title,
      required this.artist,
      required this.durationMs,
      required this.positionMs,
      required this.isDeleted,
      required this.isArchived,
      required this.isOver,
      required this.restoreSequence,
      required this.fractionalKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['playlist_id'] = Variable<String>(playlistId);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    {
      map['duration_ms'] =
          Variable<String>(Tracks.$converterdurationMs.toSql(durationMs));
    }
    {
      map['position_ms'] =
          Variable<String>(Tracks.$converterpositionMs.toSql(positionMs));
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['is_archived'] = Variable<bool>(isArchived);
    {
      map['is_over'] = Variable<String>(Tracks.$converterisOver.toSql(isOver));
    }
    {
      map['restore_sequence'] = Variable<String>(
          Tracks.$converterrestoreSequence.toSql(restoreSequence));
    }
    map['fractional_key'] = Variable<String>(fractionalKey);
    return map;
  }

  TracksCompanion toCompanion(bool nullToAbsent) {
    return TracksCompanion(
      trackId: Value(trackId),
      playlistId: Value(playlistId),
      title: Value(title),
      artist: Value(artist),
      durationMs: Value(durationMs),
      positionMs: Value(positionMs),
      isDeleted: Value(isDeleted),
      isArchived: Value(isArchived),
      isOver: Value(isOver),
      restoreSequence: Value(restoreSequence),
      fractionalKey: Value(fractionalKey),
    );
  }

  factory TrackData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackData(
      trackId: serializer.fromJson<String>(json['track_id']),
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      durationMs: serializer.fromJson<Int64>(json['duration_ms']),
      positionMs: serializer.fromJson<Int64>(json['position_ms']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      isArchived: serializer.fromJson<bool>(json['is_archived']),
      isOver: serializer.fromJson<Int64>(json['is_over']),
      restoreSequence: serializer.fromJson<Int64>(json['restore_sequence']),
      fractionalKey: serializer.fromJson<String>(json['fractional_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'playlist_id': serializer.toJson<String>(playlistId),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'duration_ms': serializer.toJson<Int64>(durationMs),
      'position_ms': serializer.toJson<Int64>(positionMs),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'is_archived': serializer.toJson<bool>(isArchived),
      'is_over': serializer.toJson<Int64>(isOver),
      'restore_sequence': serializer.toJson<Int64>(restoreSequence),
      'fractional_key': serializer.toJson<String>(fractionalKey),
    };
  }

  TrackData copyWith(
          {String? trackId,
          String? playlistId,
          String? title,
          String? artist,
          Int64? durationMs,
          Int64? positionMs,
          bool? isDeleted,
          bool? isArchived,
          Int64? isOver,
          Int64? restoreSequence,
          String? fractionalKey}) =>
      TrackData(
        trackId: trackId ?? this.trackId,
        playlistId: playlistId ?? this.playlistId,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        durationMs: durationMs ?? this.durationMs,
        positionMs: positionMs ?? this.positionMs,
        isDeleted: isDeleted ?? this.isDeleted,
        isArchived: isArchived ?? this.isArchived,
        isOver: isOver ?? this.isOver,
        restoreSequence: restoreSequence ?? this.restoreSequence,
        fractionalKey: fractionalKey ?? this.fractionalKey,
      );
  TrackData copyWithCompanion(TracksCompanion data) {
    return TrackData(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      playlistId:
          data.playlistId.present ? data.playlistId.value : this.playlistId,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      durationMs:
          data.durationMs.present ? data.durationMs.value : this.durationMs,
      positionMs:
          data.positionMs.present ? data.positionMs.value : this.positionMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      isOver: data.isOver.present ? data.isOver.value : this.isOver,
      restoreSequence: data.restoreSequence.present
          ? data.restoreSequence.value
          : this.restoreSequence,
      fractionalKey: data.fractionalKey.present
          ? data.fractionalKey.value
          : this.fractionalKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackData(')
          ..write('trackId: $trackId, ')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('positionMs: $positionMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isOver: $isOver, ')
          ..write('restoreSequence: $restoreSequence, ')
          ..write('fractionalKey: $fractionalKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      trackId,
      playlistId,
      title,
      artist,
      durationMs,
      positionMs,
      isDeleted,
      isArchived,
      isOver,
      restoreSequence,
      fractionalKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackData &&
          other.trackId == this.trackId &&
          other.playlistId == this.playlistId &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.durationMs == this.durationMs &&
          other.positionMs == this.positionMs &&
          other.isDeleted == this.isDeleted &&
          other.isArchived == this.isArchived &&
          other.isOver == this.isOver &&
          other.restoreSequence == this.restoreSequence &&
          other.fractionalKey == this.fractionalKey);
}

class TracksCompanion extends UpdateCompanion<TrackData> {
  final Value<String> trackId;
  final Value<String> playlistId;
  final Value<String> title;
  final Value<String> artist;
  final Value<Int64> durationMs;
  final Value<Int64> positionMs;
  final Value<bool> isDeleted;
  final Value<bool> isArchived;
  final Value<Int64> isOver;
  final Value<Int64> restoreSequence;
  final Value<String> fractionalKey;
  final Value<int> rowid;
  const TracksCompanion({
    this.trackId = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isOver = const Value.absent(),
    this.restoreSequence = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TracksCompanion.insert({
    required String trackId,
    required String playlistId,
    required String title,
    required String artist,
    required Int64 durationMs,
    required Int64 positionMs,
    required bool isDeleted,
    required bool isArchived,
    required Int64 isOver,
    required Int64 restoreSequence,
    required String fractionalKey,
    this.rowid = const Value.absent(),
  })  : trackId = Value(trackId),
        playlistId = Value(playlistId),
        title = Value(title),
        artist = Value(artist),
        durationMs = Value(durationMs),
        positionMs = Value(positionMs),
        isDeleted = Value(isDeleted),
        isArchived = Value(isArchived),
        isOver = Value(isOver),
        restoreSequence = Value(restoreSequence),
        fractionalKey = Value(fractionalKey);
  static Insertable<TrackData> custom({
    Expression<String>? trackId,
    Expression<String>? playlistId,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? durationMs,
    Expression<String>? positionMs,
    Expression<bool>? isDeleted,
    Expression<bool>? isArchived,
    Expression<String>? isOver,
    Expression<String>? restoreSequence,
    Expression<String>? fractionalKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (playlistId != null) 'playlist_id': playlistId,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (durationMs != null) 'duration_ms': durationMs,
      if (positionMs != null) 'position_ms': positionMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (isArchived != null) 'is_archived': isArchived,
      if (isOver != null) 'is_over': isOver,
      if (restoreSequence != null) 'restore_sequence': restoreSequence,
      if (fractionalKey != null) 'fractional_key': fractionalKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TracksCompanion copyWith(
      {Value<String>? trackId,
      Value<String>? playlistId,
      Value<String>? title,
      Value<String>? artist,
      Value<Int64>? durationMs,
      Value<Int64>? positionMs,
      Value<bool>? isDeleted,
      Value<bool>? isArchived,
      Value<Int64>? isOver,
      Value<Int64>? restoreSequence,
      Value<String>? fractionalKey,
      Value<int>? rowid}) {
    return TracksCompanion(
      trackId: trackId ?? this.trackId,
      playlistId: playlistId ?? this.playlistId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      durationMs: durationMs ?? this.durationMs,
      positionMs: positionMs ?? this.positionMs,
      isDeleted: isDeleted ?? this.isDeleted,
      isArchived: isArchived ?? this.isArchived,
      isOver: isOver ?? this.isOver,
      restoreSequence: restoreSequence ?? this.restoreSequence,
      fractionalKey: fractionalKey ?? this.fractionalKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (durationMs.present) {
      map['duration_ms'] =
          Variable<String>(Tracks.$converterdurationMs.toSql(durationMs.value));
    }
    if (positionMs.present) {
      map['position_ms'] =
          Variable<String>(Tracks.$converterpositionMs.toSql(positionMs.value));
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isOver.present) {
      map['is_over'] =
          Variable<String>(Tracks.$converterisOver.toSql(isOver.value));
    }
    if (restoreSequence.present) {
      map['restore_sequence'] = Variable<String>(
          Tracks.$converterrestoreSequence.toSql(restoreSequence.value));
    }
    if (fractionalKey.present) {
      map['fractional_key'] = Variable<String>(fractionalKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TracksCompanion(')
          ..write('trackId: $trackId, ')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('positionMs: $positionMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isOver: $isOver, ')
          ..write('restoreSequence: $restoreSequence, ')
          ..write('fractionalKey: $fractionalKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class PlaylistViews extends Table with TableInfo<PlaylistViews, PlaylistView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  PlaylistViews(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _aggregateIdMeta =
      const VerificationMeta('aggregateId');
  late final GeneratedColumn<String> aggregateId = GeneratedColumn<String>(
      'aggregate_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  late final GeneratedColumnWithTypeConverter<PlaylistLifeCycleState, int>
      status = GeneratedColumn<int>('status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<PlaylistLifeCycleState>(
              PlaylistViews.$converterstatus);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _visibilityMeta =
      const VerificationMeta('visibility');
  late final GeneratedColumn<String> visibility = GeneratedColumn<String>(
      'visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _editLicenseMeta =
      const VerificationMeta('editLicense');
  late final GeneratedColumn<String> editLicense = GeneratedColumn<String>(
      'edit_license', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'everyone\'',
      defaultValue: const CustomExpression('\'everyone\''));
  static const VerificationMeta _isLoadingMeta =
      const VerificationMeta('isLoading');
  late final GeneratedColumn<bool> isLoading = GeneratedColumn<bool>(
      'is_loading', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  late final GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      capabilities = GeneratedColumn<String>('capabilities', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'{}\'',
              defaultValue: const CustomExpression('\'{}\''))
          .withConverter<LocalCapabilities>(
              PlaylistViews.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        status,
        title,
        visibility,
        editLicense,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playlist_views';
  @override
  VerificationContext validateIntegrity(Insertable<PlaylistView> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('aggregate_id')) {
      context.handle(
          _aggregateIdMeta,
          aggregateId.isAcceptableOrUnknown(
              data['aggregate_id']!, _aggregateIdMeta));
    } else if (isInserting) {
      context.missing(_aggregateIdMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('visibility')) {
      context.handle(
          _visibilityMeta,
          visibility.isAcceptableOrUnknown(
              data['visibility']!, _visibilityMeta));
    }
    if (data.containsKey('edit_license')) {
      context.handle(
          _editLicenseMeta,
          editLicense.isAcceptableOrUnknown(
              data['edit_license']!, _editLicenseMeta));
    }
    if (data.containsKey('is_loading')) {
      context.handle(_isLoadingMeta,
          isLoading.isAcceptableOrUnknown(data['is_loading']!, _isLoadingMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {aggregateId};
  @override
  PlaylistView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaylistView(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      status: PlaylistViews.$converterstatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}status'])!),
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      visibility: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}visibility'])!,
      editLicense: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}edit_license'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: PlaylistViews.$convertercapabilities.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  PlaylistViews createAlias(String alias) {
    return PlaylistViews(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PlaylistLifeCycleState, int, int> $converterstatus =
      const EnumIndexConverter<PlaylistLifeCycleState>(
          PlaylistLifeCycleState.values);
  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class PlaylistView extends DataClass implements Insertable<PlaylistView> {
  final String aggregateId;
  final bool isDeleted;
  final PlaylistLifeCycleState status;
  final String title;
  final String visibility;
  final String editLicense;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const PlaylistView(
      {required this.aggregateId,
      required this.isDeleted,
      required this.status,
      required this.title,
      required this.visibility,
      required this.editLicense,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    {
      map['status'] =
          Variable<int>(PlaylistViews.$converterstatus.toSql(status));
    }
    map['title'] = Variable<String>(title);
    map['visibility'] = Variable<String>(visibility);
    map['edit_license'] = Variable<String>(editLicense);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] = Variable<String>(
          PlaylistViews.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  PlaylistViewsCompanion toCompanion(bool nullToAbsent) {
    return PlaylistViewsCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      status: Value(status),
      title: Value(title),
      visibility: Value(visibility),
      editLicense: Value(editLicense),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory PlaylistView.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaylistView(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      status: PlaylistViews.$converterstatus
          .fromJson(serializer.fromJson<int>(json['status'])),
      title: serializer.fromJson<String>(json['title']),
      visibility: serializer.fromJson<String>(json['visibility']),
      editLicense: serializer.fromJson<String>(json['edit_license']),
      isLoading: serializer.fromJson<bool>(json['is_loading']),
      capabilities:
          serializer.fromJson<LocalCapabilities>(json['capabilities']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'aggregate_id': serializer.toJson<String>(aggregateId),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'status':
          serializer.toJson<int>(PlaylistViews.$converterstatus.toJson(status)),
      'title': serializer.toJson<String>(title),
      'visibility': serializer.toJson<String>(visibility),
      'edit_license': serializer.toJson<String>(editLicense),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  PlaylistView copyWith(
          {String? aggregateId,
          bool? isDeleted,
          PlaylistLifeCycleState? status,
          String? title,
          String? visibility,
          String? editLicense,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      PlaylistView(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        status: status ?? this.status,
        title: title ?? this.title,
        visibility: visibility ?? this.visibility,
        editLicense: editLicense ?? this.editLicense,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  PlaylistView copyWithCompanion(PlaylistViewsCompanion data) {
    return PlaylistView(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      status: data.status.present ? data.status.value : this.status,
      title: data.title.present ? data.title.value : this.title,
      visibility:
          data.visibility.present ? data.visibility.value : this.visibility,
      editLicense:
          data.editLicense.present ? data.editLicense.value : this.editLicense,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistView(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('visibility: $visibility, ')
          ..write('editLicense: $editLicense, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(aggregateId, isDeleted, status, title,
      visibility, editLicense, isLoading, capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaylistView &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.status == this.status &&
          other.title == this.title &&
          other.visibility == this.visibility &&
          other.editLicense == this.editLicense &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class PlaylistViewsCompanion extends UpdateCompanion<PlaylistView> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<PlaylistLifeCycleState> status;
  final Value<String> title;
  final Value<String> visibility;
  final Value<String> editLicense;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const PlaylistViewsCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.status = const Value.absent(),
    this.title = const Value.absent(),
    this.visibility = const Value.absent(),
    this.editLicense = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaylistViewsCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    required PlaylistLifeCycleState status,
    required String title,
    this.visibility = const Value.absent(),
    this.editLicense = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : aggregateId = Value(aggregateId),
        status = Value(status),
        title = Value(title);
  static Insertable<PlaylistView> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<int>? status,
    Expression<String>? title,
    Expression<String>? visibility,
    Expression<String>? editLicense,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (status != null) 'status': status,
      if (title != null) 'title': title,
      if (visibility != null) 'visibility': visibility,
      if (editLicense != null) 'edit_license': editLicense,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaylistViewsCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<PlaylistLifeCycleState>? status,
      Value<String>? title,
      Value<String>? visibility,
      Value<String>? editLicense,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return PlaylistViewsCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      status: status ?? this.status,
      title: title ?? this.title,
      visibility: visibility ?? this.visibility,
      editLicense: editLicense ?? this.editLicense,
      isLoading: isLoading ?? this.isLoading,
      capabilities: capabilities ?? this.capabilities,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (aggregateId.present) {
      map['aggregate_id'] = Variable<String>(aggregateId.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (status.present) {
      map['status'] =
          Variable<int>(PlaylistViews.$converterstatus.toSql(status.value));
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<String>(visibility.value);
    }
    if (editLicense.present) {
      map['edit_license'] = Variable<String>(editLicense.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          PlaylistViews.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaylistViewsCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('title: $title, ')
          ..write('visibility: $visibility, ')
          ..write('editLicense: $editLicense, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class TrackViews extends Table with TableInfo<TrackViews, TrackView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  TrackViews(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _trackIdMeta =
      const VerificationMeta('trackId');
  late final GeneratedColumn<String> trackId = GeneratedColumn<String>(
      'track_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _playlistIdMeta =
      const VerificationMeta('playlistId');
  late final GeneratedColumn<String> playlistId = GeneratedColumn<String>(
      'playlist_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES playlist_views(aggregate_id)ON DELETE CASCADE');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
      'artist', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> durationMs =
      GeneratedColumn<String>('duration_ms', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(TrackViews.$converterdurationMs);
  late final GeneratedColumnWithTypeConverter<Int64, String> positionMs =
      GeneratedColumn<String>('position_ms', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(TrackViews.$converterpositionMs);
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> isOver =
      GeneratedColumn<String>('is_over', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(TrackViews.$converterisOver);
  late final GeneratedColumnWithTypeConverter<Int64, String> restoreSequence =
      GeneratedColumn<String>('restore_sequence', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(TrackViews.$converterrestoreSequence);
  static const VerificationMeta _fractionalKeyMeta =
      const VerificationMeta('fractionalKey');
  late final GeneratedColumn<String> fractionalKey = GeneratedColumn<String>(
      'fractional_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  @override
  List<GeneratedColumn> get $columns => [
        trackId,
        playlistId,
        title,
        artist,
        durationMs,
        positionMs,
        isDeleted,
        isArchived,
        isOver,
        restoreSequence,
        fractionalKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_views';
  @override
  VerificationContext validateIntegrity(Insertable<TrackView> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('track_id')) {
      context.handle(_trackIdMeta,
          trackId.isAcceptableOrUnknown(data['track_id']!, _trackIdMeta));
    } else if (isInserting) {
      context.missing(_trackIdMeta);
    }
    if (data.containsKey('playlist_id')) {
      context.handle(
          _playlistIdMeta,
          playlistId.isAcceptableOrUnknown(
              data['playlist_id']!, _playlistIdMeta));
    } else if (isInserting) {
      context.missing(_playlistIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(_artistMeta,
          artist.isAcceptableOrUnknown(data['artist']!, _artistMeta));
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    } else if (isInserting) {
      context.missing(_isDeletedMeta);
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    } else if (isInserting) {
      context.missing(_isArchivedMeta);
    }
    if (data.containsKey('fractional_key')) {
      context.handle(
          _fractionalKeyMeta,
          fractionalKey.isAcceptableOrUnknown(
              data['fractional_key']!, _fractionalKeyMeta));
    } else if (isInserting) {
      context.missing(_fractionalKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {trackId};
  @override
  TrackView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackView(
      trackId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}track_id'])!,
      playlistId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}playlist_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artist: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist'])!,
      durationMs: TrackViews.$converterdurationMs.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}duration_ms'])!),
      positionMs: TrackViews.$converterpositionMs.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}position_ms'])!),
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      isOver: TrackViews.$converterisOver.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}is_over'])!),
      restoreSequence: TrackViews.$converterrestoreSequence.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}restore_sequence'])!),
      fractionalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fractional_key'])!,
    );
  }

  @override
  TrackViews createAlias(String alias) {
    return TrackViews(attachedDatabase, alias);
  }

  static TypeConverter<Int64, String> $converterdurationMs =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterpositionMs =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterisOver =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterrestoreSequence =
      const Int64StringConverter();
  @override
  bool get dontWriteConstraints => true;
}

class TrackView extends DataClass implements Insertable<TrackView> {
  final String trackId;
  final String playlistId;
  final String title;
  final String artist;
  final Int64 durationMs;
  final Int64 positionMs;
  final bool isDeleted;
  final bool isArchived;
  final Int64 isOver;
  final Int64 restoreSequence;
  final String fractionalKey;
  const TrackView(
      {required this.trackId,
      required this.playlistId,
      required this.title,
      required this.artist,
      required this.durationMs,
      required this.positionMs,
      required this.isDeleted,
      required this.isArchived,
      required this.isOver,
      required this.restoreSequence,
      required this.fractionalKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['track_id'] = Variable<String>(trackId);
    map['playlist_id'] = Variable<String>(playlistId);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    {
      map['duration_ms'] =
          Variable<String>(TrackViews.$converterdurationMs.toSql(durationMs));
    }
    {
      map['position_ms'] =
          Variable<String>(TrackViews.$converterpositionMs.toSql(positionMs));
    }
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['is_archived'] = Variable<bool>(isArchived);
    {
      map['is_over'] =
          Variable<String>(TrackViews.$converterisOver.toSql(isOver));
    }
    {
      map['restore_sequence'] = Variable<String>(
          TrackViews.$converterrestoreSequence.toSql(restoreSequence));
    }
    map['fractional_key'] = Variable<String>(fractionalKey);
    return map;
  }

  TrackViewsCompanion toCompanion(bool nullToAbsent) {
    return TrackViewsCompanion(
      trackId: Value(trackId),
      playlistId: Value(playlistId),
      title: Value(title),
      artist: Value(artist),
      durationMs: Value(durationMs),
      positionMs: Value(positionMs),
      isDeleted: Value(isDeleted),
      isArchived: Value(isArchived),
      isOver: Value(isOver),
      restoreSequence: Value(restoreSequence),
      fractionalKey: Value(fractionalKey),
    );
  }

  factory TrackView.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackView(
      trackId: serializer.fromJson<String>(json['track_id']),
      playlistId: serializer.fromJson<String>(json['playlist_id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      durationMs: serializer.fromJson<Int64>(json['duration_ms']),
      positionMs: serializer.fromJson<Int64>(json['position_ms']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      isArchived: serializer.fromJson<bool>(json['is_archived']),
      isOver: serializer.fromJson<Int64>(json['is_over']),
      restoreSequence: serializer.fromJson<Int64>(json['restore_sequence']),
      fractionalKey: serializer.fromJson<String>(json['fractional_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'track_id': serializer.toJson<String>(trackId),
      'playlist_id': serializer.toJson<String>(playlistId),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'duration_ms': serializer.toJson<Int64>(durationMs),
      'position_ms': serializer.toJson<Int64>(positionMs),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'is_archived': serializer.toJson<bool>(isArchived),
      'is_over': serializer.toJson<Int64>(isOver),
      'restore_sequence': serializer.toJson<Int64>(restoreSequence),
      'fractional_key': serializer.toJson<String>(fractionalKey),
    };
  }

  TrackView copyWith(
          {String? trackId,
          String? playlistId,
          String? title,
          String? artist,
          Int64? durationMs,
          Int64? positionMs,
          bool? isDeleted,
          bool? isArchived,
          Int64? isOver,
          Int64? restoreSequence,
          String? fractionalKey}) =>
      TrackView(
        trackId: trackId ?? this.trackId,
        playlistId: playlistId ?? this.playlistId,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        durationMs: durationMs ?? this.durationMs,
        positionMs: positionMs ?? this.positionMs,
        isDeleted: isDeleted ?? this.isDeleted,
        isArchived: isArchived ?? this.isArchived,
        isOver: isOver ?? this.isOver,
        restoreSequence: restoreSequence ?? this.restoreSequence,
        fractionalKey: fractionalKey ?? this.fractionalKey,
      );
  TrackView copyWithCompanion(TrackViewsCompanion data) {
    return TrackView(
      trackId: data.trackId.present ? data.trackId.value : this.trackId,
      playlistId:
          data.playlistId.present ? data.playlistId.value : this.playlistId,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      durationMs:
          data.durationMs.present ? data.durationMs.value : this.durationMs,
      positionMs:
          data.positionMs.present ? data.positionMs.value : this.positionMs,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      isOver: data.isOver.present ? data.isOver.value : this.isOver,
      restoreSequence: data.restoreSequence.present
          ? data.restoreSequence.value
          : this.restoreSequence,
      fractionalKey: data.fractionalKey.present
          ? data.fractionalKey.value
          : this.fractionalKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackView(')
          ..write('trackId: $trackId, ')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('positionMs: $positionMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isOver: $isOver, ')
          ..write('restoreSequence: $restoreSequence, ')
          ..write('fractionalKey: $fractionalKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      trackId,
      playlistId,
      title,
      artist,
      durationMs,
      positionMs,
      isDeleted,
      isArchived,
      isOver,
      restoreSequence,
      fractionalKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackView &&
          other.trackId == this.trackId &&
          other.playlistId == this.playlistId &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.durationMs == this.durationMs &&
          other.positionMs == this.positionMs &&
          other.isDeleted == this.isDeleted &&
          other.isArchived == this.isArchived &&
          other.isOver == this.isOver &&
          other.restoreSequence == this.restoreSequence &&
          other.fractionalKey == this.fractionalKey);
}

class TrackViewsCompanion extends UpdateCompanion<TrackView> {
  final Value<String> trackId;
  final Value<String> playlistId;
  final Value<String> title;
  final Value<String> artist;
  final Value<Int64> durationMs;
  final Value<Int64> positionMs;
  final Value<bool> isDeleted;
  final Value<bool> isArchived;
  final Value<Int64> isOver;
  final Value<Int64> restoreSequence;
  final Value<String> fractionalKey;
  final Value<int> rowid;
  const TrackViewsCompanion({
    this.trackId = const Value.absent(),
    this.playlistId = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.isOver = const Value.absent(),
    this.restoreSequence = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TrackViewsCompanion.insert({
    required String trackId,
    required String playlistId,
    required String title,
    required String artist,
    required Int64 durationMs,
    required Int64 positionMs,
    required bool isDeleted,
    required bool isArchived,
    required Int64 isOver,
    required Int64 restoreSequence,
    required String fractionalKey,
    this.rowid = const Value.absent(),
  })  : trackId = Value(trackId),
        playlistId = Value(playlistId),
        title = Value(title),
        artist = Value(artist),
        durationMs = Value(durationMs),
        positionMs = Value(positionMs),
        isDeleted = Value(isDeleted),
        isArchived = Value(isArchived),
        isOver = Value(isOver),
        restoreSequence = Value(restoreSequence),
        fractionalKey = Value(fractionalKey);
  static Insertable<TrackView> custom({
    Expression<String>? trackId,
    Expression<String>? playlistId,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? durationMs,
    Expression<String>? positionMs,
    Expression<bool>? isDeleted,
    Expression<bool>? isArchived,
    Expression<String>? isOver,
    Expression<String>? restoreSequence,
    Expression<String>? fractionalKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (trackId != null) 'track_id': trackId,
      if (playlistId != null) 'playlist_id': playlistId,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (durationMs != null) 'duration_ms': durationMs,
      if (positionMs != null) 'position_ms': positionMs,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (isArchived != null) 'is_archived': isArchived,
      if (isOver != null) 'is_over': isOver,
      if (restoreSequence != null) 'restore_sequence': restoreSequence,
      if (fractionalKey != null) 'fractional_key': fractionalKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TrackViewsCompanion copyWith(
      {Value<String>? trackId,
      Value<String>? playlistId,
      Value<String>? title,
      Value<String>? artist,
      Value<Int64>? durationMs,
      Value<Int64>? positionMs,
      Value<bool>? isDeleted,
      Value<bool>? isArchived,
      Value<Int64>? isOver,
      Value<Int64>? restoreSequence,
      Value<String>? fractionalKey,
      Value<int>? rowid}) {
    return TrackViewsCompanion(
      trackId: trackId ?? this.trackId,
      playlistId: playlistId ?? this.playlistId,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      durationMs: durationMs ?? this.durationMs,
      positionMs: positionMs ?? this.positionMs,
      isDeleted: isDeleted ?? this.isDeleted,
      isArchived: isArchived ?? this.isArchived,
      isOver: isOver ?? this.isOver,
      restoreSequence: restoreSequence ?? this.restoreSequence,
      fractionalKey: fractionalKey ?? this.fractionalKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (trackId.present) {
      map['track_id'] = Variable<String>(trackId.value);
    }
    if (playlistId.present) {
      map['playlist_id'] = Variable<String>(playlistId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<String>(
          TrackViews.$converterdurationMs.toSql(durationMs.value));
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<String>(
          TrackViews.$converterpositionMs.toSql(positionMs.value));
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (isOver.present) {
      map['is_over'] =
          Variable<String>(TrackViews.$converterisOver.toSql(isOver.value));
    }
    if (restoreSequence.present) {
      map['restore_sequence'] = Variable<String>(
          TrackViews.$converterrestoreSequence.toSql(restoreSequence.value));
    }
    if (fractionalKey.present) {
      map['fractional_key'] = Variable<String>(fractionalKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackViewsCompanion(')
          ..write('trackId: $trackId, ')
          ..write('playlistId: $playlistId, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('durationMs: $durationMs, ')
          ..write('positionMs: $positionMs, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('isArchived: $isArchived, ')
          ..write('isOver: $isOver, ')
          ..write('restoreSequence: $restoreSequence, ')
          ..write('fractionalKey: $fractionalKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class UserProfiles extends Table with TableInfo<UserProfiles, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UserProfiles(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'PRIMARY KEY NOT NULL');
  static const VerificationMeta _handleMeta = const VerificationMeta('handle');
  late final GeneratedColumn<String> handle = GeneratedColumn<String>(
      'handle', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _followersCountMeta =
      const VerificationMeta('followersCount');
  late final GeneratedColumn<int> followersCount = GeneratedColumn<int>(
      'followers_count', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _followingCountMeta =
      const VerificationMeta('followingCount');
  late final GeneratedColumn<int> followingCount = GeneratedColumn<int>(
      'following_count', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _isPremiumMeta =
      const VerificationMeta('isPremium');
  late final GeneratedColumn<bool> isPremium = GeneratedColumn<bool>(
      'is_premium', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _preferencesJsonMeta =
      const VerificationMeta('preferencesJson');
  late final GeneratedColumn<String> preferencesJson = GeneratedColumn<String>(
      'preferences_json', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _profilePhotoMeta =
      const VerificationMeta('profilePhoto');
  late final GeneratedColumn<Uint8List> profilePhoto =
      GeneratedColumn<Uint8List>('profile_photo', aliasedName, true,
          type: DriftSqlType.blob,
          requiredDuringInsert: false,
          $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        handle,
        createdAt,
        followersCount,
        followingCount,
        isPremium,
        preferencesJson,
        profilePhoto
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(Insertable<UserProfile> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('handle')) {
      context.handle(_handleMeta,
          handle.isAcceptableOrUnknown(data['handle']!, _handleMeta));
    } else if (isInserting) {
      context.missing(_handleMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('followers_count')) {
      context.handle(
          _followersCountMeta,
          followersCount.isAcceptableOrUnknown(
              data['followers_count']!, _followersCountMeta));
    }
    if (data.containsKey('following_count')) {
      context.handle(
          _followingCountMeta,
          followingCount.isAcceptableOrUnknown(
              data['following_count']!, _followingCountMeta));
    }
    if (data.containsKey('is_premium')) {
      context.handle(_isPremiumMeta,
          isPremium.isAcceptableOrUnknown(data['is_premium']!, _isPremiumMeta));
    }
    if (data.containsKey('preferences_json')) {
      context.handle(
          _preferencesJsonMeta,
          preferencesJson.isAcceptableOrUnknown(
              data['preferences_json']!, _preferencesJsonMeta));
    }
    if (data.containsKey('profile_photo')) {
      context.handle(
          _profilePhotoMeta,
          profilePhoto.isAcceptableOrUnknown(
              data['profile_photo']!, _profilePhotoMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      handle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}handle'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      followersCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}followers_count']),
      followingCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}following_count']),
      isPremium: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_premium']),
      preferencesJson: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}preferences_json']),
      profilePhoto: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}profile_photo']),
    );
  }

  @override
  UserProfiles createAlias(String alias) {
    return UserProfiles(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final String id;
  final String handle;
  final int createdAt;

  /// Hydrated scalars
  final int? followersCount;

  /// @hydrate
  final int? followingCount;

  /// @hydrate
  final bool? isPremium;

  /// @hydrate
  /// Hydrated composite
  final String? preferencesJson;

  /// @hydrate, weight: composite
  /// Hydrated heavy asset
  final Uint8List? profilePhoto;
  const UserProfile(
      {required this.id,
      required this.handle,
      required this.createdAt,
      this.followersCount,
      this.followingCount,
      this.isPremium,
      this.preferencesJson,
      this.profilePhoto});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['handle'] = Variable<String>(handle);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || followersCount != null) {
      map['followers_count'] = Variable<int>(followersCount);
    }
    if (!nullToAbsent || followingCount != null) {
      map['following_count'] = Variable<int>(followingCount);
    }
    if (!nullToAbsent || isPremium != null) {
      map['is_premium'] = Variable<bool>(isPremium);
    }
    if (!nullToAbsent || preferencesJson != null) {
      map['preferences_json'] = Variable<String>(preferencesJson);
    }
    if (!nullToAbsent || profilePhoto != null) {
      map['profile_photo'] = Variable<Uint8List>(profilePhoto);
    }
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      handle: Value(handle),
      createdAt: Value(createdAt),
      followersCount: followersCount == null && nullToAbsent
          ? const Value.absent()
          : Value(followersCount),
      followingCount: followingCount == null && nullToAbsent
          ? const Value.absent()
          : Value(followingCount),
      isPremium: isPremium == null && nullToAbsent
          ? const Value.absent()
          : Value(isPremium),
      preferencesJson: preferencesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(preferencesJson),
      profilePhoto: profilePhoto == null && nullToAbsent
          ? const Value.absent()
          : Value(profilePhoto),
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      id: serializer.fromJson<String>(json['id']),
      handle: serializer.fromJson<String>(json['handle']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      followersCount: serializer.fromJson<int?>(json['followers_count']),
      followingCount: serializer.fromJson<int?>(json['following_count']),
      isPremium: serializer.fromJson<bool?>(json['is_premium']),
      preferencesJson: serializer.fromJson<String?>(json['preferences_json']),
      profilePhoto: serializer.fromJson<Uint8List?>(json['profile_photo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'handle': serializer.toJson<String>(handle),
      'created_at': serializer.toJson<int>(createdAt),
      'followers_count': serializer.toJson<int?>(followersCount),
      'following_count': serializer.toJson<int?>(followingCount),
      'is_premium': serializer.toJson<bool?>(isPremium),
      'preferences_json': serializer.toJson<String?>(preferencesJson),
      'profile_photo': serializer.toJson<Uint8List?>(profilePhoto),
    };
  }

  UserProfile copyWith(
          {String? id,
          String? handle,
          int? createdAt,
          Value<int?> followersCount = const Value.absent(),
          Value<int?> followingCount = const Value.absent(),
          Value<bool?> isPremium = const Value.absent(),
          Value<String?> preferencesJson = const Value.absent(),
          Value<Uint8List?> profilePhoto = const Value.absent()}) =>
      UserProfile(
        id: id ?? this.id,
        handle: handle ?? this.handle,
        createdAt: createdAt ?? this.createdAt,
        followersCount:
            followersCount.present ? followersCount.value : this.followersCount,
        followingCount:
            followingCount.present ? followingCount.value : this.followingCount,
        isPremium: isPremium.present ? isPremium.value : this.isPremium,
        preferencesJson: preferencesJson.present
            ? preferencesJson.value
            : this.preferencesJson,
        profilePhoto:
            profilePhoto.present ? profilePhoto.value : this.profilePhoto,
      );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      id: data.id.present ? data.id.value : this.id,
      handle: data.handle.present ? data.handle.value : this.handle,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      followersCount: data.followersCount.present
          ? data.followersCount.value
          : this.followersCount,
      followingCount: data.followingCount.present
          ? data.followingCount.value
          : this.followingCount,
      isPremium: data.isPremium.present ? data.isPremium.value : this.isPremium,
      preferencesJson: data.preferencesJson.present
          ? data.preferencesJson.value
          : this.preferencesJson,
      profilePhoto: data.profilePhoto.present
          ? data.profilePhoto.value
          : this.profilePhoto,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('id: $id, ')
          ..write('handle: $handle, ')
          ..write('createdAt: $createdAt, ')
          ..write('followersCount: $followersCount, ')
          ..write('followingCount: $followingCount, ')
          ..write('isPremium: $isPremium, ')
          ..write('preferencesJson: $preferencesJson, ')
          ..write('profilePhoto: $profilePhoto')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      handle,
      createdAt,
      followersCount,
      followingCount,
      isPremium,
      preferencesJson,
      $driftBlobEquality.hash(profilePhoto));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.id == this.id &&
          other.handle == this.handle &&
          other.createdAt == this.createdAt &&
          other.followersCount == this.followersCount &&
          other.followingCount == this.followingCount &&
          other.isPremium == this.isPremium &&
          other.preferencesJson == this.preferencesJson &&
          $driftBlobEquality.equals(other.profilePhoto, this.profilePhoto));
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> id;
  final Value<String> handle;
  final Value<int> createdAt;
  final Value<int?> followersCount;
  final Value<int?> followingCount;
  final Value<bool?> isPremium;
  final Value<String?> preferencesJson;
  final Value<Uint8List?> profilePhoto;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.handle = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.followersCount = const Value.absent(),
    this.followingCount = const Value.absent(),
    this.isPremium = const Value.absent(),
    this.preferencesJson = const Value.absent(),
    this.profilePhoto = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String id,
    required String handle,
    required int createdAt,
    this.followersCount = const Value.absent(),
    this.followingCount = const Value.absent(),
    this.isPremium = const Value.absent(),
    this.preferencesJson = const Value.absent(),
    this.profilePhoto = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        handle = Value(handle),
        createdAt = Value(createdAt);
  static Insertable<UserProfile> custom({
    Expression<String>? id,
    Expression<String>? handle,
    Expression<int>? createdAt,
    Expression<int>? followersCount,
    Expression<int>? followingCount,
    Expression<bool>? isPremium,
    Expression<String>? preferencesJson,
    Expression<Uint8List>? profilePhoto,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (handle != null) 'handle': handle,
      if (createdAt != null) 'created_at': createdAt,
      if (followersCount != null) 'followers_count': followersCount,
      if (followingCount != null) 'following_count': followingCount,
      if (isPremium != null) 'is_premium': isPremium,
      if (preferencesJson != null) 'preferences_json': preferencesJson,
      if (profilePhoto != null) 'profile_photo': profilePhoto,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith(
      {Value<String>? id,
      Value<String>? handle,
      Value<int>? createdAt,
      Value<int?>? followersCount,
      Value<int?>? followingCount,
      Value<bool?>? isPremium,
      Value<String?>? preferencesJson,
      Value<Uint8List?>? profilePhoto,
      Value<int>? rowid}) {
    return UserProfilesCompanion(
      id: id ?? this.id,
      handle: handle ?? this.handle,
      createdAt: createdAt ?? this.createdAt,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isPremium: isPremium ?? this.isPremium,
      preferencesJson: preferencesJson ?? this.preferencesJson,
      profilePhoto: profilePhoto ?? this.profilePhoto,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (handle.present) {
      map['handle'] = Variable<String>(handle.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (followersCount.present) {
      map['followers_count'] = Variable<int>(followersCount.value);
    }
    if (followingCount.present) {
      map['following_count'] = Variable<int>(followingCount.value);
    }
    if (isPremium.present) {
      map['is_premium'] = Variable<bool>(isPremium.value);
    }
    if (preferencesJson.present) {
      map['preferences_json'] = Variable<String>(preferencesJson.value);
    }
    if (profilePhoto.present) {
      map['profile_photo'] = Variable<Uint8List>(profilePhoto.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('handle: $handle, ')
          ..write('createdAt: $createdAt, ')
          ..write('followersCount: $followersCount, ')
          ..write('followingCount: $followingCount, ')
          ..write('isPremium: $isPremium, ')
          ..write('preferencesJson: $preferencesJson, ')
          ..write('profilePhoto: $profilePhoto, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class HydrationQueue extends Table
    with TableInfo<HydrationQueue, HydrationQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  HydrationQueue(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'PRIMARY KEY AUTOINCREMENT');
  static const VerificationMeta _targetTableMeta =
      const VerificationMeta('targetTable');
  late final GeneratedColumn<String> targetTable = GeneratedColumn<String>(
      'target_table', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _recordIdMeta =
      const VerificationMeta('recordId');
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
      'record_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _fieldNameMeta =
      const VerificationMeta('fieldName');
  late final GeneratedColumn<String> fieldName = GeneratedColumn<String>(
      'field_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<PayloadWeight, int> weight =
      GeneratedColumn<int>('weight', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT 0',
              defaultValue: const CustomExpression('0'))
          .withConverter<PayloadWeight>(HydrationQueue.$converterweight);
  late final GeneratedColumnWithTypeConverter<HydrationMode, int> mode =
      GeneratedColumn<int>('mode', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT 1',
              defaultValue: const CustomExpression('1'))
          .withConverter<HydrationMode>(HydrationQueue.$convertermode);
  late final GeneratedColumnWithTypeConverter<HydrationStatus, int> status =
      GeneratedColumn<int>('status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT 0',
              defaultValue: const CustomExpression('0'))
          .withConverter<HydrationStatus>(HydrationQueue.$converterstatus);
  static const VerificationMeta _remoteUrlMeta =
      const VerificationMeta('remoteUrl');
  late final GeneratedColumn<String> remoteUrl = GeneratedColumn<String>(
      'remote_url', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT (strftime(\'%s\', \'now\'))',
      defaultValue: const CustomExpression('strftime(\'%s\', \'now\')'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
  static const VerificationMeta _nextRetryAtMeta =
      const VerificationMeta('nextRetryAt');
  late final GeneratedColumn<int> nextRetryAt = GeneratedColumn<int>(
      'next_retry_at', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        targetTable,
        recordId,
        fieldName,
        weight,
        mode,
        status,
        remoteUrl,
        createdAt,
        retryCount,
        nextRetryAt,
        lastError
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'hydration_queue';
  @override
  VerificationContext validateIntegrity(Insertable<HydrationQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('target_table')) {
      context.handle(
          _targetTableMeta,
          targetTable.isAcceptableOrUnknown(
              data['target_table']!, _targetTableMeta));
    } else if (isInserting) {
      context.missing(_targetTableMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(_recordIdMeta,
          recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta));
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('field_name')) {
      context.handle(_fieldNameMeta,
          fieldName.isAcceptableOrUnknown(data['field_name']!, _fieldNameMeta));
    } else if (isInserting) {
      context.missing(_fieldNameMeta);
    }
    if (data.containsKey('remote_url')) {
      context.handle(_remoteUrlMeta,
          remoteUrl.isAcceptableOrUnknown(data['remote_url']!, _remoteUrlMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('next_retry_at')) {
      context.handle(
          _nextRetryAtMeta,
          nextRetryAt.isAcceptableOrUnknown(
              data['next_retry_at']!, _nextRetryAtMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {targetTable, recordId, fieldName},
      ];
  @override
  HydrationQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HydrationQueueData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      targetTable: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}target_table'])!,
      recordId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}record_id'])!,
      fieldName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}field_name'])!,
      weight: HydrationQueue.$converterweight.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}weight'])!),
      mode: HydrationQueue.$convertermode.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}mode'])!),
      status: HydrationQueue.$converterstatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}status'])!),
      remoteUrl: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}remote_url']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      nextRetryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}next_retry_at']),
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
    );
  }

  @override
  HydrationQueue createAlias(String alias) {
    return HydrationQueue(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PayloadWeight, int, int> $converterweight =
      const EnumIndexConverter<PayloadWeight>(PayloadWeight.values);
  static JsonTypeConverter2<HydrationMode, int, int> $convertermode =
      const EnumIndexConverter<HydrationMode>(HydrationMode.values);
  static JsonTypeConverter2<HydrationStatus, int, int> $converterstatus =
      const EnumIndexConverter<HydrationStatus>(HydrationStatus.values);
  @override
  List<String> get customConstraints => const [
        'CHECK(weight != 2 OR remote_url IS NOT NULL)',
        'UNIQUE(target_table, record_id, field_name)'
      ];
  @override
  bool get dontWriteConstraints => true;
}

class HydrationQueueData extends DataClass
    implements Insertable<HydrationQueueData> {
  final int id;
  final String targetTable;
  final String recordId;
  final String fieldName;
  final PayloadWeight weight;
  final HydrationMode mode;
  final HydrationStatus status;
  final String? remoteUrl;
  final int createdAt;

  /// Retry tracking & backoff scheduling
  final int retryCount;
  final int? nextRetryAt;
  final String? lastError;
  const HydrationQueueData(
      {required this.id,
      required this.targetTable,
      required this.recordId,
      required this.fieldName,
      required this.weight,
      required this.mode,
      required this.status,
      this.remoteUrl,
      required this.createdAt,
      required this.retryCount,
      this.nextRetryAt,
      this.lastError});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['target_table'] = Variable<String>(targetTable);
    map['record_id'] = Variable<String>(recordId);
    map['field_name'] = Variable<String>(fieldName);
    {
      map['weight'] =
          Variable<int>(HydrationQueue.$converterweight.toSql(weight));
    }
    {
      map['mode'] = Variable<int>(HydrationQueue.$convertermode.toSql(mode));
    }
    {
      map['status'] =
          Variable<int>(HydrationQueue.$converterstatus.toSql(status));
    }
    if (!nullToAbsent || remoteUrl != null) {
      map['remote_url'] = Variable<String>(remoteUrl);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || nextRetryAt != null) {
      map['next_retry_at'] = Variable<int>(nextRetryAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  HydrationQueueCompanion toCompanion(bool nullToAbsent) {
    return HydrationQueueCompanion(
      id: Value(id),
      targetTable: Value(targetTable),
      recordId: Value(recordId),
      fieldName: Value(fieldName),
      weight: Value(weight),
      mode: Value(mode),
      status: Value(status),
      remoteUrl: remoteUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteUrl),
      createdAt: Value(createdAt),
      retryCount: Value(retryCount),
      nextRetryAt: nextRetryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRetryAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory HydrationQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HydrationQueueData(
      id: serializer.fromJson<int>(json['id']),
      targetTable: serializer.fromJson<String>(json['target_table']),
      recordId: serializer.fromJson<String>(json['record_id']),
      fieldName: serializer.fromJson<String>(json['field_name']),
      weight: HydrationQueue.$converterweight
          .fromJson(serializer.fromJson<int>(json['weight'])),
      mode: HydrationQueue.$convertermode
          .fromJson(serializer.fromJson<int>(json['mode'])),
      status: HydrationQueue.$converterstatus
          .fromJson(serializer.fromJson<int>(json['status'])),
      remoteUrl: serializer.fromJson<String?>(json['remote_url']),
      createdAt: serializer.fromJson<int>(json['created_at']),
      retryCount: serializer.fromJson<int>(json['retry_count']),
      nextRetryAt: serializer.fromJson<int?>(json['next_retry_at']),
      lastError: serializer.fromJson<String?>(json['last_error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'target_table': serializer.toJson<String>(targetTable),
      'record_id': serializer.toJson<String>(recordId),
      'field_name': serializer.toJson<String>(fieldName),
      'weight': serializer
          .toJson<int>(HydrationQueue.$converterweight.toJson(weight)),
      'mode':
          serializer.toJson<int>(HydrationQueue.$convertermode.toJson(mode)),
      'status': serializer
          .toJson<int>(HydrationQueue.$converterstatus.toJson(status)),
      'remote_url': serializer.toJson<String?>(remoteUrl),
      'created_at': serializer.toJson<int>(createdAt),
      'retry_count': serializer.toJson<int>(retryCount),
      'next_retry_at': serializer.toJson<int?>(nextRetryAt),
      'last_error': serializer.toJson<String?>(lastError),
    };
  }

  HydrationQueueData copyWith(
          {int? id,
          String? targetTable,
          String? recordId,
          String? fieldName,
          PayloadWeight? weight,
          HydrationMode? mode,
          HydrationStatus? status,
          Value<String?> remoteUrl = const Value.absent(),
          int? createdAt,
          int? retryCount,
          Value<int?> nextRetryAt = const Value.absent(),
          Value<String?> lastError = const Value.absent()}) =>
      HydrationQueueData(
        id: id ?? this.id,
        targetTable: targetTable ?? this.targetTable,
        recordId: recordId ?? this.recordId,
        fieldName: fieldName ?? this.fieldName,
        weight: weight ?? this.weight,
        mode: mode ?? this.mode,
        status: status ?? this.status,
        remoteUrl: remoteUrl.present ? remoteUrl.value : this.remoteUrl,
        createdAt: createdAt ?? this.createdAt,
        retryCount: retryCount ?? this.retryCount,
        nextRetryAt: nextRetryAt.present ? nextRetryAt.value : this.nextRetryAt,
        lastError: lastError.present ? lastError.value : this.lastError,
      );
  HydrationQueueData copyWithCompanion(HydrationQueueCompanion data) {
    return HydrationQueueData(
      id: data.id.present ? data.id.value : this.id,
      targetTable:
          data.targetTable.present ? data.targetTable.value : this.targetTable,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      fieldName: data.fieldName.present ? data.fieldName.value : this.fieldName,
      weight: data.weight.present ? data.weight.value : this.weight,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      remoteUrl: data.remoteUrl.present ? data.remoteUrl.value : this.remoteUrl,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      nextRetryAt:
          data.nextRetryAt.present ? data.nextRetryAt.value : this.nextRetryAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HydrationQueueData(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('recordId: $recordId, ')
          ..write('fieldName: $fieldName, ')
          ..write('weight: $weight, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('remoteUrl: $remoteUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, targetTable, recordId, fieldName, weight,
      mode, status, remoteUrl, createdAt, retryCount, nextRetryAt, lastError);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HydrationQueueData &&
          other.id == this.id &&
          other.targetTable == this.targetTable &&
          other.recordId == this.recordId &&
          other.fieldName == this.fieldName &&
          other.weight == this.weight &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.remoteUrl == this.remoteUrl &&
          other.createdAt == this.createdAt &&
          other.retryCount == this.retryCount &&
          other.nextRetryAt == this.nextRetryAt &&
          other.lastError == this.lastError);
}

class HydrationQueueCompanion extends UpdateCompanion<HydrationQueueData> {
  final Value<int> id;
  final Value<String> targetTable;
  final Value<String> recordId;
  final Value<String> fieldName;
  final Value<PayloadWeight> weight;
  final Value<HydrationMode> mode;
  final Value<HydrationStatus> status;
  final Value<String?> remoteUrl;
  final Value<int> createdAt;
  final Value<int> retryCount;
  final Value<int?> nextRetryAt;
  final Value<String?> lastError;
  const HydrationQueueCompanion({
    this.id = const Value.absent(),
    this.targetTable = const Value.absent(),
    this.recordId = const Value.absent(),
    this.fieldName = const Value.absent(),
    this.weight = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.remoteUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  HydrationQueueCompanion.insert({
    this.id = const Value.absent(),
    required String targetTable,
    required String recordId,
    required String fieldName,
    this.weight = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.remoteUrl = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.nextRetryAt = const Value.absent(),
    this.lastError = const Value.absent(),
  })  : targetTable = Value(targetTable),
        recordId = Value(recordId),
        fieldName = Value(fieldName);
  static Insertable<HydrationQueueData> custom({
    Expression<int>? id,
    Expression<String>? targetTable,
    Expression<String>? recordId,
    Expression<String>? fieldName,
    Expression<int>? weight,
    Expression<int>? mode,
    Expression<int>? status,
    Expression<String>? remoteUrl,
    Expression<int>? createdAt,
    Expression<int>? retryCount,
    Expression<int>? nextRetryAt,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (targetTable != null) 'target_table': targetTable,
      if (recordId != null) 'record_id': recordId,
      if (fieldName != null) 'field_name': fieldName,
      if (weight != null) 'weight': weight,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (remoteUrl != null) 'remote_url': remoteUrl,
      if (createdAt != null) 'created_at': createdAt,
      if (retryCount != null) 'retry_count': retryCount,
      if (nextRetryAt != null) 'next_retry_at': nextRetryAt,
      if (lastError != null) 'last_error': lastError,
    });
  }

  HydrationQueueCompanion copyWith(
      {Value<int>? id,
      Value<String>? targetTable,
      Value<String>? recordId,
      Value<String>? fieldName,
      Value<PayloadWeight>? weight,
      Value<HydrationMode>? mode,
      Value<HydrationStatus>? status,
      Value<String?>? remoteUrl,
      Value<int>? createdAt,
      Value<int>? retryCount,
      Value<int?>? nextRetryAt,
      Value<String?>? lastError}) {
    return HydrationQueueCompanion(
      id: id ?? this.id,
      targetTable: targetTable ?? this.targetTable,
      recordId: recordId ?? this.recordId,
      fieldName: fieldName ?? this.fieldName,
      weight: weight ?? this.weight,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      remoteUrl: remoteUrl ?? this.remoteUrl,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      nextRetryAt: nextRetryAt ?? this.nextRetryAt,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (targetTable.present) {
      map['target_table'] = Variable<String>(targetTable.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (fieldName.present) {
      map['field_name'] = Variable<String>(fieldName.value);
    }
    if (weight.present) {
      map['weight'] =
          Variable<int>(HydrationQueue.$converterweight.toSql(weight.value));
    }
    if (mode.present) {
      map['mode'] =
          Variable<int>(HydrationQueue.$convertermode.toSql(mode.value));
    }
    if (status.present) {
      map['status'] =
          Variable<int>(HydrationQueue.$converterstatus.toSql(status.value));
    }
    if (remoteUrl.present) {
      map['remote_url'] = Variable<String>(remoteUrl.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (nextRetryAt.present) {
      map['next_retry_at'] = Variable<int>(nextRetryAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HydrationQueueCompanion(')
          ..write('id: $id, ')
          ..write('targetTable: $targetTable, ')
          ..write('recordId: $recordId, ')
          ..write('fieldName: $fieldName, ')
          ..write('weight: $weight, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('remoteUrl: $remoteUrl, ')
          ..write('createdAt: $createdAt, ')
          ..write('retryCount: $retryCount, ')
          ..write('nextRetryAt: $nextRetryAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class Songs extends Table with TableInfo<Songs, Song> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Songs(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
      'artist', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _lyricsMeta = const VerificationMeta('lyrics');
  late final GeneratedColumn<String> lyrics = GeneratedColumn<String>(
      'lyrics', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _bpmMeta = const VerificationMeta('bpm');
  late final GeneratedColumn<int> bpm = GeneratedColumn<int>(
      'bpm', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _audioKeyMeta =
      const VerificationMeta('audioKey');
  late final GeneratedColumn<String> audioKey = GeneratedColumn<String>(
      'audio_key', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  late final GeneratedColumnWithTypeConverter<HydrationStatus, int>
      hydrationStatus = GeneratedColumn<int>(
              'hydration_status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT 2',
              defaultValue: const CustomExpression('2'))
          .withConverter<HydrationStatus>(Songs.$converterhydrationStatus);
  @override
  List<GeneratedColumn> get $columns =>
      [id, title, artist, lyrics, bpm, audioKey, hydrationStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'songs';
  @override
  VerificationContext validateIntegrity(Insertable<Song> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('artist')) {
      context.handle(_artistMeta,
          artist.isAcceptableOrUnknown(data['artist']!, _artistMeta));
    } else if (isInserting) {
      context.missing(_artistMeta);
    }
    if (data.containsKey('lyrics')) {
      context.handle(_lyricsMeta,
          lyrics.isAcceptableOrUnknown(data['lyrics']!, _lyricsMeta));
    } else if (isInserting) {
      context.missing(_lyricsMeta);
    }
    if (data.containsKey('bpm')) {
      context.handle(
          _bpmMeta, bpm.isAcceptableOrUnknown(data['bpm']!, _bpmMeta));
    }
    if (data.containsKey('audio_key')) {
      context.handle(_audioKeyMeta,
          audioKey.isAcceptableOrUnknown(data['audio_key']!, _audioKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Song map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Song(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      artist: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist'])!,
      lyrics: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lyrics'])!,
      bpm: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}bpm']),
      audioKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}audio_key']),
      hydrationStatus: Songs.$converterhydrationStatus.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hydration_status'])!),
    );
  }

  @override
  Songs createAlias(String alias) {
    return Songs(attachedDatabase, alias);
  }

  static JsonTypeConverter2<HydrationStatus, int, int>
      $converterhydrationStatus =
      const EnumIndexConverter<HydrationStatus>(HydrationStatus.values);
  @override
  bool get dontWriteConstraints => true;
}

class Song extends DataClass implements Insertable<Song> {
  final String id;
  final String title;
  final String artist;
  final String lyrics;
  final int? bpm;
  final String? audioKey;
  final HydrationStatus hydrationStatus;
  const Song(
      {required this.id,
      required this.title,
      required this.artist,
      required this.lyrics,
      this.bpm,
      this.audioKey,
      required this.hydrationStatus});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['artist'] = Variable<String>(artist);
    map['lyrics'] = Variable<String>(lyrics);
    if (!nullToAbsent || bpm != null) {
      map['bpm'] = Variable<int>(bpm);
    }
    if (!nullToAbsent || audioKey != null) {
      map['audio_key'] = Variable<String>(audioKey);
    }
    {
      map['hydration_status'] =
          Variable<int>(Songs.$converterhydrationStatus.toSql(hydrationStatus));
    }
    return map;
  }

  SongsCompanion toCompanion(bool nullToAbsent) {
    return SongsCompanion(
      id: Value(id),
      title: Value(title),
      artist: Value(artist),
      lyrics: Value(lyrics),
      bpm: bpm == null && nullToAbsent ? const Value.absent() : Value(bpm),
      audioKey: audioKey == null && nullToAbsent
          ? const Value.absent()
          : Value(audioKey),
      hydrationStatus: Value(hydrationStatus),
    );
  }

  factory Song.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Song(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      artist: serializer.fromJson<String>(json['artist']),
      lyrics: serializer.fromJson<String>(json['lyrics']),
      bpm: serializer.fromJson<int?>(json['bpm']),
      audioKey: serializer.fromJson<String?>(json['audio_key']),
      hydrationStatus: Songs.$converterhydrationStatus
          .fromJson(serializer.fromJson<int>(json['hydration_status'])),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'artist': serializer.toJson<String>(artist),
      'lyrics': serializer.toJson<String>(lyrics),
      'bpm': serializer.toJson<int?>(bpm),
      'audio_key': serializer.toJson<String?>(audioKey),
      'hydration_status': serializer
          .toJson<int>(Songs.$converterhydrationStatus.toJson(hydrationStatus)),
    };
  }

  Song copyWith(
          {String? id,
          String? title,
          String? artist,
          String? lyrics,
          Value<int?> bpm = const Value.absent(),
          Value<String?> audioKey = const Value.absent(),
          HydrationStatus? hydrationStatus}) =>
      Song(
        id: id ?? this.id,
        title: title ?? this.title,
        artist: artist ?? this.artist,
        lyrics: lyrics ?? this.lyrics,
        bpm: bpm.present ? bpm.value : this.bpm,
        audioKey: audioKey.present ? audioKey.value : this.audioKey,
        hydrationStatus: hydrationStatus ?? this.hydrationStatus,
      );
  Song copyWithCompanion(SongsCompanion data) {
    return Song(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      artist: data.artist.present ? data.artist.value : this.artist,
      lyrics: data.lyrics.present ? data.lyrics.value : this.lyrics,
      bpm: data.bpm.present ? data.bpm.value : this.bpm,
      audioKey: data.audioKey.present ? data.audioKey.value : this.audioKey,
      hydrationStatus: data.hydrationStatus.present
          ? data.hydrationStatus.value
          : this.hydrationStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Song(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('lyrics: $lyrics, ')
          ..write('bpm: $bpm, ')
          ..write('audioKey: $audioKey, ')
          ..write('hydrationStatus: $hydrationStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, title, artist, lyrics, bpm, audioKey, hydrationStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Song &&
          other.id == this.id &&
          other.title == this.title &&
          other.artist == this.artist &&
          other.lyrics == this.lyrics &&
          other.bpm == this.bpm &&
          other.audioKey == this.audioKey &&
          other.hydrationStatus == this.hydrationStatus);
}

class SongsCompanion extends UpdateCompanion<Song> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> artist;
  final Value<String> lyrics;
  final Value<int?> bpm;
  final Value<String?> audioKey;
  final Value<HydrationStatus> hydrationStatus;
  final Value<int> rowid;
  const SongsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.artist = const Value.absent(),
    this.lyrics = const Value.absent(),
    this.bpm = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.hydrationStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SongsCompanion.insert({
    required String id,
    required String title,
    required String artist,
    required String lyrics,
    this.bpm = const Value.absent(),
    this.audioKey = const Value.absent(),
    this.hydrationStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        title = Value(title),
        artist = Value(artist),
        lyrics = Value(lyrics);
  static Insertable<Song> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? artist,
    Expression<String>? lyrics,
    Expression<int>? bpm,
    Expression<String>? audioKey,
    Expression<int>? hydrationStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (artist != null) 'artist': artist,
      if (lyrics != null) 'lyrics': lyrics,
      if (bpm != null) 'bpm': bpm,
      if (audioKey != null) 'audio_key': audioKey,
      if (hydrationStatus != null) 'hydration_status': hydrationStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SongsCompanion copyWith(
      {Value<String>? id,
      Value<String>? title,
      Value<String>? artist,
      Value<String>? lyrics,
      Value<int?>? bpm,
      Value<String?>? audioKey,
      Value<HydrationStatus>? hydrationStatus,
      Value<int>? rowid}) {
    return SongsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      lyrics: lyrics ?? this.lyrics,
      bpm: bpm ?? this.bpm,
      audioKey: audioKey ?? this.audioKey,
      hydrationStatus: hydrationStatus ?? this.hydrationStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (lyrics.present) {
      map['lyrics'] = Variable<String>(lyrics.value);
    }
    if (bpm.present) {
      map['bpm'] = Variable<int>(bpm.value);
    }
    if (audioKey.present) {
      map['audio_key'] = Variable<String>(audioKey.value);
    }
    if (hydrationStatus.present) {
      map['hydration_status'] = Variable<int>(
          Songs.$converterhydrationStatus.toSql(hydrationStatus.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SongsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('artist: $artist, ')
          ..write('lyrics: $lyrics, ')
          ..write('bpm: $bpm, ')
          ..write('audioKey: $audioKey, ')
          ..write('hydrationStatus: $hydrationStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final Clocks clocks = Clocks(this);
  late final OutboxQueue outboxQueue = OutboxQueue(this);
  late final SessionMetadata sessionMetadata = SessionMetadata(this);
  late final Playlists playlists = Playlists(this);
  late final Tracks tracks = Tracks(this);
  late final Index idxTracksPlaylist = Index('idx_tracks_playlist',
      'CREATE INDEX idx_tracks_playlist ON tracks (playlist_id)');
  late final PlaylistViews playlistViews = PlaylistViews(this);
  late final TrackViews trackViews = TrackViews(this);
  late final UserProfiles userProfiles = UserProfiles(this);
  late final HydrationQueue hydrationQueue = HydrationQueue(this);
  late final Index idxHydrationQueuePending = Index(
      'idx_hydration_queue_pending',
      'CREATE INDEX idx_hydration_queue_pending ON hydration_queue (status, next_retry_at, mode, target_table)');
  late final Songs songs = Songs(this);
  Future<int> upsertClock(String id, ({String clientId, Int64 clock}) barrier) {
    return customInsert(
      'INSERT INTO clocks (id, barrier) VALUES (?1, ?2) ON CONFLICT (id) DO UPDATE SET barrier = ?2',
      variables: [
        Variable<String>(id),
        Variable<String>(Clocks.$converterbarrier.toSql(barrier))
      ],
      updates: {this.clocks},
    );
  }

  Future<int> deleteClock(String id) {
    return customUpdate(
      'DELETE FROM clocks WHERE id = ?1',
      variables: [Variable<String>(id)],
      updates: {this.clocks},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> insertPlaylist(
      String aggregateId,
      bool isDeleted,
      PlaylistLifeCycleState status,
      String title,
      String visibility,
      String editLicense,
      bool isLoading) {
    return customInsert(
      'INSERT INTO playlists (aggregate_id, is_deleted, status, title, visibility, edit_license, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7)',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<int>(Playlists.$converterstatus.toSql(status)),
        Variable<String>(title),
        Variable<String>(visibility),
        Variable<String>(editLicense),
        Variable<bool>(isLoading)
      ],
      updates: {this.playlists},
    );
  }

  Future<int> updatePlaylistTitle(String newTitle, String playlistId) {
    return customUpdate(
      'UPDATE playlists SET title = ?1 WHERE aggregate_id = ?2',
      variables: [Variable<String>(newTitle), Variable<String>(playlistId)],
      updates: {this.playlists},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updatePlaylistVisibility(
      String newVisibility, String playlistId) {
    return customUpdate(
      'UPDATE playlists SET visibility = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<String>(newVisibility),
        Variable<String>(playlistId)
      ],
      updates: {this.playlists},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updatePlaylistEditLicense(
      String newEditLicense, String playlistId) {
    return customUpdate(
      'UPDATE playlists SET edit_license = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<String>(newEditLicense),
        Variable<String>(playlistId)
      ],
      updates: {this.playlists},
      updateKind: UpdateKind.update,
    );
  }

  Selectable<PlaylistState> getPlaylistById(String playlistId) {
    return customSelect(
        'SELECT p.aggregate_id AS aggregateId, p.is_deleted AS isDeleted, p.status AS status, c.barrier AS lamportClock, p.title AS title, p.visibility AS visibility, p.edit_license AS editLicense, p.is_loading AS isLoading FROM playlists AS p INNER JOIN clocks AS c ON c.id =(p.aggregate_id || \':root\')WHERE p.aggregate_id = ?1',
        variables: [
          Variable<String>(playlistId)
        ],
        readsFrom: {
          this.playlists,
          this.clocks,
        }).map((QueryRow row) => PlaylistState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          status: Playlists.$converterstatus.fromSql(row.read<int>('status')),
          lamportClock: Clocks.$converterbarrier
              .fromSql(row.read<String>('lamportClock')),
          title: row.read<String>('title'),
          visibility: row.read<String>('visibility'),
          editLicense: row.read<String>('editLicense'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Future<int> insertTrack(
      String trackId,
      String playlistId,
      String title,
      String artist,
      Int64 durationMs,
      Int64 positionMs,
      bool isDeleted,
      bool isArchived,
      Int64 isOver,
      Int64 restoreSequence,
      String fractionalKey) {
    return customInsert(
      'INSERT INTO tracks (track_id, playlist_id, title, artist, duration_ms, position_ms, is_deleted, is_archived, is_over, restore_sequence, fractional_key) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11)',
      variables: [
        Variable<String>(trackId),
        Variable<String>(playlistId),
        Variable<String>(title),
        Variable<String>(artist),
        Variable<String>(Tracks.$converterdurationMs.toSql(durationMs)),
        Variable<String>(Tracks.$converterpositionMs.toSql(positionMs)),
        Variable<bool>(isDeleted),
        Variable<bool>(isArchived),
        Variable<String>(Tracks.$converterisOver.toSql(isOver)),
        Variable<String>(
            Tracks.$converterrestoreSequence.toSql(restoreSequence)),
        Variable<String>(fractionalKey)
      ],
      updates: {this.tracks},
    );
  }

  Future<int> updateTrackTitle(
      String newTitle, String trackId, String playlistId) {
    return customUpdate(
      'UPDATE tracks SET title = ?1 WHERE track_id = ?2 AND playlist_id = ?3',
      variables: [
        Variable<String>(newTitle),
        Variable<String>(trackId),
        Variable<String>(playlistId)
      ],
      updates: {this.tracks},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> removeTrack(String trackId, String playlistId) {
    return customUpdate(
      'DELETE FROM tracks WHERE track_id = ?1 AND playlist_id = ?2',
      variables: [Variable<String>(trackId), Variable<String>(playlistId)],
      updates: {this.tracks},
      updateKind: UpdateKind.delete,
    );
  }

  Selectable<GetTracksForPlaylistResult> getTracksForPlaylist(
      String playlistId) {
    return customSelect(
        'SELECT t.*, c.barrier AS barrier FROM tracks AS t INNER JOIN clocks AS c ON c.id =(t.playlist_id || \':\' || t.track_id)WHERE t.playlist_id = ?1',
        variables: [
          Variable<String>(playlistId)
        ],
        readsFrom: {
          this.clocks,
          this.tracks,
        }).map((QueryRow row) => GetTracksForPlaylistResult(
          trackId: row.read<String>('track_id'),
          playlistId: row.read<String>('playlist_id'),
          title: row.read<String>('title'),
          artist: row.read<String>('artist'),
          durationMs: Tracks.$converterdurationMs
              .fromSql(row.read<String>('duration_ms')),
          positionMs: Tracks.$converterpositionMs
              .fromSql(row.read<String>('position_ms')),
          isDeleted: row.read<bool>('is_deleted'),
          isArchived: row.read<bool>('is_archived'),
          isOver: Tracks.$converterisOver.fromSql(row.read<String>('is_over')),
          restoreSequence: Tracks.$converterrestoreSequence
              .fromSql(row.read<String>('restore_sequence')),
          fractionalKey: row.read<String>('fractional_key'),
          barrier:
              Clocks.$converterbarrier.fromSql(row.read<String>('barrier')),
        ));
  }

  Selectable<PlaylistState> getPlaylistViewById(String playlistId) {
    return customSelect(
        'SELECT pv.aggregate_id AS aggregateId, pv.is_deleted AS isDeleted, pv.status AS status, c.barrier AS lamportClock, pv.title AS title, pv.visibility AS visibility, pv.edit_license AS editLicense, pv.is_loading AS isLoading FROM playlist_views AS pv INNER JOIN clocks AS c ON c.id =(pv.aggregate_id || \':root\')WHERE pv.aggregate_id = ?1',
        variables: [
          Variable<String>(playlistId)
        ],
        readsFrom: {
          this.playlistViews,
          this.clocks,
        }).map((QueryRow row) => PlaylistState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          status:
              PlaylistViews.$converterstatus.fromSql(row.read<int>('status')),
          lamportClock: Clocks.$converterbarrier
              .fromSql(row.read<String>('lamportClock')),
          title: row.read<String>('title'),
          visibility: row.read<String>('visibility'),
          editLicense: row.read<String>('editLicense'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Selectable<GetTrackViewsForPlaylistResult> getTrackViewsForPlaylist(
      String playlistId) {
    return customSelect(
        'SELECT tv.*, c.barrier AS barrier FROM track_views AS tv INNER JOIN clocks AS c ON c.id =(tv.playlist_id || \':\' || tv.track_id)WHERE tv.playlist_id = ?1',
        variables: [
          Variable<String>(playlistId)
        ],
        readsFrom: {
          this.clocks,
          this.trackViews,
        }).map((QueryRow row) => GetTrackViewsForPlaylistResult(
          trackId: row.read<String>('track_id'),
          playlistId: row.read<String>('playlist_id'),
          title: row.read<String>('title'),
          artist: row.read<String>('artist'),
          durationMs: TrackViews.$converterdurationMs
              .fromSql(row.read<String>('duration_ms')),
          positionMs: TrackViews.$converterpositionMs
              .fromSql(row.read<String>('position_ms')),
          isDeleted: row.read<bool>('is_deleted'),
          isArchived: row.read<bool>('is_archived'),
          isOver:
              TrackViews.$converterisOver.fromSql(row.read<String>('is_over')),
          restoreSequence: TrackViews.$converterrestoreSequence
              .fromSql(row.read<String>('restore_sequence')),
          fractionalKey: row.read<String>('fractional_key'),
          barrier:
              Clocks.$converterbarrier.fromSql(row.read<String>('barrier')),
        ));
  }

  Future<int> clearPlaylistViews() {
    return customUpdate(
      'DELETE FROM playlist_views',
      variables: [],
      updates: {this.playlistViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> clearTrackViews() {
    return customUpdate(
      'DELETE FROM track_views',
      variables: [],
      updates: {this.trackViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> copyCanonicalPlaylistsToViews() {
    return customInsert(
      'INSERT INTO playlist_views (aggregate_id, is_deleted, status, title, visibility, edit_license, is_loading, capabilities) SELECT aggregate_id, is_deleted, status, title, visibility, edit_license, is_loading, capabilities FROM playlists',
      variables: [],
      updates: {this.playlistViews},
    );
  }

  Future<int> copyCanonicalTracksToViews() {
    return customInsert(
      'INSERT INTO track_views (track_id, playlist_id, title, artist, duration_ms, position_ms, is_deleted, is_archived, is_over, restore_sequence, fractional_key) SELECT track_id, playlist_id, title, artist, duration_ms, position_ms, is_deleted, is_archived, is_over, restore_sequence, fractional_key FROM tracks',
      variables: [],
      updates: {this.trackViews},
    );
  }

  Future<int> upsertPlaylistView(
      String aggregateId,
      bool isDeleted,
      PlaylistLifeCycleState status,
      String title,
      String visibility,
      String editLicense,
      bool isLoading) {
    return customInsert(
      'INSERT INTO playlist_views (aggregate_id, is_deleted, status, title, visibility, edit_license, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7) ON CONFLICT (aggregate_id) DO UPDATE SET is_deleted = excluded.is_deleted, status = excluded.status, title = excluded.title, visibility = excluded.visibility, edit_license = excluded.edit_license, is_loading = excluded.is_loading',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<int>(PlaylistViews.$converterstatus.toSql(status)),
        Variable<String>(title),
        Variable<String>(visibility),
        Variable<String>(editLicense),
        Variable<bool>(isLoading)
      ],
      updates: {this.playlistViews},
    );
  }

  Future<int> deleteTrackViewsForPlaylist(String playlistId) {
    return customUpdate(
      'DELETE FROM track_views WHERE playlist_id = ?1',
      variables: [Variable<String>(playlistId)],
      updates: {this.trackViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> insertTrackView(
      String trackId,
      String playlistId,
      String title,
      String artist,
      Int64 durationMs,
      Int64 positionMs,
      bool isDeleted,
      bool isArchived,
      Int64 isOver,
      Int64 restoreSequence,
      String fractionalKey) {
    return customInsert(
      'INSERT INTO track_views (track_id, playlist_id, title, artist, duration_ms, position_ms, is_deleted, is_archived, is_over, restore_sequence, fractional_key) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11)',
      variables: [
        Variable<String>(trackId),
        Variable<String>(playlistId),
        Variable<String>(title),
        Variable<String>(artist),
        Variable<String>(TrackViews.$converterdurationMs.toSql(durationMs)),
        Variable<String>(TrackViews.$converterpositionMs.toSql(positionMs)),
        Variable<bool>(isDeleted),
        Variable<bool>(isArchived),
        Variable<String>(TrackViews.$converterisOver.toSql(isOver)),
        Variable<String>(
            TrackViews.$converterrestoreSequence.toSql(restoreSequence)),
        Variable<String>(fractionalKey)
      ],
      updates: {this.trackViews},
    );
  }

  Selectable<String> getSessionMetadata(String key) {
    return customSelect('SELECT value FROM session_metadata WHERE "key" = ?1',
        variables: [
          Variable<String>(key)
        ],
        readsFrom: {
          this.sessionMetadata,
        }).map((QueryRow row) => row.read<String>('value'));
  }

  Future<int> setSessionMetadata(String key, String value) {
    return customInsert(
      'INSERT INTO session_metadata ("key", value) VALUES (?1, ?2) ON CONFLICT ("key") DO UPDATE SET value = excluded.value',
      variables: [Variable<String>(key), Variable<String>(value)],
      updates: {this.sessionMetadata},
    );
  }

  Future<int> updatePlaylistCapabilities(
      LocalCapabilities capabilities, String aggregateId) {
    return customUpdate(
      'UPDATE playlists SET capabilities = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<String>(Playlists.$convertercapabilities.toSql(capabilities)),
        Variable<String>(aggregateId)
      ],
      updates: {this.playlists},
      updateKind: UpdateKind.update,
    );
  }

  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        clocks,
        outboxQueue,
        sessionMetadata,
        playlists,
        tracks,
        idxTracksPlaylist,
        playlistViews,
        trackViews,
        userProfiles,
        hydrationQueue,
        idxHydrationQueuePending,
        songs
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('playlists',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('tracks', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('playlist_views',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('track_views', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $ClocksCreateCompanionBuilder = ClocksCompanion Function({
  required String id,
  required ({String clientId, Int64 clock}) barrier,
  Value<int> rowid,
});
typedef $ClocksUpdateCompanionBuilder = ClocksCompanion Function({
  Value<String> id,
  Value<({String clientId, Int64 clock})> barrier,
  Value<int> rowid,
});

class $ClocksFilterComposer extends Composer<_$AppDatabase, Clocks> {
  $ClocksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<({String clientId, Int64 clock}),
          ({String clientId, Int64 clock}), String>
      get barrier => $composableBuilder(
          column: $table.barrier,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $ClocksOrderingComposer extends Composer<_$AppDatabase, Clocks> {
  $ClocksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get barrier => $composableBuilder(
      column: $table.barrier, builder: (column) => ColumnOrderings(column));
}

class $ClocksAnnotationComposer extends Composer<_$AppDatabase, Clocks> {
  $ClocksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<({String clientId, Int64 clock}), String>
      get barrier => $composableBuilder(
          column: $table.barrier, builder: (column) => column);
}

class $ClocksTableManager extends RootTableManager<
    _$AppDatabase,
    Clocks,
    Clock,
    $ClocksFilterComposer,
    $ClocksOrderingComposer,
    $ClocksAnnotationComposer,
    $ClocksCreateCompanionBuilder,
    $ClocksUpdateCompanionBuilder,
    (Clock, BaseReferences<_$AppDatabase, Clocks, Clock>),
    Clock,
    PrefetchHooks Function()> {
  $ClocksTableManager(_$AppDatabase db, Clocks table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ClocksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ClocksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ClocksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<({String clientId, Int64 clock})> barrier =
                const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ClocksCompanion(
            id: id,
            barrier: barrier,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required ({String clientId, Int64 clock}) barrier,
            Value<int> rowid = const Value.absent(),
          }) =>
              ClocksCompanion.insert(
            id: id,
            barrier: barrier,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Clocks, Clock>(table),
                    BaseReferences<_$AppDatabase, Clocks, Clock>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $ClocksProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Clocks,
    Clock,
    $ClocksFilterComposer,
    $ClocksOrderingComposer,
    $ClocksAnnotationComposer,
    $ClocksCreateCompanionBuilder,
    $ClocksUpdateCompanionBuilder,
    (Clock, BaseReferences<_$AppDatabase, Clocks, Clock>),
    Clock,
    PrefetchHooks Function()>;
typedef $OutboxQueueCreateCompanionBuilder = OutboxQueueCompanion Function({
  Value<int> queueSequence,
  required String id,
  required String commandType,
  required Uint8List payloadBytes,
  required String headers,
});
typedef $OutboxQueueUpdateCompanionBuilder = OutboxQueueCompanion Function({
  Value<int> queueSequence,
  Value<String> id,
  Value<String> commandType,
  Value<Uint8List> payloadBytes,
  Value<String> headers,
});

class $OutboxQueueFilterComposer extends Composer<_$AppDatabase, OutboxQueue> {
  $OutboxQueueFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get queueSequence => $composableBuilder(
      column: $table.queueSequence, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get commandType => $composableBuilder(
      column: $table.commandType, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get payloadBytes => $composableBuilder(
      column: $table.payloadBytes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get headers => $composableBuilder(
      column: $table.headers, builder: (column) => ColumnFilters(column));
}

class $OutboxQueueOrderingComposer
    extends Composer<_$AppDatabase, OutboxQueue> {
  $OutboxQueueOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get queueSequence => $composableBuilder(
      column: $table.queueSequence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get commandType => $composableBuilder(
      column: $table.commandType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get payloadBytes => $composableBuilder(
      column: $table.payloadBytes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get headers => $composableBuilder(
      column: $table.headers, builder: (column) => ColumnOrderings(column));
}

class $OutboxQueueAnnotationComposer
    extends Composer<_$AppDatabase, OutboxQueue> {
  $OutboxQueueAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get queueSequence => $composableBuilder(
      column: $table.queueSequence, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get commandType => $composableBuilder(
      column: $table.commandType, builder: (column) => column);

  GeneratedColumn<Uint8List> get payloadBytes => $composableBuilder(
      column: $table.payloadBytes, builder: (column) => column);

  GeneratedColumn<String> get headers =>
      $composableBuilder(column: $table.headers, builder: (column) => column);
}

class $OutboxQueueTableManager extends RootTableManager<
    _$AppDatabase,
    OutboxQueue,
    OutboxQueueData,
    $OutboxQueueFilterComposer,
    $OutboxQueueOrderingComposer,
    $OutboxQueueAnnotationComposer,
    $OutboxQueueCreateCompanionBuilder,
    $OutboxQueueUpdateCompanionBuilder,
    (
      OutboxQueueData,
      BaseReferences<_$AppDatabase, OutboxQueue, OutboxQueueData>
    ),
    OutboxQueueData,
    PrefetchHooks Function()> {
  $OutboxQueueTableManager(_$AppDatabase db, OutboxQueue table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $OutboxQueueFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $OutboxQueueOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $OutboxQueueAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> queueSequence = const Value.absent(),
            Value<String> id = const Value.absent(),
            Value<String> commandType = const Value.absent(),
            Value<Uint8List> payloadBytes = const Value.absent(),
            Value<String> headers = const Value.absent(),
          }) =>
              OutboxQueueCompanion(
            queueSequence: queueSequence,
            id: id,
            commandType: commandType,
            payloadBytes: payloadBytes,
            headers: headers,
          ),
          createCompanionCallback: ({
            Value<int> queueSequence = const Value.absent(),
            required String id,
            required String commandType,
            required Uint8List payloadBytes,
            required String headers,
          }) =>
              OutboxQueueCompanion.insert(
            queueSequence: queueSequence,
            id: id,
            commandType: commandType,
            payloadBytes: payloadBytes,
            headers: headers,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<OutboxQueue, OutboxQueueData>(table),
                    BaseReferences<_$AppDatabase, OutboxQueue, OutboxQueueData>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $OutboxQueueProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    OutboxQueue,
    OutboxQueueData,
    $OutboxQueueFilterComposer,
    $OutboxQueueOrderingComposer,
    $OutboxQueueAnnotationComposer,
    $OutboxQueueCreateCompanionBuilder,
    $OutboxQueueUpdateCompanionBuilder,
    (
      OutboxQueueData,
      BaseReferences<_$AppDatabase, OutboxQueue, OutboxQueueData>
    ),
    OutboxQueueData,
    PrefetchHooks Function()>;
typedef $SessionMetadataCreateCompanionBuilder = SessionMetadataCompanion
    Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $SessionMetadataUpdateCompanionBuilder = SessionMetadataCompanion
    Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $SessionMetadataFilterComposer
    extends Composer<_$AppDatabase, SessionMetadata> {
  $SessionMetadataFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $SessionMetadataOrderingComposer
    extends Composer<_$AppDatabase, SessionMetadata> {
  $SessionMetadataOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $SessionMetadataAnnotationComposer
    extends Composer<_$AppDatabase, SessionMetadata> {
  $SessionMetadataAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $SessionMetadataTableManager extends RootTableManager<
    _$AppDatabase,
    SessionMetadata,
    SessionMetadataData,
    $SessionMetadataFilterComposer,
    $SessionMetadataOrderingComposer,
    $SessionMetadataAnnotationComposer,
    $SessionMetadataCreateCompanionBuilder,
    $SessionMetadataUpdateCompanionBuilder,
    (
      SessionMetadataData,
      BaseReferences<_$AppDatabase, SessionMetadata, SessionMetadataData>
    ),
    SessionMetadataData,
    PrefetchHooks Function()> {
  $SessionMetadataTableManager(_$AppDatabase db, SessionMetadata table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SessionMetadataFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SessionMetadataOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SessionMetadataAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionMetadataCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SessionMetadataCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<SessionMetadata, SessionMetadataData>(table),
                    BaseReferences<_$AppDatabase, SessionMetadata,
                        SessionMetadataData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $SessionMetadataProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    SessionMetadata,
    SessionMetadataData,
    $SessionMetadataFilterComposer,
    $SessionMetadataOrderingComposer,
    $SessionMetadataAnnotationComposer,
    $SessionMetadataCreateCompanionBuilder,
    $SessionMetadataUpdateCompanionBuilder,
    (
      SessionMetadataData,
      BaseReferences<_$AppDatabase, SessionMetadata, SessionMetadataData>
    ),
    SessionMetadataData,
    PrefetchHooks Function()>;
typedef $PlaylistsCreateCompanionBuilder = PlaylistsCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  required PlaylistLifeCycleState status,
  required String title,
  Value<String> visibility,
  Value<String> editLicense,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $PlaylistsUpdateCompanionBuilder = PlaylistsCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<PlaylistLifeCycleState> status,
  Value<String> title,
  Value<String> visibility,
  Value<String> editLicense,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

final class $PlaylistsReferences
    extends BaseReferences<_$AppDatabase, Playlists, Playlist> {
  $PlaylistsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<Tracks, List<TrackData>> _tracksRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.tracks,
          aliasName: 'playlists__aggregate_id__tracks__playlist_id');

  $TracksProcessedTableManager get tracksRefs {
    final manager = $TracksTableManager($_db, $_db.tracks).filter((f) => f
        .playlistId.aggregateId
        .sqlEquals($_itemColumn<String>('aggregate_id')!));

    final cache = $_typedResult.readTableOrNull(_tracksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $PlaylistsFilterComposer extends Composer<_$AppDatabase, Playlists> {
  $PlaylistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PlaylistLifeCycleState, PlaylistLifeCycleState,
          int>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  Expression<bool> tracksRefs(
      Expression<bool> Function($TracksFilterComposer f) f) {
    final $TracksFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.tracks,
        getReferencedColumn: (t) => t.playlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $TracksFilterComposer(
              $db: $db,
              $table: $db.tracks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PlaylistsOrderingComposer extends Composer<_$AppDatabase, Playlists> {
  $PlaylistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $PlaylistsAnnotationComposer extends Composer<_$AppDatabase, Playlists> {
  $PlaylistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlaylistLifeCycleState, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => column);

  GeneratedColumn<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);

  Expression<T> tracksRefs<T extends Object>(
      Expression<T> Function($TracksAnnotationComposer a) f) {
    final $TracksAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.tracks,
        getReferencedColumn: (t) => t.playlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $TracksAnnotationComposer(
              $db: $db,
              $table: $db.tracks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PlaylistsTableManager extends RootTableManager<
    _$AppDatabase,
    Playlists,
    Playlist,
    $PlaylistsFilterComposer,
    $PlaylistsOrderingComposer,
    $PlaylistsAnnotationComposer,
    $PlaylistsCreateCompanionBuilder,
    $PlaylistsUpdateCompanionBuilder,
    (Playlist, $PlaylistsReferences),
    Playlist,
    PrefetchHooks Function({bool tracksRefs})> {
  $PlaylistsTableManager(_$AppDatabase db, Playlists table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaylistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaylistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaylistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<PlaylistLifeCycleState> status = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> visibility = const Value.absent(),
            Value<String> editLicense = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaylistsCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            title: title,
            visibility: visibility,
            editLicense: editLicense,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            required PlaylistLifeCycleState status,
            required String title,
            Value<String> visibility = const Value.absent(),
            Value<String> editLicense = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaylistsCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            title: title,
            visibility: visibility,
            editLicense: editLicense,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Playlists, Playlist>(table),
                    $PlaylistsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({tracksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tracksRefs) db.tracks],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tracksRefs)
                    await $_getPrefetchedData<Playlist, Playlists, TrackData>(
                        currentTable: table,
                        referencedTable:
                            $PlaylistsReferences._tracksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $PlaylistsReferences(db, table, p0).tracksRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.playlistId == item.aggregateId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $PlaylistsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Playlists,
    Playlist,
    $PlaylistsFilterComposer,
    $PlaylistsOrderingComposer,
    $PlaylistsAnnotationComposer,
    $PlaylistsCreateCompanionBuilder,
    $PlaylistsUpdateCompanionBuilder,
    (Playlist, $PlaylistsReferences),
    Playlist,
    PrefetchHooks Function({bool tracksRefs})>;
typedef $TracksCreateCompanionBuilder = TracksCompanion Function({
  required String trackId,
  required String playlistId,
  required String title,
  required String artist,
  required Int64 durationMs,
  required Int64 positionMs,
  required bool isDeleted,
  required bool isArchived,
  required Int64 isOver,
  required Int64 restoreSequence,
  required String fractionalKey,
  Value<int> rowid,
});
typedef $TracksUpdateCompanionBuilder = TracksCompanion Function({
  Value<String> trackId,
  Value<String> playlistId,
  Value<String> title,
  Value<String> artist,
  Value<Int64> durationMs,
  Value<Int64> positionMs,
  Value<bool> isDeleted,
  Value<bool> isArchived,
  Value<Int64> isOver,
  Value<Int64> restoreSequence,
  Value<String> fractionalKey,
  Value<int> rowid,
});

final class $TracksReferences
    extends BaseReferences<_$AppDatabase, Tracks, TrackData> {
  $TracksReferences(super.$_db, super.$_table, super.$_typedResult);

  static Playlists _playlistIdTable(_$AppDatabase db) =>
      db.playlists.createAlias('tracks__playlist_id__playlists__aggregate_id');

  $PlaylistsProcessedTableManager get playlistId {
    final $_column = $_itemColumn<String>('playlist_id')!;

    final manager = $PlaylistsTableManager($_db, $_db.playlists)
        .filter((f) => f.aggregateId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $TracksFilterComposer extends Composer<_$AppDatabase, Tracks> {
  $TracksFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
      column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get durationMs =>
      $composableBuilder(
          column: $table.durationMs,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get positionMs =>
      $composableBuilder(
          column: $table.positionMs,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get isOver =>
      $composableBuilder(
          column: $table.isOver,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get restoreSequence =>
      $composableBuilder(
          column: $table.restoreSequence,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => ColumnFilters(column));

  $PlaylistsFilterComposer get playlistId {
    final $PlaylistsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlists,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistsFilterComposer(
              $db: $db,
              $table: $db.playlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TracksOrderingComposer extends Composer<_$AppDatabase, Tracks> {
  $TracksOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
      column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get isOver => $composableBuilder(
      column: $table.isOver, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get restoreSequence => $composableBuilder(
      column: $table.restoreSequence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey,
      builder: (column) => ColumnOrderings(column));

  $PlaylistsOrderingComposer get playlistId {
    final $PlaylistsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlists,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistsOrderingComposer(
              $db: $db,
              $table: $db.playlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TracksAnnotationComposer extends Composer<_$AppDatabase, Tracks> {
  $TracksAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get durationMs =>
      $composableBuilder(
          column: $table.durationMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get positionMs =>
      $composableBuilder(
          column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get isOver =>
      $composableBuilder(column: $table.isOver, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get restoreSequence =>
      $composableBuilder(
          column: $table.restoreSequence, builder: (column) => column);

  GeneratedColumn<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => column);

  $PlaylistsAnnotationComposer get playlistId {
    final $PlaylistsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlists,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistsAnnotationComposer(
              $db: $db,
              $table: $db.playlists,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TracksTableManager extends RootTableManager<
    _$AppDatabase,
    Tracks,
    TrackData,
    $TracksFilterComposer,
    $TracksOrderingComposer,
    $TracksAnnotationComposer,
    $TracksCreateCompanionBuilder,
    $TracksUpdateCompanionBuilder,
    (TrackData, $TracksReferences),
    TrackData,
    PrefetchHooks Function({bool playlistId})> {
  $TracksTableManager(_$AppDatabase db, Tracks table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TracksFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TracksOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TracksAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> playlistId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> artist = const Value.absent(),
            Value<Int64> durationMs = const Value.absent(),
            Value<Int64> positionMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<Int64> isOver = const Value.absent(),
            Value<Int64> restoreSequence = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TracksCompanion(
            trackId: trackId,
            playlistId: playlistId,
            title: title,
            artist: artist,
            durationMs: durationMs,
            positionMs: positionMs,
            isDeleted: isDeleted,
            isArchived: isArchived,
            isOver: isOver,
            restoreSequence: restoreSequence,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String trackId,
            required String playlistId,
            required String title,
            required String artist,
            required Int64 durationMs,
            required Int64 positionMs,
            required bool isDeleted,
            required bool isArchived,
            required Int64 isOver,
            required Int64 restoreSequence,
            required String fractionalKey,
            Value<int> rowid = const Value.absent(),
          }) =>
              TracksCompanion.insert(
            trackId: trackId,
            playlistId: playlistId,
            title: title,
            artist: artist,
            durationMs: durationMs,
            positionMs: positionMs,
            isDeleted: isDeleted,
            isArchived: isArchived,
            isOver: isOver,
            restoreSequence: restoreSequence,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Tracks, TrackData>(table),
                    $TracksReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({playlistId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (playlistId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.playlistId,
                    referencedTable: $TracksReferences._playlistIdTable(db),
                    referencedColumn:
                        $TracksReferences._playlistIdTable(db).aggregateId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $TracksProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Tracks,
    TrackData,
    $TracksFilterComposer,
    $TracksOrderingComposer,
    $TracksAnnotationComposer,
    $TracksCreateCompanionBuilder,
    $TracksUpdateCompanionBuilder,
    (TrackData, $TracksReferences),
    TrackData,
    PrefetchHooks Function({bool playlistId})>;
typedef $PlaylistViewsCreateCompanionBuilder = PlaylistViewsCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  required PlaylistLifeCycleState status,
  required String title,
  Value<String> visibility,
  Value<String> editLicense,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $PlaylistViewsUpdateCompanionBuilder = PlaylistViewsCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<PlaylistLifeCycleState> status,
  Value<String> title,
  Value<String> visibility,
  Value<String> editLicense,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

final class $PlaylistViewsReferences
    extends BaseReferences<_$AppDatabase, PlaylistViews, PlaylistView> {
  $PlaylistViewsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<TrackViews, List<TrackView>> _trackViewsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.trackViews,
          aliasName: 'playlist_views__aggregate_id__track_views__playlist_id');

  $TrackViewsProcessedTableManager get trackViewsRefs {
    final manager = $TrackViewsTableManager($_db, $_db.trackViews).filter((f) =>
        f.playlistId.aggregateId
            .sqlEquals($_itemColumn<String>('aggregate_id')!));

    final cache = $_typedResult.readTableOrNull(_trackViewsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $PlaylistViewsFilterComposer
    extends Composer<_$AppDatabase, PlaylistViews> {
  $PlaylistViewsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PlaylistLifeCycleState, PlaylistLifeCycleState,
          int>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  Expression<bool> trackViewsRefs(
      Expression<bool> Function($TrackViewsFilterComposer f) f) {
    final $TrackViewsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.trackViews,
        getReferencedColumn: (t) => t.playlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $TrackViewsFilterComposer(
              $db: $db,
              $table: $db.trackViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PlaylistViewsOrderingComposer
    extends Composer<_$AppDatabase, PlaylistViews> {
  $PlaylistViewsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $PlaylistViewsAnnotationComposer
    extends Composer<_$AppDatabase, PlaylistViews> {
  $PlaylistViewsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get aggregateId => $composableBuilder(
      column: $table.aggregateId, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PlaylistLifeCycleState, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get visibility => $composableBuilder(
      column: $table.visibility, builder: (column) => column);

  GeneratedColumn<String> get editLicense => $composableBuilder(
      column: $table.editLicense, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);

  Expression<T> trackViewsRefs<T extends Object>(
      Expression<T> Function($TrackViewsAnnotationComposer a) f) {
    final $TrackViewsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.trackViews,
        getReferencedColumn: (t) => t.playlistId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $TrackViewsAnnotationComposer(
              $db: $db,
              $table: $db.trackViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $PlaylistViewsTableManager extends RootTableManager<
    _$AppDatabase,
    PlaylistViews,
    PlaylistView,
    $PlaylistViewsFilterComposer,
    $PlaylistViewsOrderingComposer,
    $PlaylistViewsAnnotationComposer,
    $PlaylistViewsCreateCompanionBuilder,
    $PlaylistViewsUpdateCompanionBuilder,
    (PlaylistView, $PlaylistViewsReferences),
    PlaylistView,
    PrefetchHooks Function({bool trackViewsRefs})> {
  $PlaylistViewsTableManager(_$AppDatabase db, PlaylistViews table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $PlaylistViewsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $PlaylistViewsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $PlaylistViewsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<PlaylistLifeCycleState> status = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> visibility = const Value.absent(),
            Value<String> editLicense = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaylistViewsCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            title: title,
            visibility: visibility,
            editLicense: editLicense,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            required PlaylistLifeCycleState status,
            required String title,
            Value<String> visibility = const Value.absent(),
            Value<String> editLicense = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PlaylistViewsCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            title: title,
            visibility: visibility,
            editLicense: editLicense,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<PlaylistViews, PlaylistView>(table),
                    $PlaylistViewsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({trackViewsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (trackViewsRefs) db.trackViews],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (trackViewsRefs)
                    await $_getPrefetchedData<PlaylistView, PlaylistViews,
                            TrackView>(
                        currentTable: table,
                        referencedTable:
                            $PlaylistViewsReferences._trackViewsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $PlaylistViewsReferences(db, table, p0)
                                .trackViewsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.playlistId == item.aggregateId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $PlaylistViewsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    PlaylistViews,
    PlaylistView,
    $PlaylistViewsFilterComposer,
    $PlaylistViewsOrderingComposer,
    $PlaylistViewsAnnotationComposer,
    $PlaylistViewsCreateCompanionBuilder,
    $PlaylistViewsUpdateCompanionBuilder,
    (PlaylistView, $PlaylistViewsReferences),
    PlaylistView,
    PrefetchHooks Function({bool trackViewsRefs})>;
typedef $TrackViewsCreateCompanionBuilder = TrackViewsCompanion Function({
  required String trackId,
  required String playlistId,
  required String title,
  required String artist,
  required Int64 durationMs,
  required Int64 positionMs,
  required bool isDeleted,
  required bool isArchived,
  required Int64 isOver,
  required Int64 restoreSequence,
  required String fractionalKey,
  Value<int> rowid,
});
typedef $TrackViewsUpdateCompanionBuilder = TrackViewsCompanion Function({
  Value<String> trackId,
  Value<String> playlistId,
  Value<String> title,
  Value<String> artist,
  Value<Int64> durationMs,
  Value<Int64> positionMs,
  Value<bool> isDeleted,
  Value<bool> isArchived,
  Value<Int64> isOver,
  Value<Int64> restoreSequence,
  Value<String> fractionalKey,
  Value<int> rowid,
});

final class $TrackViewsReferences
    extends BaseReferences<_$AppDatabase, TrackViews, TrackView> {
  $TrackViewsReferences(super.$_db, super.$_table, super.$_typedResult);

  static PlaylistViews _playlistIdTable(_$AppDatabase db) => db.playlistViews
      .createAlias('track_views__playlist_id__playlist_views__aggregate_id');

  $PlaylistViewsProcessedTableManager get playlistId {
    final $_column = $_itemColumn<String>('playlist_id')!;

    final manager = $PlaylistViewsTableManager($_db, $_db.playlistViews)
        .filter((f) => f.aggregateId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playlistIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $TrackViewsFilterComposer extends Composer<_$AppDatabase, TrackViews> {
  $TrackViewsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get trackId => $composableBuilder(
      column: $table.trackId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get durationMs =>
      $composableBuilder(
          column: $table.durationMs,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get positionMs =>
      $composableBuilder(
          column: $table.positionMs,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get isOver =>
      $composableBuilder(
          column: $table.isOver,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get restoreSequence =>
      $composableBuilder(
          column: $table.restoreSequence,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => ColumnFilters(column));

  $PlaylistViewsFilterComposer get playlistId {
    final $PlaylistViewsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlistViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistViewsFilterComposer(
              $db: $db,
              $table: $db.playlistViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TrackViewsOrderingComposer extends Composer<_$AppDatabase, TrackViews> {
  $TrackViewsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get trackId => $composableBuilder(
      column: $table.trackId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get isOver => $composableBuilder(
      column: $table.isOver, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get restoreSequence => $composableBuilder(
      column: $table.restoreSequence,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey,
      builder: (column) => ColumnOrderings(column));

  $PlaylistViewsOrderingComposer get playlistId {
    final $PlaylistViewsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlistViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistViewsOrderingComposer(
              $db: $db,
              $table: $db.playlistViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TrackViewsAnnotationComposer
    extends Composer<_$AppDatabase, TrackViews> {
  $TrackViewsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get trackId =>
      $composableBuilder(column: $table.trackId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get durationMs =>
      $composableBuilder(
          column: $table.durationMs, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get positionMs =>
      $composableBuilder(
          column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get isOver =>
      $composableBuilder(column: $table.isOver, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get restoreSequence =>
      $composableBuilder(
          column: $table.restoreSequence, builder: (column) => column);

  GeneratedColumn<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => column);

  $PlaylistViewsAnnotationComposer get playlistId {
    final $PlaylistViewsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playlistId,
        referencedTable: $db.playlistViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $PlaylistViewsAnnotationComposer(
              $db: $db,
              $table: $db.playlistViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $TrackViewsTableManager extends RootTableManager<
    _$AppDatabase,
    TrackViews,
    TrackView,
    $TrackViewsFilterComposer,
    $TrackViewsOrderingComposer,
    $TrackViewsAnnotationComposer,
    $TrackViewsCreateCompanionBuilder,
    $TrackViewsUpdateCompanionBuilder,
    (TrackView, $TrackViewsReferences),
    TrackView,
    PrefetchHooks Function({bool playlistId})> {
  $TrackViewsTableManager(_$AppDatabase db, TrackViews table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $TrackViewsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $TrackViewsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $TrackViewsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> trackId = const Value.absent(),
            Value<String> playlistId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> artist = const Value.absent(),
            Value<Int64> durationMs = const Value.absent(),
            Value<Int64> positionMs = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<Int64> isOver = const Value.absent(),
            Value<Int64> restoreSequence = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TrackViewsCompanion(
            trackId: trackId,
            playlistId: playlistId,
            title: title,
            artist: artist,
            durationMs: durationMs,
            positionMs: positionMs,
            isDeleted: isDeleted,
            isArchived: isArchived,
            isOver: isOver,
            restoreSequence: restoreSequence,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String trackId,
            required String playlistId,
            required String title,
            required String artist,
            required Int64 durationMs,
            required Int64 positionMs,
            required bool isDeleted,
            required bool isArchived,
            required Int64 isOver,
            required Int64 restoreSequence,
            required String fractionalKey,
            Value<int> rowid = const Value.absent(),
          }) =>
              TrackViewsCompanion.insert(
            trackId: trackId,
            playlistId: playlistId,
            title: title,
            artist: artist,
            durationMs: durationMs,
            positionMs: positionMs,
            isDeleted: isDeleted,
            isArchived: isArchived,
            isOver: isOver,
            restoreSequence: restoreSequence,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<TrackViews, TrackView>(table),
                    $TrackViewsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({playlistId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (playlistId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.playlistId,
                    referencedTable: $TrackViewsReferences._playlistIdTable(db),
                    referencedColumn:
                        $TrackViewsReferences._playlistIdTable(db).aggregateId,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $TrackViewsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    TrackViews,
    TrackView,
    $TrackViewsFilterComposer,
    $TrackViewsOrderingComposer,
    $TrackViewsAnnotationComposer,
    $TrackViewsCreateCompanionBuilder,
    $TrackViewsUpdateCompanionBuilder,
    (TrackView, $TrackViewsReferences),
    TrackView,
    PrefetchHooks Function({bool playlistId})>;
typedef $UserProfilesCreateCompanionBuilder = UserProfilesCompanion Function({
  required String id,
  required String handle,
  required int createdAt,
  Value<int?> followersCount,
  Value<int?> followingCount,
  Value<bool?> isPremium,
  Value<String?> preferencesJson,
  Value<Uint8List?> profilePhoto,
  Value<int> rowid,
});
typedef $UserProfilesUpdateCompanionBuilder = UserProfilesCompanion Function({
  Value<String> id,
  Value<String> handle,
  Value<int> createdAt,
  Value<int?> followersCount,
  Value<int?> followingCount,
  Value<bool?> isPremium,
  Value<String?> preferencesJson,
  Value<Uint8List?> profilePhoto,
  Value<int> rowid,
});

class $UserProfilesFilterComposer
    extends Composer<_$AppDatabase, UserProfiles> {
  $UserProfilesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get handle => $composableBuilder(
      column: $table.handle, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get followersCount => $composableBuilder(
      column: $table.followersCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get followingCount => $composableBuilder(
      column: $table.followingCount,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPremium => $composableBuilder(
      column: $table.isPremium, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get preferencesJson => $composableBuilder(
      column: $table.preferencesJson,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get profilePhoto => $composableBuilder(
      column: $table.profilePhoto, builder: (column) => ColumnFilters(column));
}

class $UserProfilesOrderingComposer
    extends Composer<_$AppDatabase, UserProfiles> {
  $UserProfilesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get handle => $composableBuilder(
      column: $table.handle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get followersCount => $composableBuilder(
      column: $table.followersCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get followingCount => $composableBuilder(
      column: $table.followingCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPremium => $composableBuilder(
      column: $table.isPremium, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get preferencesJson => $composableBuilder(
      column: $table.preferencesJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get profilePhoto => $composableBuilder(
      column: $table.profilePhoto,
      builder: (column) => ColumnOrderings(column));
}

class $UserProfilesAnnotationComposer
    extends Composer<_$AppDatabase, UserProfiles> {
  $UserProfilesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get handle =>
      $composableBuilder(column: $table.handle, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get followersCount => $composableBuilder(
      column: $table.followersCount, builder: (column) => column);

  GeneratedColumn<int> get followingCount => $composableBuilder(
      column: $table.followingCount, builder: (column) => column);

  GeneratedColumn<bool> get isPremium =>
      $composableBuilder(column: $table.isPremium, builder: (column) => column);

  GeneratedColumn<String> get preferencesJson => $composableBuilder(
      column: $table.preferencesJson, builder: (column) => column);

  GeneratedColumn<Uint8List> get profilePhoto => $composableBuilder(
      column: $table.profilePhoto, builder: (column) => column);
}

class $UserProfilesTableManager extends RootTableManager<
    _$AppDatabase,
    UserProfiles,
    UserProfile,
    $UserProfilesFilterComposer,
    $UserProfilesOrderingComposer,
    $UserProfilesAnnotationComposer,
    $UserProfilesCreateCompanionBuilder,
    $UserProfilesUpdateCompanionBuilder,
    (UserProfile, BaseReferences<_$AppDatabase, UserProfiles, UserProfile>),
    UserProfile,
    PrefetchHooks Function()> {
  $UserProfilesTableManager(_$AppDatabase db, UserProfiles table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UserProfilesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UserProfilesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UserProfilesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> handle = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> followersCount = const Value.absent(),
            Value<int?> followingCount = const Value.absent(),
            Value<bool?> isPremium = const Value.absent(),
            Value<String?> preferencesJson = const Value.absent(),
            Value<Uint8List?> profilePhoto = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion(
            id: id,
            handle: handle,
            createdAt: createdAt,
            followersCount: followersCount,
            followingCount: followingCount,
            isPremium: isPremium,
            preferencesJson: preferencesJson,
            profilePhoto: profilePhoto,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String handle,
            required int createdAt,
            Value<int?> followersCount = const Value.absent(),
            Value<int?> followingCount = const Value.absent(),
            Value<bool?> isPremium = const Value.absent(),
            Value<String?> preferencesJson = const Value.absent(),
            Value<Uint8List?> profilePhoto = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserProfilesCompanion.insert(
            id: id,
            handle: handle,
            createdAt: createdAt,
            followersCount: followersCount,
            followingCount: followingCount,
            isPremium: isPremium,
            preferencesJson: preferencesJson,
            profilePhoto: profilePhoto,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<UserProfiles, UserProfile>(table),
                    BaseReferences<_$AppDatabase, UserProfiles, UserProfile>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $UserProfilesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    UserProfiles,
    UserProfile,
    $UserProfilesFilterComposer,
    $UserProfilesOrderingComposer,
    $UserProfilesAnnotationComposer,
    $UserProfilesCreateCompanionBuilder,
    $UserProfilesUpdateCompanionBuilder,
    (UserProfile, BaseReferences<_$AppDatabase, UserProfiles, UserProfile>),
    UserProfile,
    PrefetchHooks Function()>;
typedef $HydrationQueueCreateCompanionBuilder = HydrationQueueCompanion
    Function({
  Value<int> id,
  required String targetTable,
  required String recordId,
  required String fieldName,
  Value<PayloadWeight> weight,
  Value<HydrationMode> mode,
  Value<HydrationStatus> status,
  Value<String?> remoteUrl,
  Value<int> createdAt,
  Value<int> retryCount,
  Value<int?> nextRetryAt,
  Value<String?> lastError,
});
typedef $HydrationQueueUpdateCompanionBuilder = HydrationQueueCompanion
    Function({
  Value<int> id,
  Value<String> targetTable,
  Value<String> recordId,
  Value<String> fieldName,
  Value<PayloadWeight> weight,
  Value<HydrationMode> mode,
  Value<HydrationStatus> status,
  Value<String?> remoteUrl,
  Value<int> createdAt,
  Value<int> retryCount,
  Value<int?> nextRetryAt,
  Value<String?> lastError,
});

class $HydrationQueueFilterComposer
    extends Composer<_$AppDatabase, HydrationQueue> {
  $HydrationQueueFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fieldName => $composableBuilder(
      column: $table.fieldName, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<PayloadWeight, PayloadWeight, int>
      get weight => $composableBuilder(
          column: $table.weight,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<HydrationMode, HydrationMode, int> get mode =>
      $composableBuilder(
          column: $table.mode,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<HydrationStatus, HydrationStatus, int>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get remoteUrl => $composableBuilder(
      column: $table.remoteUrl, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));
}

class $HydrationQueueOrderingComposer
    extends Composer<_$AppDatabase, HydrationQueue> {
  $HydrationQueueOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordId => $composableBuilder(
      column: $table.recordId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fieldName => $composableBuilder(
      column: $table.fieldName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get weight => $composableBuilder(
      column: $table.weight, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get mode => $composableBuilder(
      column: $table.mode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get remoteUrl => $composableBuilder(
      column: $table.remoteUrl, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));
}

class $HydrationQueueAnnotationComposer
    extends Composer<_$AppDatabase, HydrationQueue> {
  $HydrationQueueAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get targetTable => $composableBuilder(
      column: $table.targetTable, builder: (column) => column);

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<String> get fieldName =>
      $composableBuilder(column: $table.fieldName, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PayloadWeight, int> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HydrationMode, int> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HydrationStatus, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get remoteUrl =>
      $composableBuilder(column: $table.remoteUrl, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<int> get nextRetryAt => $composableBuilder(
      column: $table.nextRetryAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $HydrationQueueTableManager extends RootTableManager<
    _$AppDatabase,
    HydrationQueue,
    HydrationQueueData,
    $HydrationQueueFilterComposer,
    $HydrationQueueOrderingComposer,
    $HydrationQueueAnnotationComposer,
    $HydrationQueueCreateCompanionBuilder,
    $HydrationQueueUpdateCompanionBuilder,
    (
      HydrationQueueData,
      BaseReferences<_$AppDatabase, HydrationQueue, HydrationQueueData>
    ),
    HydrationQueueData,
    PrefetchHooks Function()> {
  $HydrationQueueTableManager(_$AppDatabase db, HydrationQueue table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $HydrationQueueFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $HydrationQueueOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $HydrationQueueAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> targetTable = const Value.absent(),
            Value<String> recordId = const Value.absent(),
            Value<String> fieldName = const Value.absent(),
            Value<PayloadWeight> weight = const Value.absent(),
            Value<HydrationMode> mode = const Value.absent(),
            Value<HydrationStatus> status = const Value.absent(),
            Value<String?> remoteUrl = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
          }) =>
              HydrationQueueCompanion(
            id: id,
            targetTable: targetTable,
            recordId: recordId,
            fieldName: fieldName,
            weight: weight,
            mode: mode,
            status: status,
            remoteUrl: remoteUrl,
            createdAt: createdAt,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String targetTable,
            required String recordId,
            required String fieldName,
            Value<PayloadWeight> weight = const Value.absent(),
            Value<HydrationMode> mode = const Value.absent(),
            Value<HydrationStatus> status = const Value.absent(),
            Value<String?> remoteUrl = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<int?> nextRetryAt = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
          }) =>
              HydrationQueueCompanion.insert(
            id: id,
            targetTable: targetTable,
            recordId: recordId,
            fieldName: fieldName,
            weight: weight,
            mode: mode,
            status: status,
            remoteUrl: remoteUrl,
            createdAt: createdAt,
            retryCount: retryCount,
            nextRetryAt: nextRetryAt,
            lastError: lastError,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<HydrationQueue, HydrationQueueData>(table),
                    BaseReferences<_$AppDatabase, HydrationQueue,
                        HydrationQueueData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $HydrationQueueProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    HydrationQueue,
    HydrationQueueData,
    $HydrationQueueFilterComposer,
    $HydrationQueueOrderingComposer,
    $HydrationQueueAnnotationComposer,
    $HydrationQueueCreateCompanionBuilder,
    $HydrationQueueUpdateCompanionBuilder,
    (
      HydrationQueueData,
      BaseReferences<_$AppDatabase, HydrationQueue, HydrationQueueData>
    ),
    HydrationQueueData,
    PrefetchHooks Function()>;
typedef $SongsCreateCompanionBuilder = SongsCompanion Function({
  required String id,
  required String title,
  required String artist,
  required String lyrics,
  Value<int?> bpm,
  Value<String?> audioKey,
  Value<HydrationStatus> hydrationStatus,
  Value<int> rowid,
});
typedef $SongsUpdateCompanionBuilder = SongsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> artist,
  Value<String> lyrics,
  Value<int?> bpm,
  Value<String?> audioKey,
  Value<HydrationStatus> hydrationStatus,
  Value<int> rowid,
});

class $SongsFilterComposer extends Composer<_$AppDatabase, Songs> {
  $SongsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lyrics => $composableBuilder(
      column: $table.lyrics, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get bpm => $composableBuilder(
      column: $table.bpm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get audioKey => $composableBuilder(
      column: $table.audioKey, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<HydrationStatus, HydrationStatus, int>
      get hydrationStatus => $composableBuilder(
          column: $table.hydrationStatus,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $SongsOrderingComposer extends Composer<_$AppDatabase, Songs> {
  $SongsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artist => $composableBuilder(
      column: $table.artist, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lyrics => $composableBuilder(
      column: $table.lyrics, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get bpm => $composableBuilder(
      column: $table.bpm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get audioKey => $composableBuilder(
      column: $table.audioKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hydrationStatus => $composableBuilder(
      column: $table.hydrationStatus,
      builder: (column) => ColumnOrderings(column));
}

class $SongsAnnotationComposer extends Composer<_$AppDatabase, Songs> {
  $SongsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get lyrics =>
      $composableBuilder(column: $table.lyrics, builder: (column) => column);

  GeneratedColumn<int> get bpm =>
      $composableBuilder(column: $table.bpm, builder: (column) => column);

  GeneratedColumn<String> get audioKey =>
      $composableBuilder(column: $table.audioKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<HydrationStatus, int> get hydrationStatus =>
      $composableBuilder(
          column: $table.hydrationStatus, builder: (column) => column);
}

class $SongsTableManager extends RootTableManager<
    _$AppDatabase,
    Songs,
    Song,
    $SongsFilterComposer,
    $SongsOrderingComposer,
    $SongsAnnotationComposer,
    $SongsCreateCompanionBuilder,
    $SongsUpdateCompanionBuilder,
    (Song, BaseReferences<_$AppDatabase, Songs, Song>),
    Song,
    PrefetchHooks Function()> {
  $SongsTableManager(_$AppDatabase db, Songs table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $SongsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $SongsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $SongsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> artist = const Value.absent(),
            Value<String> lyrics = const Value.absent(),
            Value<int?> bpm = const Value.absent(),
            Value<String?> audioKey = const Value.absent(),
            Value<HydrationStatus> hydrationStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SongsCompanion(
            id: id,
            title: title,
            artist: artist,
            lyrics: lyrics,
            bpm: bpm,
            audioKey: audioKey,
            hydrationStatus: hydrationStatus,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String title,
            required String artist,
            required String lyrics,
            Value<int?> bpm = const Value.absent(),
            Value<String?> audioKey = const Value.absent(),
            Value<HydrationStatus> hydrationStatus = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SongsCompanion.insert(
            id: id,
            title: title,
            artist: artist,
            lyrics: lyrics,
            bpm: bpm,
            audioKey: audioKey,
            hydrationStatus: hydrationStatus,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Songs, Song>(table),
                    BaseReferences<_$AppDatabase, Songs, Song>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $SongsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Songs,
    Song,
    $SongsFilterComposer,
    $SongsOrderingComposer,
    $SongsAnnotationComposer,
    $SongsCreateCompanionBuilder,
    $SongsUpdateCompanionBuilder,
    (Song, BaseReferences<_$AppDatabase, Songs, Song>),
    Song,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $ClocksTableManager get clocks => $ClocksTableManager(_db, _db.clocks);
  $OutboxQueueTableManager get outboxQueue =>
      $OutboxQueueTableManager(_db, _db.outboxQueue);
  $SessionMetadataTableManager get sessionMetadata =>
      $SessionMetadataTableManager(_db, _db.sessionMetadata);
  $PlaylistsTableManager get playlists =>
      $PlaylistsTableManager(_db, _db.playlists);
  $TracksTableManager get tracks => $TracksTableManager(_db, _db.tracks);
  $PlaylistViewsTableManager get playlistViews =>
      $PlaylistViewsTableManager(_db, _db.playlistViews);
  $TrackViewsTableManager get trackViews =>
      $TrackViewsTableManager(_db, _db.trackViews);
  $UserProfilesTableManager get userProfiles =>
      $UserProfilesTableManager(_db, _db.userProfiles);
  $HydrationQueueTableManager get hydrationQueue =>
      $HydrationQueueTableManager(_db, _db.hydrationQueue);
  $SongsTableManager get songs => $SongsTableManager(_db, _db.songs);
}

class GetTracksForPlaylistResult {
  final String trackId;
  final String playlistId;
  final String title;
  final String artist;
  final Int64 durationMs;
  final Int64 positionMs;
  final bool isDeleted;
  final bool isArchived;
  final Int64 isOver;
  final Int64 restoreSequence;
  final String fractionalKey;
  final ({String clientId, Int64 clock}) barrier;
  GetTracksForPlaylistResult({
    required this.trackId,
    required this.playlistId,
    required this.title,
    required this.artist,
    required this.durationMs,
    required this.positionMs,
    required this.isDeleted,
    required this.isArchived,
    required this.isOver,
    required this.restoreSequence,
    required this.fractionalKey,
    required this.barrier,
  });
}

class GetTrackViewsForPlaylistResult {
  final String trackId;
  final String playlistId;
  final String title;
  final String artist;
  final Int64 durationMs;
  final Int64 positionMs;
  final bool isDeleted;
  final bool isArchived;
  final Int64 isOver;
  final Int64 restoreSequence;
  final String fractionalKey;
  final ({String clientId, Int64 clock}) barrier;
  GetTrackViewsForPlaylistResult({
    required this.trackId,
    required this.playlistId,
    required this.title,
    required this.artist,
    required this.durationMs,
    required this.positionMs,
    required this.isDeleted,
    required this.isArchived,
    required this.isOver,
    required this.restoreSequence,
    required this.fractionalKey,
    required this.barrier,
  });
}
