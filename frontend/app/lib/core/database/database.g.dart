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

class UserViews extends Table with TableInfo<UserViews, UserView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  UserViews(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstNameMeta =
      const VerificationMeta('firstName');
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
      'first_name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _lastNameMeta =
      const VerificationMeta('lastName');
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
      'last_name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _birthDateMeta =
      const VerificationMeta('birthDate');
  late final GeneratedColumn<String> birthDate = GeneratedColumn<String>(
      'birth_date', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _firstNameVisibilityMeta =
      const VerificationMeta('firstNameVisibility');
  late final GeneratedColumn<String> firstNameVisibility =
      GeneratedColumn<String>('first_name_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _lastNameVisibilityMeta =
      const VerificationMeta('lastNameVisibility');
  late final GeneratedColumn<String> lastNameVisibility =
      GeneratedColumn<String>('last_name_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _bioVisibilityMeta =
      const VerificationMeta('bioVisibility');
  late final GeneratedColumn<String> bioVisibility = GeneratedColumn<String>(
      'bio_visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _birthDateVisibilityMeta =
      const VerificationMeta('birthDateVisibility');
  late final GeneratedColumn<String> birthDateVisibility =
      GeneratedColumn<String>('birth_date_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _locationVisibilityMeta =
      const VerificationMeta('locationVisibility');
  late final GeneratedColumn<String> locationVisibility =
      GeneratedColumn<String>('location_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _phoneVisibilityMeta =
      const VerificationMeta('phoneVisibility');
  late final GeneratedColumn<String> phoneVisibility = GeneratedColumn<String>(
      'phone_visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _preferencesVisibilityMeta =
      const VerificationMeta('preferencesVisibility');
  late final GeneratedColumn<String> preferencesVisibility =
      GeneratedColumn<String>('preferences_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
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
          .withConverter<LocalCapabilities>(UserViews.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        firstName,
        lastName,
        bio,
        birthDate,
        city,
        countryCode,
        phoneNumber,
        firstNameVisibility,
        lastNameVisibility,
        bioVisibility,
        birthDateVisibility,
        locationVisibility,
        phoneVisibility,
        preferencesVisibility,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_views';
  @override
  VerificationContext validateIntegrity(Insertable<UserView> instance,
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
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta,
          firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta,
          lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('birth_date')) {
      context.handle(_birthDateMeta,
          birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('first_name_visibility')) {
      context.handle(
          _firstNameVisibilityMeta,
          firstNameVisibility.isAcceptableOrUnknown(
              data['first_name_visibility']!, _firstNameVisibilityMeta));
    }
    if (data.containsKey('last_name_visibility')) {
      context.handle(
          _lastNameVisibilityMeta,
          lastNameVisibility.isAcceptableOrUnknown(
              data['last_name_visibility']!, _lastNameVisibilityMeta));
    }
    if (data.containsKey('bio_visibility')) {
      context.handle(
          _bioVisibilityMeta,
          bioVisibility.isAcceptableOrUnknown(
              data['bio_visibility']!, _bioVisibilityMeta));
    }
    if (data.containsKey('birth_date_visibility')) {
      context.handle(
          _birthDateVisibilityMeta,
          birthDateVisibility.isAcceptableOrUnknown(
              data['birth_date_visibility']!, _birthDateVisibilityMeta));
    }
    if (data.containsKey('location_visibility')) {
      context.handle(
          _locationVisibilityMeta,
          locationVisibility.isAcceptableOrUnknown(
              data['location_visibility']!, _locationVisibilityMeta));
    }
    if (data.containsKey('phone_visibility')) {
      context.handle(
          _phoneVisibilityMeta,
          phoneVisibility.isAcceptableOrUnknown(
              data['phone_visibility']!, _phoneVisibilityMeta));
    }
    if (data.containsKey('preferences_visibility')) {
      context.handle(
          _preferencesVisibilityMeta,
          preferencesVisibility.isAcceptableOrUnknown(
              data['preferences_visibility']!, _preferencesVisibilityMeta));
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
  UserView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserView(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      firstName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}first_name']),
      lastName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_name']),
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio']),
      birthDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}birth_date']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code']),
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      firstNameVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}first_name_visibility'])!,
      lastNameVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_name_visibility'])!,
      bioVisibility: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio_visibility'])!,
      birthDateVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birth_date_visibility'])!,
      locationVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}location_visibility'])!,
      phoneVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}phone_visibility'])!,
      preferencesVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}preferences_visibility'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: UserViews.$convertercapabilities.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  UserViews createAlias(String alias) {
    return UserViews(attachedDatabase, alias);
  }

  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class UserView extends DataClass implements Insertable<UserView> {
  final String aggregateId;
  final bool isDeleted;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? birthDate;
  final String? city;
  final String? countryCode;
  final String? phoneNumber;
  final String firstNameVisibility;
  final String lastNameVisibility;
  final String bioVisibility;
  final String birthDateVisibility;
  final String locationVisibility;
  final String phoneVisibility;
  final String preferencesVisibility;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const UserView(
      {required this.aggregateId,
      required this.isDeleted,
      this.firstName,
      this.lastName,
      this.bio,
      this.birthDate,
      this.city,
      this.countryCode,
      this.phoneNumber,
      required this.firstNameVisibility,
      required this.lastNameVisibility,
      required this.bioVisibility,
      required this.birthDateVisibility,
      required this.locationVisibility,
      required this.phoneVisibility,
      required this.preferencesVisibility,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<String>(birthDate);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    map['first_name_visibility'] = Variable<String>(firstNameVisibility);
    map['last_name_visibility'] = Variable<String>(lastNameVisibility);
    map['bio_visibility'] = Variable<String>(bioVisibility);
    map['birth_date_visibility'] = Variable<String>(birthDateVisibility);
    map['location_visibility'] = Variable<String>(locationVisibility);
    map['phone_visibility'] = Variable<String>(phoneVisibility);
    map['preferences_visibility'] = Variable<String>(preferencesVisibility);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] = Variable<String>(
          UserViews.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  UserViewsCompanion toCompanion(bool nullToAbsent) {
    return UserViewsCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      firstNameVisibility: Value(firstNameVisibility),
      lastNameVisibility: Value(lastNameVisibility),
      bioVisibility: Value(bioVisibility),
      birthDateVisibility: Value(birthDateVisibility),
      locationVisibility: Value(locationVisibility),
      phoneVisibility: Value(phoneVisibility),
      preferencesVisibility: Value(preferencesVisibility),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory UserView.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserView(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      firstName: serializer.fromJson<String?>(json['first_name']),
      lastName: serializer.fromJson<String?>(json['last_name']),
      bio: serializer.fromJson<String?>(json['bio']),
      birthDate: serializer.fromJson<String?>(json['birth_date']),
      city: serializer.fromJson<String?>(json['city']),
      countryCode: serializer.fromJson<String?>(json['country_code']),
      phoneNumber: serializer.fromJson<String?>(json['phone_number']),
      firstNameVisibility:
          serializer.fromJson<String>(json['first_name_visibility']),
      lastNameVisibility:
          serializer.fromJson<String>(json['last_name_visibility']),
      bioVisibility: serializer.fromJson<String>(json['bio_visibility']),
      birthDateVisibility:
          serializer.fromJson<String>(json['birth_date_visibility']),
      locationVisibility:
          serializer.fromJson<String>(json['location_visibility']),
      phoneVisibility: serializer.fromJson<String>(json['phone_visibility']),
      preferencesVisibility:
          serializer.fromJson<String>(json['preferences_visibility']),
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
      'first_name': serializer.toJson<String?>(firstName),
      'last_name': serializer.toJson<String?>(lastName),
      'bio': serializer.toJson<String?>(bio),
      'birth_date': serializer.toJson<String?>(birthDate),
      'city': serializer.toJson<String?>(city),
      'country_code': serializer.toJson<String?>(countryCode),
      'phone_number': serializer.toJson<String?>(phoneNumber),
      'first_name_visibility': serializer.toJson<String>(firstNameVisibility),
      'last_name_visibility': serializer.toJson<String>(lastNameVisibility),
      'bio_visibility': serializer.toJson<String>(bioVisibility),
      'birth_date_visibility': serializer.toJson<String>(birthDateVisibility),
      'location_visibility': serializer.toJson<String>(locationVisibility),
      'phone_visibility': serializer.toJson<String>(phoneVisibility),
      'preferences_visibility':
          serializer.toJson<String>(preferencesVisibility),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  UserView copyWith(
          {String? aggregateId,
          bool? isDeleted,
          Value<String?> firstName = const Value.absent(),
          Value<String?> lastName = const Value.absent(),
          Value<String?> bio = const Value.absent(),
          Value<String?> birthDate = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> countryCode = const Value.absent(),
          Value<String?> phoneNumber = const Value.absent(),
          String? firstNameVisibility,
          String? lastNameVisibility,
          String? bioVisibility,
          String? birthDateVisibility,
          String? locationVisibility,
          String? phoneVisibility,
          String? preferencesVisibility,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      UserView(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        firstName: firstName.present ? firstName.value : this.firstName,
        lastName: lastName.present ? lastName.value : this.lastName,
        bio: bio.present ? bio.value : this.bio,
        birthDate: birthDate.present ? birthDate.value : this.birthDate,
        city: city.present ? city.value : this.city,
        countryCode: countryCode.present ? countryCode.value : this.countryCode,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        firstNameVisibility: firstNameVisibility ?? this.firstNameVisibility,
        lastNameVisibility: lastNameVisibility ?? this.lastNameVisibility,
        bioVisibility: bioVisibility ?? this.bioVisibility,
        birthDateVisibility: birthDateVisibility ?? this.birthDateVisibility,
        locationVisibility: locationVisibility ?? this.locationVisibility,
        phoneVisibility: phoneVisibility ?? this.phoneVisibility,
        preferencesVisibility:
            preferencesVisibility ?? this.preferencesVisibility,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  UserView copyWithCompanion(UserViewsCompanion data) {
    return UserView(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      bio: data.bio.present ? data.bio.value : this.bio,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      city: data.city.present ? data.city.value : this.city,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      firstNameVisibility: data.firstNameVisibility.present
          ? data.firstNameVisibility.value
          : this.firstNameVisibility,
      lastNameVisibility: data.lastNameVisibility.present
          ? data.lastNameVisibility.value
          : this.lastNameVisibility,
      bioVisibility: data.bioVisibility.present
          ? data.bioVisibility.value
          : this.bioVisibility,
      birthDateVisibility: data.birthDateVisibility.present
          ? data.birthDateVisibility.value
          : this.birthDateVisibility,
      locationVisibility: data.locationVisibility.present
          ? data.locationVisibility.value
          : this.locationVisibility,
      phoneVisibility: data.phoneVisibility.present
          ? data.phoneVisibility.value
          : this.phoneVisibility,
      preferencesVisibility: data.preferencesVisibility.present
          ? data.preferencesVisibility.value
          : this.preferencesVisibility,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserView(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('bio: $bio, ')
          ..write('birthDate: $birthDate, ')
          ..write('city: $city, ')
          ..write('countryCode: $countryCode, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('firstNameVisibility: $firstNameVisibility, ')
          ..write('lastNameVisibility: $lastNameVisibility, ')
          ..write('bioVisibility: $bioVisibility, ')
          ..write('birthDateVisibility: $birthDateVisibility, ')
          ..write('locationVisibility: $locationVisibility, ')
          ..write('phoneVisibility: $phoneVisibility, ')
          ..write('preferencesVisibility: $preferencesVisibility, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      aggregateId,
      isDeleted,
      firstName,
      lastName,
      bio,
      birthDate,
      city,
      countryCode,
      phoneNumber,
      firstNameVisibility,
      lastNameVisibility,
      bioVisibility,
      birthDateVisibility,
      locationVisibility,
      phoneVisibility,
      preferencesVisibility,
      isLoading,
      capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserView &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.bio == this.bio &&
          other.birthDate == this.birthDate &&
          other.city == this.city &&
          other.countryCode == this.countryCode &&
          other.phoneNumber == this.phoneNumber &&
          other.firstNameVisibility == this.firstNameVisibility &&
          other.lastNameVisibility == this.lastNameVisibility &&
          other.bioVisibility == this.bioVisibility &&
          other.birthDateVisibility == this.birthDateVisibility &&
          other.locationVisibility == this.locationVisibility &&
          other.phoneVisibility == this.phoneVisibility &&
          other.preferencesVisibility == this.preferencesVisibility &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class UserViewsCompanion extends UpdateCompanion<UserView> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<String?> firstName;
  final Value<String?> lastName;
  final Value<String?> bio;
  final Value<String?> birthDate;
  final Value<String?> city;
  final Value<String?> countryCode;
  final Value<String?> phoneNumber;
  final Value<String> firstNameVisibility;
  final Value<String> lastNameVisibility;
  final Value<String> bioVisibility;
  final Value<String> birthDateVisibility;
  final Value<String> locationVisibility;
  final Value<String> phoneVisibility;
  final Value<String> preferencesVisibility;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const UserViewsCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.bio = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.city = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.firstNameVisibility = const Value.absent(),
    this.lastNameVisibility = const Value.absent(),
    this.bioVisibility = const Value.absent(),
    this.birthDateVisibility = const Value.absent(),
    this.locationVisibility = const Value.absent(),
    this.phoneVisibility = const Value.absent(),
    this.preferencesVisibility = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserViewsCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.bio = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.city = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.firstNameVisibility = const Value.absent(),
    this.lastNameVisibility = const Value.absent(),
    this.bioVisibility = const Value.absent(),
    this.birthDateVisibility = const Value.absent(),
    this.locationVisibility = const Value.absent(),
    this.phoneVisibility = const Value.absent(),
    this.preferencesVisibility = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : aggregateId = Value(aggregateId);
  static Insertable<UserView> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? bio,
    Expression<String>? birthDate,
    Expression<String>? city,
    Expression<String>? countryCode,
    Expression<String>? phoneNumber,
    Expression<String>? firstNameVisibility,
    Expression<String>? lastNameVisibility,
    Expression<String>? bioVisibility,
    Expression<String>? birthDateVisibility,
    Expression<String>? locationVisibility,
    Expression<String>? phoneVisibility,
    Expression<String>? preferencesVisibility,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (bio != null) 'bio': bio,
      if (birthDate != null) 'birth_date': birthDate,
      if (city != null) 'city': city,
      if (countryCode != null) 'country_code': countryCode,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (firstNameVisibility != null)
        'first_name_visibility': firstNameVisibility,
      if (lastNameVisibility != null)
        'last_name_visibility': lastNameVisibility,
      if (bioVisibility != null) 'bio_visibility': bioVisibility,
      if (birthDateVisibility != null)
        'birth_date_visibility': birthDateVisibility,
      if (locationVisibility != null) 'location_visibility': locationVisibility,
      if (phoneVisibility != null) 'phone_visibility': phoneVisibility,
      if (preferencesVisibility != null)
        'preferences_visibility': preferencesVisibility,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserViewsCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<String?>? firstName,
      Value<String?>? lastName,
      Value<String?>? bio,
      Value<String?>? birthDate,
      Value<String?>? city,
      Value<String?>? countryCode,
      Value<String?>? phoneNumber,
      Value<String>? firstNameVisibility,
      Value<String>? lastNameVisibility,
      Value<String>? bioVisibility,
      Value<String>? birthDateVisibility,
      Value<String>? locationVisibility,
      Value<String>? phoneVisibility,
      Value<String>? preferencesVisibility,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return UserViewsCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      bio: bio ?? this.bio,
      birthDate: birthDate ?? this.birthDate,
      city: city ?? this.city,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstNameVisibility: firstNameVisibility ?? this.firstNameVisibility,
      lastNameVisibility: lastNameVisibility ?? this.lastNameVisibility,
      bioVisibility: bioVisibility ?? this.bioVisibility,
      birthDateVisibility: birthDateVisibility ?? this.birthDateVisibility,
      locationVisibility: locationVisibility ?? this.locationVisibility,
      phoneVisibility: phoneVisibility ?? this.phoneVisibility,
      preferencesVisibility:
          preferencesVisibility ?? this.preferencesVisibility,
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
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(birthDate.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (firstNameVisibility.present) {
      map['first_name_visibility'] =
          Variable<String>(firstNameVisibility.value);
    }
    if (lastNameVisibility.present) {
      map['last_name_visibility'] = Variable<String>(lastNameVisibility.value);
    }
    if (bioVisibility.present) {
      map['bio_visibility'] = Variable<String>(bioVisibility.value);
    }
    if (birthDateVisibility.present) {
      map['birth_date_visibility'] =
          Variable<String>(birthDateVisibility.value);
    }
    if (locationVisibility.present) {
      map['location_visibility'] = Variable<String>(locationVisibility.value);
    }
    if (phoneVisibility.present) {
      map['phone_visibility'] = Variable<String>(phoneVisibility.value);
    }
    if (preferencesVisibility.present) {
      map['preferences_visibility'] =
          Variable<String>(preferencesVisibility.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          UserViews.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserViewsCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('bio: $bio, ')
          ..write('birthDate: $birthDate, ')
          ..write('city: $city, ')
          ..write('countryCode: $countryCode, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('firstNameVisibility: $firstNameVisibility, ')
          ..write('lastNameVisibility: $lastNameVisibility, ')
          ..write('bioVisibility: $bioVisibility, ')
          ..write('birthDateVisibility: $birthDateVisibility, ')
          ..write('locationVisibility: $locationVisibility, ')
          ..write('phoneVisibility: $phoneVisibility, ')
          ..write('preferencesVisibility: $preferencesVisibility, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Users extends Table with TableInfo<Users, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Users(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _firstNameMeta =
      const VerificationMeta('firstName');
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
      'first_name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _lastNameMeta =
      const VerificationMeta('lastName');
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
      'last_name', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _bioMeta = const VerificationMeta('bio');
  late final GeneratedColumn<String> bio = GeneratedColumn<String>(
      'bio', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _birthDateMeta =
      const VerificationMeta('birthDate');
  late final GeneratedColumn<String> birthDate = GeneratedColumn<String>(
      'birth_date', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
      'city', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _phoneNumberMeta =
      const VerificationMeta('phoneNumber');
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
      'phone_number', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _firstNameVisibilityMeta =
      const VerificationMeta('firstNameVisibility');
  late final GeneratedColumn<String> firstNameVisibility =
      GeneratedColumn<String>('first_name_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _lastNameVisibilityMeta =
      const VerificationMeta('lastNameVisibility');
  late final GeneratedColumn<String> lastNameVisibility =
      GeneratedColumn<String>('last_name_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _bioVisibilityMeta =
      const VerificationMeta('bioVisibility');
  late final GeneratedColumn<String> bioVisibility = GeneratedColumn<String>(
      'bio_visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _birthDateVisibilityMeta =
      const VerificationMeta('birthDateVisibility');
  late final GeneratedColumn<String> birthDateVisibility =
      GeneratedColumn<String>('birth_date_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _locationVisibilityMeta =
      const VerificationMeta('locationVisibility');
  late final GeneratedColumn<String> locationVisibility =
      GeneratedColumn<String>('location_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _phoneVisibilityMeta =
      const VerificationMeta('phoneVisibility');
  late final GeneratedColumn<String> phoneVisibility = GeneratedColumn<String>(
      'phone_visibility', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'public\'',
      defaultValue: const CustomExpression('\'public\''));
  static const VerificationMeta _preferencesVisibilityMeta =
      const VerificationMeta('preferencesVisibility');
  late final GeneratedColumn<String> preferencesVisibility =
      GeneratedColumn<String>('preferences_visibility', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: false,
          $customConstraints: 'NOT NULL DEFAULT \'public\'',
          defaultValue: const CustomExpression('\'public\''));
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
          .withConverter<LocalCapabilities>(Users.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        firstName,
        lastName,
        bio,
        birthDate,
        city,
        countryCode,
        phoneNumber,
        firstNameVisibility,
        lastNameVisibility,
        bioVisibility,
        birthDateVisibility,
        locationVisibility,
        phoneVisibility,
        preferencesVisibility,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(Insertable<User> instance,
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
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta,
          firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta,
          lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('bio')) {
      context.handle(
          _bioMeta, bio.isAcceptableOrUnknown(data['bio']!, _bioMeta));
    }
    if (data.containsKey('birth_date')) {
      context.handle(_birthDateMeta,
          birthDate.isAcceptableOrUnknown(data['birth_date']!, _birthDateMeta));
    }
    if (data.containsKey('city')) {
      context.handle(
          _cityMeta, city.isAcceptableOrUnknown(data['city']!, _cityMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('phone_number')) {
      context.handle(
          _phoneNumberMeta,
          phoneNumber.isAcceptableOrUnknown(
              data['phone_number']!, _phoneNumberMeta));
    }
    if (data.containsKey('first_name_visibility')) {
      context.handle(
          _firstNameVisibilityMeta,
          firstNameVisibility.isAcceptableOrUnknown(
              data['first_name_visibility']!, _firstNameVisibilityMeta));
    }
    if (data.containsKey('last_name_visibility')) {
      context.handle(
          _lastNameVisibilityMeta,
          lastNameVisibility.isAcceptableOrUnknown(
              data['last_name_visibility']!, _lastNameVisibilityMeta));
    }
    if (data.containsKey('bio_visibility')) {
      context.handle(
          _bioVisibilityMeta,
          bioVisibility.isAcceptableOrUnknown(
              data['bio_visibility']!, _bioVisibilityMeta));
    }
    if (data.containsKey('birth_date_visibility')) {
      context.handle(
          _birthDateVisibilityMeta,
          birthDateVisibility.isAcceptableOrUnknown(
              data['birth_date_visibility']!, _birthDateVisibilityMeta));
    }
    if (data.containsKey('location_visibility')) {
      context.handle(
          _locationVisibilityMeta,
          locationVisibility.isAcceptableOrUnknown(
              data['location_visibility']!, _locationVisibilityMeta));
    }
    if (data.containsKey('phone_visibility')) {
      context.handle(
          _phoneVisibilityMeta,
          phoneVisibility.isAcceptableOrUnknown(
              data['phone_visibility']!, _phoneVisibilityMeta));
    }
    if (data.containsKey('preferences_visibility')) {
      context.handle(
          _preferencesVisibilityMeta,
          preferencesVisibility.isAcceptableOrUnknown(
              data['preferences_visibility']!, _preferencesVisibilityMeta));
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
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      firstName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}first_name']),
      lastName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_name']),
      bio: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio']),
      birthDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}birth_date']),
      city: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}city']),
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code']),
      phoneNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone_number']),
      firstNameVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}first_name_visibility'])!,
      lastNameVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}last_name_visibility'])!,
      bioVisibility: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bio_visibility'])!,
      birthDateVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birth_date_visibility'])!,
      locationVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}location_visibility'])!,
      phoneVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}phone_visibility'])!,
      preferencesVisibility: attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}preferences_visibility'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: Users.$convertercapabilities.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  Users createAlias(String alias) {
    return Users(attachedDatabase, alias);
  }

  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class User extends DataClass implements Insertable<User> {
  final String aggregateId;
  final bool isDeleted;
  final String? firstName;
  final String? lastName;
  final String? bio;
  final String? birthDate;
  final String? city;
  final String? countryCode;
  final String? phoneNumber;
  final String firstNameVisibility;
  final String lastNameVisibility;
  final String bioVisibility;
  final String birthDateVisibility;
  final String locationVisibility;
  final String phoneVisibility;
  final String preferencesVisibility;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const User(
      {required this.aggregateId,
      required this.isDeleted,
      this.firstName,
      this.lastName,
      this.bio,
      this.birthDate,
      this.city,
      this.countryCode,
      this.phoneNumber,
      required this.firstNameVisibility,
      required this.lastNameVisibility,
      required this.bioVisibility,
      required this.birthDateVisibility,
      required this.locationVisibility,
      required this.phoneVisibility,
      required this.preferencesVisibility,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    if (!nullToAbsent || firstName != null) {
      map['first_name'] = Variable<String>(firstName);
    }
    if (!nullToAbsent || lastName != null) {
      map['last_name'] = Variable<String>(lastName);
    }
    if (!nullToAbsent || bio != null) {
      map['bio'] = Variable<String>(bio);
    }
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<String>(birthDate);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    map['first_name_visibility'] = Variable<String>(firstNameVisibility);
    map['last_name_visibility'] = Variable<String>(lastNameVisibility);
    map['bio_visibility'] = Variable<String>(bioVisibility);
    map['birth_date_visibility'] = Variable<String>(birthDateVisibility);
    map['location_visibility'] = Variable<String>(locationVisibility);
    map['phone_visibility'] = Variable<String>(phoneVisibility);
    map['preferences_visibility'] = Variable<String>(preferencesVisibility);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] =
          Variable<String>(Users.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      firstName: firstName == null && nullToAbsent
          ? const Value.absent()
          : Value(firstName),
      lastName: lastName == null && nullToAbsent
          ? const Value.absent()
          : Value(lastName),
      bio: bio == null && nullToAbsent ? const Value.absent() : Value(bio),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      firstNameVisibility: Value(firstNameVisibility),
      lastNameVisibility: Value(lastNameVisibility),
      bioVisibility: Value(bioVisibility),
      birthDateVisibility: Value(birthDateVisibility),
      locationVisibility: Value(locationVisibility),
      phoneVisibility: Value(phoneVisibility),
      preferencesVisibility: Value(preferencesVisibility),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory User.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      firstName: serializer.fromJson<String?>(json['first_name']),
      lastName: serializer.fromJson<String?>(json['last_name']),
      bio: serializer.fromJson<String?>(json['bio']),
      birthDate: serializer.fromJson<String?>(json['birth_date']),
      city: serializer.fromJson<String?>(json['city']),
      countryCode: serializer.fromJson<String?>(json['country_code']),
      phoneNumber: serializer.fromJson<String?>(json['phone_number']),
      firstNameVisibility:
          serializer.fromJson<String>(json['first_name_visibility']),
      lastNameVisibility:
          serializer.fromJson<String>(json['last_name_visibility']),
      bioVisibility: serializer.fromJson<String>(json['bio_visibility']),
      birthDateVisibility:
          serializer.fromJson<String>(json['birth_date_visibility']),
      locationVisibility:
          serializer.fromJson<String>(json['location_visibility']),
      phoneVisibility: serializer.fromJson<String>(json['phone_visibility']),
      preferencesVisibility:
          serializer.fromJson<String>(json['preferences_visibility']),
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
      'first_name': serializer.toJson<String?>(firstName),
      'last_name': serializer.toJson<String?>(lastName),
      'bio': serializer.toJson<String?>(bio),
      'birth_date': serializer.toJson<String?>(birthDate),
      'city': serializer.toJson<String?>(city),
      'country_code': serializer.toJson<String?>(countryCode),
      'phone_number': serializer.toJson<String?>(phoneNumber),
      'first_name_visibility': serializer.toJson<String>(firstNameVisibility),
      'last_name_visibility': serializer.toJson<String>(lastNameVisibility),
      'bio_visibility': serializer.toJson<String>(bioVisibility),
      'birth_date_visibility': serializer.toJson<String>(birthDateVisibility),
      'location_visibility': serializer.toJson<String>(locationVisibility),
      'phone_visibility': serializer.toJson<String>(phoneVisibility),
      'preferences_visibility':
          serializer.toJson<String>(preferencesVisibility),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  User copyWith(
          {String? aggregateId,
          bool? isDeleted,
          Value<String?> firstName = const Value.absent(),
          Value<String?> lastName = const Value.absent(),
          Value<String?> bio = const Value.absent(),
          Value<String?> birthDate = const Value.absent(),
          Value<String?> city = const Value.absent(),
          Value<String?> countryCode = const Value.absent(),
          Value<String?> phoneNumber = const Value.absent(),
          String? firstNameVisibility,
          String? lastNameVisibility,
          String? bioVisibility,
          String? birthDateVisibility,
          String? locationVisibility,
          String? phoneVisibility,
          String? preferencesVisibility,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      User(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        firstName: firstName.present ? firstName.value : this.firstName,
        lastName: lastName.present ? lastName.value : this.lastName,
        bio: bio.present ? bio.value : this.bio,
        birthDate: birthDate.present ? birthDate.value : this.birthDate,
        city: city.present ? city.value : this.city,
        countryCode: countryCode.present ? countryCode.value : this.countryCode,
        phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
        firstNameVisibility: firstNameVisibility ?? this.firstNameVisibility,
        lastNameVisibility: lastNameVisibility ?? this.lastNameVisibility,
        bioVisibility: bioVisibility ?? this.bioVisibility,
        birthDateVisibility: birthDateVisibility ?? this.birthDateVisibility,
        locationVisibility: locationVisibility ?? this.locationVisibility,
        phoneVisibility: phoneVisibility ?? this.phoneVisibility,
        preferencesVisibility:
            preferencesVisibility ?? this.preferencesVisibility,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      bio: data.bio.present ? data.bio.value : this.bio,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      city: data.city.present ? data.city.value : this.city,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      phoneNumber:
          data.phoneNumber.present ? data.phoneNumber.value : this.phoneNumber,
      firstNameVisibility: data.firstNameVisibility.present
          ? data.firstNameVisibility.value
          : this.firstNameVisibility,
      lastNameVisibility: data.lastNameVisibility.present
          ? data.lastNameVisibility.value
          : this.lastNameVisibility,
      bioVisibility: data.bioVisibility.present
          ? data.bioVisibility.value
          : this.bioVisibility,
      birthDateVisibility: data.birthDateVisibility.present
          ? data.birthDateVisibility.value
          : this.birthDateVisibility,
      locationVisibility: data.locationVisibility.present
          ? data.locationVisibility.value
          : this.locationVisibility,
      phoneVisibility: data.phoneVisibility.present
          ? data.phoneVisibility.value
          : this.phoneVisibility,
      preferencesVisibility: data.preferencesVisibility.present
          ? data.preferencesVisibility.value
          : this.preferencesVisibility,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('bio: $bio, ')
          ..write('birthDate: $birthDate, ')
          ..write('city: $city, ')
          ..write('countryCode: $countryCode, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('firstNameVisibility: $firstNameVisibility, ')
          ..write('lastNameVisibility: $lastNameVisibility, ')
          ..write('bioVisibility: $bioVisibility, ')
          ..write('birthDateVisibility: $birthDateVisibility, ')
          ..write('locationVisibility: $locationVisibility, ')
          ..write('phoneVisibility: $phoneVisibility, ')
          ..write('preferencesVisibility: $preferencesVisibility, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      aggregateId,
      isDeleted,
      firstName,
      lastName,
      bio,
      birthDate,
      city,
      countryCode,
      phoneNumber,
      firstNameVisibility,
      lastNameVisibility,
      bioVisibility,
      birthDateVisibility,
      locationVisibility,
      phoneVisibility,
      preferencesVisibility,
      isLoading,
      capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.bio == this.bio &&
          other.birthDate == this.birthDate &&
          other.city == this.city &&
          other.countryCode == this.countryCode &&
          other.phoneNumber == this.phoneNumber &&
          other.firstNameVisibility == this.firstNameVisibility &&
          other.lastNameVisibility == this.lastNameVisibility &&
          other.bioVisibility == this.bioVisibility &&
          other.birthDateVisibility == this.birthDateVisibility &&
          other.locationVisibility == this.locationVisibility &&
          other.phoneVisibility == this.phoneVisibility &&
          other.preferencesVisibility == this.preferencesVisibility &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<String?> firstName;
  final Value<String?> lastName;
  final Value<String?> bio;
  final Value<String?> birthDate;
  final Value<String?> city;
  final Value<String?> countryCode;
  final Value<String?> phoneNumber;
  final Value<String> firstNameVisibility;
  final Value<String> lastNameVisibility;
  final Value<String> bioVisibility;
  final Value<String> birthDateVisibility;
  final Value<String> locationVisibility;
  final Value<String> phoneVisibility;
  final Value<String> preferencesVisibility;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const UsersCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.bio = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.city = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.firstNameVisibility = const Value.absent(),
    this.lastNameVisibility = const Value.absent(),
    this.bioVisibility = const Value.absent(),
    this.birthDateVisibility = const Value.absent(),
    this.locationVisibility = const Value.absent(),
    this.phoneVisibility = const Value.absent(),
    this.preferencesVisibility = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.bio = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.city = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.firstNameVisibility = const Value.absent(),
    this.lastNameVisibility = const Value.absent(),
    this.bioVisibility = const Value.absent(),
    this.birthDateVisibility = const Value.absent(),
    this.locationVisibility = const Value.absent(),
    this.phoneVisibility = const Value.absent(),
    this.preferencesVisibility = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : aggregateId = Value(aggregateId);
  static Insertable<User> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<String>? bio,
    Expression<String>? birthDate,
    Expression<String>? city,
    Expression<String>? countryCode,
    Expression<String>? phoneNumber,
    Expression<String>? firstNameVisibility,
    Expression<String>? lastNameVisibility,
    Expression<String>? bioVisibility,
    Expression<String>? birthDateVisibility,
    Expression<String>? locationVisibility,
    Expression<String>? phoneVisibility,
    Expression<String>? preferencesVisibility,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (bio != null) 'bio': bio,
      if (birthDate != null) 'birth_date': birthDate,
      if (city != null) 'city': city,
      if (countryCode != null) 'country_code': countryCode,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (firstNameVisibility != null)
        'first_name_visibility': firstNameVisibility,
      if (lastNameVisibility != null)
        'last_name_visibility': lastNameVisibility,
      if (bioVisibility != null) 'bio_visibility': bioVisibility,
      if (birthDateVisibility != null)
        'birth_date_visibility': birthDateVisibility,
      if (locationVisibility != null) 'location_visibility': locationVisibility,
      if (phoneVisibility != null) 'phone_visibility': phoneVisibility,
      if (preferencesVisibility != null)
        'preferences_visibility': preferencesVisibility,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<String?>? firstName,
      Value<String?>? lastName,
      Value<String?>? bio,
      Value<String?>? birthDate,
      Value<String?>? city,
      Value<String?>? countryCode,
      Value<String?>? phoneNumber,
      Value<String>? firstNameVisibility,
      Value<String>? lastNameVisibility,
      Value<String>? bioVisibility,
      Value<String>? birthDateVisibility,
      Value<String>? locationVisibility,
      Value<String>? phoneVisibility,
      Value<String>? preferencesVisibility,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return UsersCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      bio: bio ?? this.bio,
      birthDate: birthDate ?? this.birthDate,
      city: city ?? this.city,
      countryCode: countryCode ?? this.countryCode,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      firstNameVisibility: firstNameVisibility ?? this.firstNameVisibility,
      lastNameVisibility: lastNameVisibility ?? this.lastNameVisibility,
      bioVisibility: bioVisibility ?? this.bioVisibility,
      birthDateVisibility: birthDateVisibility ?? this.birthDateVisibility,
      locationVisibility: locationVisibility ?? this.locationVisibility,
      phoneVisibility: phoneVisibility ?? this.phoneVisibility,
      preferencesVisibility:
          preferencesVisibility ?? this.preferencesVisibility,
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
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (bio.present) {
      map['bio'] = Variable<String>(bio.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(birthDate.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (firstNameVisibility.present) {
      map['first_name_visibility'] =
          Variable<String>(firstNameVisibility.value);
    }
    if (lastNameVisibility.present) {
      map['last_name_visibility'] = Variable<String>(lastNameVisibility.value);
    }
    if (bioVisibility.present) {
      map['bio_visibility'] = Variable<String>(bioVisibility.value);
    }
    if (birthDateVisibility.present) {
      map['birth_date_visibility'] =
          Variable<String>(birthDateVisibility.value);
    }
    if (locationVisibility.present) {
      map['location_visibility'] = Variable<String>(locationVisibility.value);
    }
    if (phoneVisibility.present) {
      map['phone_visibility'] = Variable<String>(phoneVisibility.value);
    }
    if (preferencesVisibility.present) {
      map['preferences_visibility'] =
          Variable<String>(preferencesVisibility.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          Users.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('bio: $bio, ')
          ..write('birthDate: $birthDate, ')
          ..write('city: $city, ')
          ..write('countryCode: $countryCode, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('firstNameVisibility: $firstNameVisibility, ')
          ..write('lastNameVisibility: $lastNameVisibility, ')
          ..write('bioVisibility: $bioVisibility, ')
          ..write('birthDateVisibility: $birthDateVisibility, ')
          ..write('locationVisibility: $locationVisibility, ')
          ..write('phoneVisibility: $phoneVisibility, ')
          ..write('preferencesVisibility: $preferencesVisibility, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Events extends Table with TableInfo<Events, Event> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Events(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<EventLifeCycleState, int> status =
      GeneratedColumn<int>('status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<EventLifeCycleState>(Events.$converterstatus);
  static const VerificationMeta _voteLicenseMeta =
      const VerificationMeta('voteLicense');
  late final GeneratedColumn<String> voteLicense = GeneratedColumn<String>(
      'vote_license', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'everyone\'',
      defaultValue: const CustomExpression('\'everyone\''));
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'0\'',
              defaultValue: const CustomExpression('\'0\''))
          .withConverter<Int64>(Events.$convertervoteCount);
  static const VerificationMeta _currentTrackIdMeta =
      const VerificationMeta('currentTrackId');
  late final GeneratedColumn<String> currentTrackId = GeneratedColumn<String>(
      'current_track_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _isPausedMeta =
      const VerificationMeta('isPaused');
  late final GeneratedColumn<bool> isPaused = GeneratedColumn<bool>(
      'is_paused', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _positionMsMeta =
      const VerificationMeta('positionMs');
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
      'position_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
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
          .withConverter<LocalCapabilities>(Events.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        status,
        voteLicense,
        voteCount,
        currentTrackId,
        isPaused,
        positionMs,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'events';
  @override
  VerificationContext validateIntegrity(Insertable<Event> instance,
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
    if (data.containsKey('vote_license')) {
      context.handle(
          _voteLicenseMeta,
          voteLicense.isAcceptableOrUnknown(
              data['vote_license']!, _voteLicenseMeta));
    }
    if (data.containsKey('current_track_id')) {
      context.handle(
          _currentTrackIdMeta,
          currentTrackId.isAcceptableOrUnknown(
              data['current_track_id']!, _currentTrackIdMeta));
    }
    if (data.containsKey('is_paused')) {
      context.handle(_isPausedMeta,
          isPaused.isAcceptableOrUnknown(data['is_paused']!, _isPausedMeta));
    }
    if (data.containsKey('position_ms')) {
      context.handle(
          _positionMsMeta,
          positionMs.isAcceptableOrUnknown(
              data['position_ms']!, _positionMsMeta));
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
  Event map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Event(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      status: Events.$converterstatus.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}status'])!),
      voteLicense: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_license'])!,
      voteCount: Events.$convertervoteCount.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
      currentTrackId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}current_track_id'])!,
      isPaused: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_paused'])!,
      positionMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position_ms'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: Events.$convertercapabilities.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  Events createAlias(String alias) {
    return Events(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EventLifeCycleState, int, int> $converterstatus =
      const EnumIndexConverter<EventLifeCycleState>(EventLifeCycleState.values);
  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class Event extends DataClass implements Insertable<Event> {
  final String aggregateId;
  final bool isDeleted;
  final EventLifeCycleState status;
  final String voteLicense;
  final Int64 voteCount;
  final String currentTrackId;
  final bool isPaused;
  final int positionMs;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const Event(
      {required this.aggregateId,
      required this.isDeleted,
      required this.status,
      required this.voteLicense,
      required this.voteCount,
      required this.currentTrackId,
      required this.isPaused,
      required this.positionMs,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    {
      map['status'] = Variable<int>(Events.$converterstatus.toSql(status));
    }
    map['vote_license'] = Variable<String>(voteLicense);
    {
      map['vote_count'] =
          Variable<String>(Events.$convertervoteCount.toSql(voteCount));
    }
    map['current_track_id'] = Variable<String>(currentTrackId);
    map['is_paused'] = Variable<bool>(isPaused);
    map['position_ms'] = Variable<int>(positionMs);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] =
          Variable<String>(Events.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  EventsCompanion toCompanion(bool nullToAbsent) {
    return EventsCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      status: Value(status),
      voteLicense: Value(voteLicense),
      voteCount: Value(voteCount),
      currentTrackId: Value(currentTrackId),
      isPaused: Value(isPaused),
      positionMs: Value(positionMs),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory Event.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Event(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      status: Events.$converterstatus
          .fromJson(serializer.fromJson<int>(json['status'])),
      voteLicense: serializer.fromJson<String>(json['vote_license']),
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
      currentTrackId: serializer.fromJson<String>(json['current_track_id']),
      isPaused: serializer.fromJson<bool>(json['is_paused']),
      positionMs: serializer.fromJson<int>(json['position_ms']),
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
      'status': serializer.toJson<int>(Events.$converterstatus.toJson(status)),
      'vote_license': serializer.toJson<String>(voteLicense),
      'vote_count': serializer.toJson<Int64>(voteCount),
      'current_track_id': serializer.toJson<String>(currentTrackId),
      'is_paused': serializer.toJson<bool>(isPaused),
      'position_ms': serializer.toJson<int>(positionMs),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  Event copyWith(
          {String? aggregateId,
          bool? isDeleted,
          EventLifeCycleState? status,
          String? voteLicense,
          Int64? voteCount,
          String? currentTrackId,
          bool? isPaused,
          int? positionMs,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      Event(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        status: status ?? this.status,
        voteLicense: voteLicense ?? this.voteLicense,
        voteCount: voteCount ?? this.voteCount,
        currentTrackId: currentTrackId ?? this.currentTrackId,
        isPaused: isPaused ?? this.isPaused,
        positionMs: positionMs ?? this.positionMs,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  Event copyWithCompanion(EventsCompanion data) {
    return Event(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      status: data.status.present ? data.status.value : this.status,
      voteLicense:
          data.voteLicense.present ? data.voteLicense.value : this.voteLicense,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      currentTrackId: data.currentTrackId.present
          ? data.currentTrackId.value
          : this.currentTrackId,
      isPaused: data.isPaused.present ? data.isPaused.value : this.isPaused,
      positionMs:
          data.positionMs.present ? data.positionMs.value : this.positionMs,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Event(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('voteLicense: $voteLicense, ')
          ..write('voteCount: $voteCount, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('isPaused: $isPaused, ')
          ..write('positionMs: $positionMs, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(aggregateId, isDeleted, status, voteLicense,
      voteCount, currentTrackId, isPaused, positionMs, isLoading, capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Event &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.status == this.status &&
          other.voteLicense == this.voteLicense &&
          other.voteCount == this.voteCount &&
          other.currentTrackId == this.currentTrackId &&
          other.isPaused == this.isPaused &&
          other.positionMs == this.positionMs &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class EventsCompanion extends UpdateCompanion<Event> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<EventLifeCycleState> status;
  final Value<String> voteLicense;
  final Value<Int64> voteCount;
  final Value<String> currentTrackId;
  final Value<bool> isPaused;
  final Value<int> positionMs;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const EventsCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.status = const Value.absent(),
    this.voteLicense = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventsCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    required EventLifeCycleState status,
    this.voteLicense = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : aggregateId = Value(aggregateId),
        status = Value(status);
  static Insertable<Event> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<int>? status,
    Expression<String>? voteLicense,
    Expression<String>? voteCount,
    Expression<String>? currentTrackId,
    Expression<bool>? isPaused,
    Expression<int>? positionMs,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (status != null) 'status': status,
      if (voteLicense != null) 'vote_license': voteLicense,
      if (voteCount != null) 'vote_count': voteCount,
      if (currentTrackId != null) 'current_track_id': currentTrackId,
      if (isPaused != null) 'is_paused': isPaused,
      if (positionMs != null) 'position_ms': positionMs,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventsCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<EventLifeCycleState>? status,
      Value<String>? voteLicense,
      Value<Int64>? voteCount,
      Value<String>? currentTrackId,
      Value<bool>? isPaused,
      Value<int>? positionMs,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return EventsCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      status: status ?? this.status,
      voteLicense: voteLicense ?? this.voteLicense,
      voteCount: voteCount ?? this.voteCount,
      currentTrackId: currentTrackId ?? this.currentTrackId,
      isPaused: isPaused ?? this.isPaused,
      positionMs: positionMs ?? this.positionMs,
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
          Variable<int>(Events.$converterstatus.toSql(status.value));
    }
    if (voteLicense.present) {
      map['vote_license'] = Variable<String>(voteLicense.value);
    }
    if (voteCount.present) {
      map['vote_count'] =
          Variable<String>(Events.$convertervoteCount.toSql(voteCount.value));
    }
    if (currentTrackId.present) {
      map['current_track_id'] = Variable<String>(currentTrackId.value);
    }
    if (isPaused.present) {
      map['is_paused'] = Variable<bool>(isPaused.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          Events.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventsCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('voteLicense: $voteLicense, ')
          ..write('voteCount: $voteCount, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('isPaused: $isPaused, ')
          ..write('positionMs: $positionMs, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class QueueEntries extends Table with TableInfo<QueueEntries, QueueEntryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QueueEntries(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueEntryPublicIdMeta =
      const VerificationMeta('queueEntryPublicId');
  late final GeneratedColumn<String> queueEntryPublicId =
      GeneratedColumn<String>('queue_entry_public_id', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES events(aggregate_id)ON DELETE CASCADE');
  static const VerificationMeta _publicIdMeta =
      const VerificationMeta('publicId');
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
      'public_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntries.$convertervoteCount);
  late final GeneratedColumnWithTypeConverter<Int64, String> scoreReachedAt =
      GeneratedColumn<String>('score_reached_at', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntries.$converterscoreReachedAt);
  late final GeneratedColumnWithTypeConverter<Int64, String> suggestedById =
      GeneratedColumn<String>('suggested_by_id', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntries.$convertersuggestedById);
  static const VerificationMeta _viewerHasVotedMeta =
      const VerificationMeta('viewerHasVoted');
  late final GeneratedColumn<bool> viewerHasVoted = GeneratedColumn<bool>(
      'viewer_has_voted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _fractionalKeyMeta =
      const VerificationMeta('fractionalKey');
  late final GeneratedColumn<String> fractionalKey = GeneratedColumn<String>(
      'fractional_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  @override
  List<GeneratedColumn> get $columns => [
        queueEntryPublicId,
        eventId,
        publicId,
        voteCount,
        scoreReachedAt,
        suggestedById,
        viewerHasVoted,
        isDeleted,
        fractionalKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_entries';
  @override
  VerificationContext validateIntegrity(Insertable<QueueEntryData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_entry_public_id')) {
      context.handle(
          _queueEntryPublicIdMeta,
          queueEntryPublicId.isAcceptableOrUnknown(
              data['queue_entry_public_id']!, _queueEntryPublicIdMeta));
    } else if (isInserting) {
      context.missing(_queueEntryPublicIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('public_id')) {
      context.handle(_publicIdMeta,
          publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta));
    } else if (isInserting) {
      context.missing(_publicIdMeta);
    }
    if (data.containsKey('viewer_has_voted')) {
      context.handle(
          _viewerHasVotedMeta,
          viewerHasVoted.isAcceptableOrUnknown(
              data['viewer_has_voted']!, _viewerHasVotedMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('fractional_key')) {
      context.handle(
          _fractionalKeyMeta,
          fractionalKey.isAcceptableOrUnknown(
              data['fractional_key']!, _fractionalKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueEntryPublicId};
  @override
  QueueEntryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueEntryData(
      queueEntryPublicId: attachedDatabase.typeMapping.read(DriftSqlType.string,
          data['${effectivePrefix}queue_entry_public_id'])!,
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      publicId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}public_id'])!,
      voteCount: QueueEntries.$convertervoteCount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
      scoreReachedAt: QueueEntries.$converterscoreReachedAt.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}score_reached_at'])!),
      suggestedById: QueueEntries.$convertersuggestedById.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}suggested_by_id'])!),
      viewerHasVoted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}viewer_has_voted'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      fractionalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fractional_key'])!,
    );
  }

  @override
  QueueEntries createAlias(String alias) {
    return QueueEntries(attachedDatabase, alias);
  }

  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterscoreReachedAt =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $convertersuggestedById =
      const Int64StringConverter();
  @override
  bool get dontWriteConstraints => true;
}

class QueueEntryData extends DataClass implements Insertable<QueueEntryData> {
  final String queueEntryPublicId;
  final String eventId;
  final String publicId;
  final Int64 voteCount;
  final Int64 scoreReachedAt;
  final Int64 suggestedById;
  final bool viewerHasVoted;
  final bool isDeleted;
  final String fractionalKey;
  const QueueEntryData(
      {required this.queueEntryPublicId,
      required this.eventId,
      required this.publicId,
      required this.voteCount,
      required this.scoreReachedAt,
      required this.suggestedById,
      required this.viewerHasVoted,
      required this.isDeleted,
      required this.fractionalKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_entry_public_id'] = Variable<String>(queueEntryPublicId);
    map['event_id'] = Variable<String>(eventId);
    map['public_id'] = Variable<String>(publicId);
    {
      map['vote_count'] =
          Variable<String>(QueueEntries.$convertervoteCount.toSql(voteCount));
    }
    {
      map['score_reached_at'] = Variable<String>(
          QueueEntries.$converterscoreReachedAt.toSql(scoreReachedAt));
    }
    {
      map['suggested_by_id'] = Variable<String>(
          QueueEntries.$convertersuggestedById.toSql(suggestedById));
    }
    map['viewer_has_voted'] = Variable<bool>(viewerHasVoted);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['fractional_key'] = Variable<String>(fractionalKey);
    return map;
  }

  QueueEntriesCompanion toCompanion(bool nullToAbsent) {
    return QueueEntriesCompanion(
      queueEntryPublicId: Value(queueEntryPublicId),
      eventId: Value(eventId),
      publicId: Value(publicId),
      voteCount: Value(voteCount),
      scoreReachedAt: Value(scoreReachedAt),
      suggestedById: Value(suggestedById),
      viewerHasVoted: Value(viewerHasVoted),
      isDeleted: Value(isDeleted),
      fractionalKey: Value(fractionalKey),
    );
  }

  factory QueueEntryData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueEntryData(
      queueEntryPublicId:
          serializer.fromJson<String>(json['queue_entry_public_id']),
      eventId: serializer.fromJson<String>(json['event_id']),
      publicId: serializer.fromJson<String>(json['public_id']),
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
      scoreReachedAt: serializer.fromJson<Int64>(json['score_reached_at']),
      suggestedById: serializer.fromJson<Int64>(json['suggested_by_id']),
      viewerHasVoted: serializer.fromJson<bool>(json['viewer_has_voted']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      fractionalKey: serializer.fromJson<String>(json['fractional_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queue_entry_public_id': serializer.toJson<String>(queueEntryPublicId),
      'event_id': serializer.toJson<String>(eventId),
      'public_id': serializer.toJson<String>(publicId),
      'vote_count': serializer.toJson<Int64>(voteCount),
      'score_reached_at': serializer.toJson<Int64>(scoreReachedAt),
      'suggested_by_id': serializer.toJson<Int64>(suggestedById),
      'viewer_has_voted': serializer.toJson<bool>(viewerHasVoted),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'fractional_key': serializer.toJson<String>(fractionalKey),
    };
  }

  QueueEntryData copyWith(
          {String? queueEntryPublicId,
          String? eventId,
          String? publicId,
          Int64? voteCount,
          Int64? scoreReachedAt,
          Int64? suggestedById,
          bool? viewerHasVoted,
          bool? isDeleted,
          String? fractionalKey}) =>
      QueueEntryData(
        queueEntryPublicId: queueEntryPublicId ?? this.queueEntryPublicId,
        eventId: eventId ?? this.eventId,
        publicId: publicId ?? this.publicId,
        voteCount: voteCount ?? this.voteCount,
        scoreReachedAt: scoreReachedAt ?? this.scoreReachedAt,
        suggestedById: suggestedById ?? this.suggestedById,
        viewerHasVoted: viewerHasVoted ?? this.viewerHasVoted,
        isDeleted: isDeleted ?? this.isDeleted,
        fractionalKey: fractionalKey ?? this.fractionalKey,
      );
  QueueEntryData copyWithCompanion(QueueEntriesCompanion data) {
    return QueueEntryData(
      queueEntryPublicId: data.queueEntryPublicId.present
          ? data.queueEntryPublicId.value
          : this.queueEntryPublicId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      scoreReachedAt: data.scoreReachedAt.present
          ? data.scoreReachedAt.value
          : this.scoreReachedAt,
      suggestedById: data.suggestedById.present
          ? data.suggestedById.value
          : this.suggestedById,
      viewerHasVoted: data.viewerHasVoted.present
          ? data.viewerHasVoted.value
          : this.viewerHasVoted,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      fractionalKey: data.fractionalKey.present
          ? data.fractionalKey.value
          : this.fractionalKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntryData(')
          ..write('queueEntryPublicId: $queueEntryPublicId, ')
          ..write('eventId: $eventId, ')
          ..write('publicId: $publicId, ')
          ..write('voteCount: $voteCount, ')
          ..write('scoreReachedAt: $scoreReachedAt, ')
          ..write('suggestedById: $suggestedById, ')
          ..write('viewerHasVoted: $viewerHasVoted, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fractionalKey: $fractionalKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      queueEntryPublicId,
      eventId,
      publicId,
      voteCount,
      scoreReachedAt,
      suggestedById,
      viewerHasVoted,
      isDeleted,
      fractionalKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueEntryData &&
          other.queueEntryPublicId == this.queueEntryPublicId &&
          other.eventId == this.eventId &&
          other.publicId == this.publicId &&
          other.voteCount == this.voteCount &&
          other.scoreReachedAt == this.scoreReachedAt &&
          other.suggestedById == this.suggestedById &&
          other.viewerHasVoted == this.viewerHasVoted &&
          other.isDeleted == this.isDeleted &&
          other.fractionalKey == this.fractionalKey);
}

class QueueEntriesCompanion extends UpdateCompanion<QueueEntryData> {
  final Value<String> queueEntryPublicId;
  final Value<String> eventId;
  final Value<String> publicId;
  final Value<Int64> voteCount;
  final Value<Int64> scoreReachedAt;
  final Value<Int64> suggestedById;
  final Value<bool> viewerHasVoted;
  final Value<bool> isDeleted;
  final Value<String> fractionalKey;
  final Value<int> rowid;
  const QueueEntriesCompanion({
    this.queueEntryPublicId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.publicId = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.scoreReachedAt = const Value.absent(),
    this.suggestedById = const Value.absent(),
    this.viewerHasVoted = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueueEntriesCompanion.insert({
    required String queueEntryPublicId,
    required String eventId,
    required String publicId,
    required Int64 voteCount,
    required Int64 scoreReachedAt,
    required Int64 suggestedById,
    this.viewerHasVoted = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : queueEntryPublicId = Value(queueEntryPublicId),
        eventId = Value(eventId),
        publicId = Value(publicId),
        voteCount = Value(voteCount),
        scoreReachedAt = Value(scoreReachedAt),
        suggestedById = Value(suggestedById);
  static Insertable<QueueEntryData> custom({
    Expression<String>? queueEntryPublicId,
    Expression<String>? eventId,
    Expression<String>? publicId,
    Expression<String>? voteCount,
    Expression<String>? scoreReachedAt,
    Expression<String>? suggestedById,
    Expression<bool>? viewerHasVoted,
    Expression<bool>? isDeleted,
    Expression<String>? fractionalKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queueEntryPublicId != null)
        'queue_entry_public_id': queueEntryPublicId,
      if (eventId != null) 'event_id': eventId,
      if (publicId != null) 'public_id': publicId,
      if (voteCount != null) 'vote_count': voteCount,
      if (scoreReachedAt != null) 'score_reached_at': scoreReachedAt,
      if (suggestedById != null) 'suggested_by_id': suggestedById,
      if (viewerHasVoted != null) 'viewer_has_voted': viewerHasVoted,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (fractionalKey != null) 'fractional_key': fractionalKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueueEntriesCompanion copyWith(
      {Value<String>? queueEntryPublicId,
      Value<String>? eventId,
      Value<String>? publicId,
      Value<Int64>? voteCount,
      Value<Int64>? scoreReachedAt,
      Value<Int64>? suggestedById,
      Value<bool>? viewerHasVoted,
      Value<bool>? isDeleted,
      Value<String>? fractionalKey,
      Value<int>? rowid}) {
    return QueueEntriesCompanion(
      queueEntryPublicId: queueEntryPublicId ?? this.queueEntryPublicId,
      eventId: eventId ?? this.eventId,
      publicId: publicId ?? this.publicId,
      voteCount: voteCount ?? this.voteCount,
      scoreReachedAt: scoreReachedAt ?? this.scoreReachedAt,
      suggestedById: suggestedById ?? this.suggestedById,
      viewerHasVoted: viewerHasVoted ?? this.viewerHasVoted,
      isDeleted: isDeleted ?? this.isDeleted,
      fractionalKey: fractionalKey ?? this.fractionalKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueEntryPublicId.present) {
      map['queue_entry_public_id'] = Variable<String>(queueEntryPublicId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (voteCount.present) {
      map['vote_count'] = Variable<String>(
          QueueEntries.$convertervoteCount.toSql(voteCount.value));
    }
    if (scoreReachedAt.present) {
      map['score_reached_at'] = Variable<String>(
          QueueEntries.$converterscoreReachedAt.toSql(scoreReachedAt.value));
    }
    if (suggestedById.present) {
      map['suggested_by_id'] = Variable<String>(
          QueueEntries.$convertersuggestedById.toSql(suggestedById.value));
    }
    if (viewerHasVoted.present) {
      map['viewer_has_voted'] = Variable<bool>(viewerHasVoted.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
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
    return (StringBuffer('QueueEntriesCompanion(')
          ..write('queueEntryPublicId: $queueEntryPublicId, ')
          ..write('eventId: $eventId, ')
          ..write('publicId: $publicId, ')
          ..write('voteCount: $voteCount, ')
          ..write('scoreReachedAt: $scoreReachedAt, ')
          ..write('suggestedById: $suggestedById, ')
          ..write('viewerHasVoted: $viewerHasVoted, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fractionalKey: $fractionalKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class EventViews extends Table with TableInfo<EventViews, EventView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  EventViews(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<EventLifeCycleState, int> status =
      GeneratedColumn<int>('status', aliasedName, false,
              type: DriftSqlType.int,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<EventLifeCycleState>(EventViews.$converterstatus);
  static const VerificationMeta _voteLicenseMeta =
      const VerificationMeta('voteLicense');
  late final GeneratedColumn<String> voteLicense = GeneratedColumn<String>(
      'vote_license', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'everyone\'',
      defaultValue: const CustomExpression('\'everyone\''));
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'0\'',
              defaultValue: const CustomExpression('\'0\''))
          .withConverter<Int64>(EventViews.$convertervoteCount);
  static const VerificationMeta _currentTrackIdMeta =
      const VerificationMeta('currentTrackId');
  late final GeneratedColumn<String> currentTrackId = GeneratedColumn<String>(
      'current_track_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  static const VerificationMeta _isPausedMeta =
      const VerificationMeta('isPaused');
  late final GeneratedColumn<bool> isPaused = GeneratedColumn<bool>(
      'is_paused', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _positionMsMeta =
      const VerificationMeta('positionMs');
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
      'position_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT 0',
      defaultValue: const CustomExpression('0'));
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
          .withConverter<LocalCapabilities>(EventViews.$convertercapabilities);
  @override
  List<GeneratedColumn> get $columns => [
        aggregateId,
        isDeleted,
        status,
        voteLicense,
        voteCount,
        currentTrackId,
        isPaused,
        positionMs,
        isLoading,
        capabilities
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_views';
  @override
  VerificationContext validateIntegrity(Insertable<EventView> instance,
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
    if (data.containsKey('vote_license')) {
      context.handle(
          _voteLicenseMeta,
          voteLicense.isAcceptableOrUnknown(
              data['vote_license']!, _voteLicenseMeta));
    }
    if (data.containsKey('current_track_id')) {
      context.handle(
          _currentTrackIdMeta,
          currentTrackId.isAcceptableOrUnknown(
              data['current_track_id']!, _currentTrackIdMeta));
    }
    if (data.containsKey('is_paused')) {
      context.handle(_isPausedMeta,
          isPaused.isAcceptableOrUnknown(data['is_paused']!, _isPausedMeta));
    }
    if (data.containsKey('position_ms')) {
      context.handle(
          _positionMsMeta,
          positionMs.isAcceptableOrUnknown(
              data['position_ms']!, _positionMsMeta));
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
  EventView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventView(
      aggregateId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aggregate_id'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      status: EventViews.$converterstatus.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}status'])!),
      voteLicense: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_license'])!,
      voteCount: EventViews.$convertervoteCount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
      currentTrackId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}current_track_id'])!,
      isPaused: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_paused'])!,
      positionMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}position_ms'])!,
      isLoading: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_loading'])!,
      capabilities: EventViews.$convertercapabilities.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capabilities'])!),
    );
  }

  @override
  EventViews createAlias(String alias) {
    return EventViews(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EventLifeCycleState, int, int> $converterstatus =
      const EnumIndexConverter<EventLifeCycleState>(EventLifeCycleState.values);
  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  static TypeConverter<LocalCapabilities, String> $convertercapabilities =
      const LocalCapabilitiesConverter();
  @override
  bool get dontWriteConstraints => true;
}

class EventView extends DataClass implements Insertable<EventView> {
  final String aggregateId;
  final bool isDeleted;
  final EventLifeCycleState status;
  final String voteLicense;
  final Int64 voteCount;
  final String currentTrackId;
  final bool isPaused;
  final int positionMs;
  final bool isLoading;
  final LocalCapabilities capabilities;
  const EventView(
      {required this.aggregateId,
      required this.isDeleted,
      required this.status,
      required this.voteLicense,
      required this.voteCount,
      required this.currentTrackId,
      required this.isPaused,
      required this.positionMs,
      required this.isLoading,
      required this.capabilities});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['aggregate_id'] = Variable<String>(aggregateId);
    map['is_deleted'] = Variable<bool>(isDeleted);
    {
      map['status'] = Variable<int>(EventViews.$converterstatus.toSql(status));
    }
    map['vote_license'] = Variable<String>(voteLicense);
    {
      map['vote_count'] =
          Variable<String>(EventViews.$convertervoteCount.toSql(voteCount));
    }
    map['current_track_id'] = Variable<String>(currentTrackId);
    map['is_paused'] = Variable<bool>(isPaused);
    map['position_ms'] = Variable<int>(positionMs);
    map['is_loading'] = Variable<bool>(isLoading);
    {
      map['capabilities'] = Variable<String>(
          EventViews.$convertercapabilities.toSql(capabilities));
    }
    return map;
  }

  EventViewsCompanion toCompanion(bool nullToAbsent) {
    return EventViewsCompanion(
      aggregateId: Value(aggregateId),
      isDeleted: Value(isDeleted),
      status: Value(status),
      voteLicense: Value(voteLicense),
      voteCount: Value(voteCount),
      currentTrackId: Value(currentTrackId),
      isPaused: Value(isPaused),
      positionMs: Value(positionMs),
      isLoading: Value(isLoading),
      capabilities: Value(capabilities),
    );
  }

  factory EventView.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventView(
      aggregateId: serializer.fromJson<String>(json['aggregate_id']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      status: EventViews.$converterstatus
          .fromJson(serializer.fromJson<int>(json['status'])),
      voteLicense: serializer.fromJson<String>(json['vote_license']),
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
      currentTrackId: serializer.fromJson<String>(json['current_track_id']),
      isPaused: serializer.fromJson<bool>(json['is_paused']),
      positionMs: serializer.fromJson<int>(json['position_ms']),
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
          serializer.toJson<int>(EventViews.$converterstatus.toJson(status)),
      'vote_license': serializer.toJson<String>(voteLicense),
      'vote_count': serializer.toJson<Int64>(voteCount),
      'current_track_id': serializer.toJson<String>(currentTrackId),
      'is_paused': serializer.toJson<bool>(isPaused),
      'position_ms': serializer.toJson<int>(positionMs),
      'is_loading': serializer.toJson<bool>(isLoading),
      'capabilities': serializer.toJson<LocalCapabilities>(capabilities),
    };
  }

  EventView copyWith(
          {String? aggregateId,
          bool? isDeleted,
          EventLifeCycleState? status,
          String? voteLicense,
          Int64? voteCount,
          String? currentTrackId,
          bool? isPaused,
          int? positionMs,
          bool? isLoading,
          LocalCapabilities? capabilities}) =>
      EventView(
        aggregateId: aggregateId ?? this.aggregateId,
        isDeleted: isDeleted ?? this.isDeleted,
        status: status ?? this.status,
        voteLicense: voteLicense ?? this.voteLicense,
        voteCount: voteCount ?? this.voteCount,
        currentTrackId: currentTrackId ?? this.currentTrackId,
        isPaused: isPaused ?? this.isPaused,
        positionMs: positionMs ?? this.positionMs,
        isLoading: isLoading ?? this.isLoading,
        capabilities: capabilities ?? this.capabilities,
      );
  EventView copyWithCompanion(EventViewsCompanion data) {
    return EventView(
      aggregateId:
          data.aggregateId.present ? data.aggregateId.value : this.aggregateId,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      status: data.status.present ? data.status.value : this.status,
      voteLicense:
          data.voteLicense.present ? data.voteLicense.value : this.voteLicense,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      currentTrackId: data.currentTrackId.present
          ? data.currentTrackId.value
          : this.currentTrackId,
      isPaused: data.isPaused.present ? data.isPaused.value : this.isPaused,
      positionMs:
          data.positionMs.present ? data.positionMs.value : this.positionMs,
      isLoading: data.isLoading.present ? data.isLoading.value : this.isLoading,
      capabilities: data.capabilities.present
          ? data.capabilities.value
          : this.capabilities,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventView(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('voteLicense: $voteLicense, ')
          ..write('voteCount: $voteCount, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('isPaused: $isPaused, ')
          ..write('positionMs: $positionMs, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(aggregateId, isDeleted, status, voteLicense,
      voteCount, currentTrackId, isPaused, positionMs, isLoading, capabilities);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventView &&
          other.aggregateId == this.aggregateId &&
          other.isDeleted == this.isDeleted &&
          other.status == this.status &&
          other.voteLicense == this.voteLicense &&
          other.voteCount == this.voteCount &&
          other.currentTrackId == this.currentTrackId &&
          other.isPaused == this.isPaused &&
          other.positionMs == this.positionMs &&
          other.isLoading == this.isLoading &&
          other.capabilities == this.capabilities);
}

class EventViewsCompanion extends UpdateCompanion<EventView> {
  final Value<String> aggregateId;
  final Value<bool> isDeleted;
  final Value<EventLifeCycleState> status;
  final Value<String> voteLicense;
  final Value<Int64> voteCount;
  final Value<String> currentTrackId;
  final Value<bool> isPaused;
  final Value<int> positionMs;
  final Value<bool> isLoading;
  final Value<LocalCapabilities> capabilities;
  final Value<int> rowid;
  const EventViewsCompanion({
    this.aggregateId = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.status = const Value.absent(),
    this.voteLicense = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventViewsCompanion.insert({
    required String aggregateId,
    this.isDeleted = const Value.absent(),
    required EventLifeCycleState status,
    this.voteLicense = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.currentTrackId = const Value.absent(),
    this.isPaused = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.isLoading = const Value.absent(),
    this.capabilities = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : aggregateId = Value(aggregateId),
        status = Value(status);
  static Insertable<EventView> custom({
    Expression<String>? aggregateId,
    Expression<bool>? isDeleted,
    Expression<int>? status,
    Expression<String>? voteLicense,
    Expression<String>? voteCount,
    Expression<String>? currentTrackId,
    Expression<bool>? isPaused,
    Expression<int>? positionMs,
    Expression<bool>? isLoading,
    Expression<String>? capabilities,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (aggregateId != null) 'aggregate_id': aggregateId,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (status != null) 'status': status,
      if (voteLicense != null) 'vote_license': voteLicense,
      if (voteCount != null) 'vote_count': voteCount,
      if (currentTrackId != null) 'current_track_id': currentTrackId,
      if (isPaused != null) 'is_paused': isPaused,
      if (positionMs != null) 'position_ms': positionMs,
      if (isLoading != null) 'is_loading': isLoading,
      if (capabilities != null) 'capabilities': capabilities,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventViewsCompanion copyWith(
      {Value<String>? aggregateId,
      Value<bool>? isDeleted,
      Value<EventLifeCycleState>? status,
      Value<String>? voteLicense,
      Value<Int64>? voteCount,
      Value<String>? currentTrackId,
      Value<bool>? isPaused,
      Value<int>? positionMs,
      Value<bool>? isLoading,
      Value<LocalCapabilities>? capabilities,
      Value<int>? rowid}) {
    return EventViewsCompanion(
      aggregateId: aggregateId ?? this.aggregateId,
      isDeleted: isDeleted ?? this.isDeleted,
      status: status ?? this.status,
      voteLicense: voteLicense ?? this.voteLicense,
      voteCount: voteCount ?? this.voteCount,
      currentTrackId: currentTrackId ?? this.currentTrackId,
      isPaused: isPaused ?? this.isPaused,
      positionMs: positionMs ?? this.positionMs,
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
          Variable<int>(EventViews.$converterstatus.toSql(status.value));
    }
    if (voteLicense.present) {
      map['vote_license'] = Variable<String>(voteLicense.value);
    }
    if (voteCount.present) {
      map['vote_count'] = Variable<String>(
          EventViews.$convertervoteCount.toSql(voteCount.value));
    }
    if (currentTrackId.present) {
      map['current_track_id'] = Variable<String>(currentTrackId.value);
    }
    if (isPaused.present) {
      map['is_paused'] = Variable<bool>(isPaused.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (isLoading.present) {
      map['is_loading'] = Variable<bool>(isLoading.value);
    }
    if (capabilities.present) {
      map['capabilities'] = Variable<String>(
          EventViews.$convertercapabilities.toSql(capabilities.value));
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventViewsCompanion(')
          ..write('aggregateId: $aggregateId, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('status: $status, ')
          ..write('voteLicense: $voteLicense, ')
          ..write('voteCount: $voteCount, ')
          ..write('currentTrackId: $currentTrackId, ')
          ..write('isPaused: $isPaused, ')
          ..write('positionMs: $positionMs, ')
          ..write('isLoading: $isLoading, ')
          ..write('capabilities: $capabilities, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class QueueEntryViews extends Table
    with TableInfo<QueueEntryViews, QueueEntryView> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  QueueEntryViews(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _queueEntryPublicIdMeta =
      const VerificationMeta('queueEntryPublicId');
  late final GeneratedColumn<String> queueEntryPublicId =
      GeneratedColumn<String>('queue_entry_public_id', aliasedName, false,
          type: DriftSqlType.string,
          requiredDuringInsert: true,
          $customConstraints: 'NOT NULL PRIMARY KEY');
  static const VerificationMeta _eventIdMeta =
      const VerificationMeta('eventId');
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
      'event_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints:
          'NOT NULL REFERENCES event_views(aggregate_id)ON DELETE CASCADE');
  static const VerificationMeta _publicIdMeta =
      const VerificationMeta('publicId');
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
      'public_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntryViews.$convertervoteCount);
  late final GeneratedColumnWithTypeConverter<Int64, String> scoreReachedAt =
      GeneratedColumn<String>('score_reached_at', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntryViews.$converterscoreReachedAt);
  late final GeneratedColumnWithTypeConverter<Int64, String> suggestedById =
      GeneratedColumn<String>('suggested_by_id', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: true,
              $customConstraints: 'NOT NULL')
          .withConverter<Int64>(QueueEntryViews.$convertersuggestedById);
  static const VerificationMeta _viewerHasVotedMeta =
      const VerificationMeta('viewerHasVoted');
  late final GeneratedColumn<bool> viewerHasVoted = GeneratedColumn<bool>(
      'viewer_has_voted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _isDeletedMeta =
      const VerificationMeta('isDeleted');
  late final GeneratedColumn<bool> isDeleted = GeneratedColumn<bool>(
      'is_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT FALSE',
      defaultValue: const CustomExpression('FALSE'));
  static const VerificationMeta _fractionalKeyMeta =
      const VerificationMeta('fractionalKey');
  late final GeneratedColumn<String> fractionalKey = GeneratedColumn<String>(
      'fractional_key', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: 'NOT NULL DEFAULT \'\'',
      defaultValue: const CustomExpression('\'\''));
  @override
  List<GeneratedColumn> get $columns => [
        queueEntryPublicId,
        eventId,
        publicId,
        voteCount,
        scoreReachedAt,
        suggestedById,
        viewerHasVoted,
        isDeleted,
        fractionalKey
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'queue_entry_views';
  @override
  VerificationContext validateIntegrity(Insertable<QueueEntryView> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('queue_entry_public_id')) {
      context.handle(
          _queueEntryPublicIdMeta,
          queueEntryPublicId.isAcceptableOrUnknown(
              data['queue_entry_public_id']!, _queueEntryPublicIdMeta));
    } else if (isInserting) {
      context.missing(_queueEntryPublicIdMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(_eventIdMeta,
          eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta));
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('public_id')) {
      context.handle(_publicIdMeta,
          publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta));
    } else if (isInserting) {
      context.missing(_publicIdMeta);
    }
    if (data.containsKey('viewer_has_voted')) {
      context.handle(
          _viewerHasVotedMeta,
          viewerHasVoted.isAcceptableOrUnknown(
              data['viewer_has_voted']!, _viewerHasVotedMeta));
    }
    if (data.containsKey('is_deleted')) {
      context.handle(_isDeletedMeta,
          isDeleted.isAcceptableOrUnknown(data['is_deleted']!, _isDeletedMeta));
    }
    if (data.containsKey('fractional_key')) {
      context.handle(
          _fractionalKeyMeta,
          fractionalKey.isAcceptableOrUnknown(
              data['fractional_key']!, _fractionalKeyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {queueEntryPublicId};
  @override
  QueueEntryView map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QueueEntryView(
      queueEntryPublicId: attachedDatabase.typeMapping.read(DriftSqlType.string,
          data['${effectivePrefix}queue_entry_public_id'])!,
      eventId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}event_id'])!,
      publicId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}public_id'])!,
      voteCount: QueueEntryViews.$convertervoteCount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
      scoreReachedAt: QueueEntryViews.$converterscoreReachedAt.fromSql(
          attachedDatabase.typeMapping.read(DriftSqlType.string,
              data['${effectivePrefix}score_reached_at'])!),
      suggestedById: QueueEntryViews.$convertersuggestedById.fromSql(
          attachedDatabase.typeMapping.read(
              DriftSqlType.string, data['${effectivePrefix}suggested_by_id'])!),
      viewerHasVoted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}viewer_has_voted'])!,
      isDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_deleted'])!,
      fractionalKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fractional_key'])!,
    );
  }

  @override
  QueueEntryViews createAlias(String alias) {
    return QueueEntryViews(attachedDatabase, alias);
  }

  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $converterscoreReachedAt =
      const Int64StringConverter();
  static TypeConverter<Int64, String> $convertersuggestedById =
      const Int64StringConverter();
  @override
  bool get dontWriteConstraints => true;
}

class QueueEntryView extends DataClass implements Insertable<QueueEntryView> {
  final String queueEntryPublicId;
  final String eventId;
  final String publicId;
  final Int64 voteCount;
  final Int64 scoreReachedAt;
  final Int64 suggestedById;
  final bool viewerHasVoted;
  final bool isDeleted;
  final String fractionalKey;
  const QueueEntryView(
      {required this.queueEntryPublicId,
      required this.eventId,
      required this.publicId,
      required this.voteCount,
      required this.scoreReachedAt,
      required this.suggestedById,
      required this.viewerHasVoted,
      required this.isDeleted,
      required this.fractionalKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['queue_entry_public_id'] = Variable<String>(queueEntryPublicId);
    map['event_id'] = Variable<String>(eventId);
    map['public_id'] = Variable<String>(publicId);
    {
      map['vote_count'] = Variable<String>(
          QueueEntryViews.$convertervoteCount.toSql(voteCount));
    }
    {
      map['score_reached_at'] = Variable<String>(
          QueueEntryViews.$converterscoreReachedAt.toSql(scoreReachedAt));
    }
    {
      map['suggested_by_id'] = Variable<String>(
          QueueEntryViews.$convertersuggestedById.toSql(suggestedById));
    }
    map['viewer_has_voted'] = Variable<bool>(viewerHasVoted);
    map['is_deleted'] = Variable<bool>(isDeleted);
    map['fractional_key'] = Variable<String>(fractionalKey);
    return map;
  }

  QueueEntryViewsCompanion toCompanion(bool nullToAbsent) {
    return QueueEntryViewsCompanion(
      queueEntryPublicId: Value(queueEntryPublicId),
      eventId: Value(eventId),
      publicId: Value(publicId),
      voteCount: Value(voteCount),
      scoreReachedAt: Value(scoreReachedAt),
      suggestedById: Value(suggestedById),
      viewerHasVoted: Value(viewerHasVoted),
      isDeleted: Value(isDeleted),
      fractionalKey: Value(fractionalKey),
    );
  }

  factory QueueEntryView.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QueueEntryView(
      queueEntryPublicId:
          serializer.fromJson<String>(json['queue_entry_public_id']),
      eventId: serializer.fromJson<String>(json['event_id']),
      publicId: serializer.fromJson<String>(json['public_id']),
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
      scoreReachedAt: serializer.fromJson<Int64>(json['score_reached_at']),
      suggestedById: serializer.fromJson<Int64>(json['suggested_by_id']),
      viewerHasVoted: serializer.fromJson<bool>(json['viewer_has_voted']),
      isDeleted: serializer.fromJson<bool>(json['is_deleted']),
      fractionalKey: serializer.fromJson<String>(json['fractional_key']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'queue_entry_public_id': serializer.toJson<String>(queueEntryPublicId),
      'event_id': serializer.toJson<String>(eventId),
      'public_id': serializer.toJson<String>(publicId),
      'vote_count': serializer.toJson<Int64>(voteCount),
      'score_reached_at': serializer.toJson<Int64>(scoreReachedAt),
      'suggested_by_id': serializer.toJson<Int64>(suggestedById),
      'viewer_has_voted': serializer.toJson<bool>(viewerHasVoted),
      'is_deleted': serializer.toJson<bool>(isDeleted),
      'fractional_key': serializer.toJson<String>(fractionalKey),
    };
  }

  QueueEntryView copyWith(
          {String? queueEntryPublicId,
          String? eventId,
          String? publicId,
          Int64? voteCount,
          Int64? scoreReachedAt,
          Int64? suggestedById,
          bool? viewerHasVoted,
          bool? isDeleted,
          String? fractionalKey}) =>
      QueueEntryView(
        queueEntryPublicId: queueEntryPublicId ?? this.queueEntryPublicId,
        eventId: eventId ?? this.eventId,
        publicId: publicId ?? this.publicId,
        voteCount: voteCount ?? this.voteCount,
        scoreReachedAt: scoreReachedAt ?? this.scoreReachedAt,
        suggestedById: suggestedById ?? this.suggestedById,
        viewerHasVoted: viewerHasVoted ?? this.viewerHasVoted,
        isDeleted: isDeleted ?? this.isDeleted,
        fractionalKey: fractionalKey ?? this.fractionalKey,
      );
  QueueEntryView copyWithCompanion(QueueEntryViewsCompanion data) {
    return QueueEntryView(
      queueEntryPublicId: data.queueEntryPublicId.present
          ? data.queueEntryPublicId.value
          : this.queueEntryPublicId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      scoreReachedAt: data.scoreReachedAt.present
          ? data.scoreReachedAt.value
          : this.scoreReachedAt,
      suggestedById: data.suggestedById.present
          ? data.suggestedById.value
          : this.suggestedById,
      viewerHasVoted: data.viewerHasVoted.present
          ? data.viewerHasVoted.value
          : this.viewerHasVoted,
      isDeleted: data.isDeleted.present ? data.isDeleted.value : this.isDeleted,
      fractionalKey: data.fractionalKey.present
          ? data.fractionalKey.value
          : this.fractionalKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QueueEntryView(')
          ..write('queueEntryPublicId: $queueEntryPublicId, ')
          ..write('eventId: $eventId, ')
          ..write('publicId: $publicId, ')
          ..write('voteCount: $voteCount, ')
          ..write('scoreReachedAt: $scoreReachedAt, ')
          ..write('suggestedById: $suggestedById, ')
          ..write('viewerHasVoted: $viewerHasVoted, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fractionalKey: $fractionalKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      queueEntryPublicId,
      eventId,
      publicId,
      voteCount,
      scoreReachedAt,
      suggestedById,
      viewerHasVoted,
      isDeleted,
      fractionalKey);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QueueEntryView &&
          other.queueEntryPublicId == this.queueEntryPublicId &&
          other.eventId == this.eventId &&
          other.publicId == this.publicId &&
          other.voteCount == this.voteCount &&
          other.scoreReachedAt == this.scoreReachedAt &&
          other.suggestedById == this.suggestedById &&
          other.viewerHasVoted == this.viewerHasVoted &&
          other.isDeleted == this.isDeleted &&
          other.fractionalKey == this.fractionalKey);
}

class QueueEntryViewsCompanion extends UpdateCompanion<QueueEntryView> {
  final Value<String> queueEntryPublicId;
  final Value<String> eventId;
  final Value<String> publicId;
  final Value<Int64> voteCount;
  final Value<Int64> scoreReachedAt;
  final Value<Int64> suggestedById;
  final Value<bool> viewerHasVoted;
  final Value<bool> isDeleted;
  final Value<String> fractionalKey;
  final Value<int> rowid;
  const QueueEntryViewsCompanion({
    this.queueEntryPublicId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.publicId = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.scoreReachedAt = const Value.absent(),
    this.suggestedById = const Value.absent(),
    this.viewerHasVoted = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QueueEntryViewsCompanion.insert({
    required String queueEntryPublicId,
    required String eventId,
    required String publicId,
    required Int64 voteCount,
    required Int64 scoreReachedAt,
    required Int64 suggestedById,
    this.viewerHasVoted = const Value.absent(),
    this.isDeleted = const Value.absent(),
    this.fractionalKey = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : queueEntryPublicId = Value(queueEntryPublicId),
        eventId = Value(eventId),
        publicId = Value(publicId),
        voteCount = Value(voteCount),
        scoreReachedAt = Value(scoreReachedAt),
        suggestedById = Value(suggestedById);
  static Insertable<QueueEntryView> custom({
    Expression<String>? queueEntryPublicId,
    Expression<String>? eventId,
    Expression<String>? publicId,
    Expression<String>? voteCount,
    Expression<String>? scoreReachedAt,
    Expression<String>? suggestedById,
    Expression<bool>? viewerHasVoted,
    Expression<bool>? isDeleted,
    Expression<String>? fractionalKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (queueEntryPublicId != null)
        'queue_entry_public_id': queueEntryPublicId,
      if (eventId != null) 'event_id': eventId,
      if (publicId != null) 'public_id': publicId,
      if (voteCount != null) 'vote_count': voteCount,
      if (scoreReachedAt != null) 'score_reached_at': scoreReachedAt,
      if (suggestedById != null) 'suggested_by_id': suggestedById,
      if (viewerHasVoted != null) 'viewer_has_voted': viewerHasVoted,
      if (isDeleted != null) 'is_deleted': isDeleted,
      if (fractionalKey != null) 'fractional_key': fractionalKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QueueEntryViewsCompanion copyWith(
      {Value<String>? queueEntryPublicId,
      Value<String>? eventId,
      Value<String>? publicId,
      Value<Int64>? voteCount,
      Value<Int64>? scoreReachedAt,
      Value<Int64>? suggestedById,
      Value<bool>? viewerHasVoted,
      Value<bool>? isDeleted,
      Value<String>? fractionalKey,
      Value<int>? rowid}) {
    return QueueEntryViewsCompanion(
      queueEntryPublicId: queueEntryPublicId ?? this.queueEntryPublicId,
      eventId: eventId ?? this.eventId,
      publicId: publicId ?? this.publicId,
      voteCount: voteCount ?? this.voteCount,
      scoreReachedAt: scoreReachedAt ?? this.scoreReachedAt,
      suggestedById: suggestedById ?? this.suggestedById,
      viewerHasVoted: viewerHasVoted ?? this.viewerHasVoted,
      isDeleted: isDeleted ?? this.isDeleted,
      fractionalKey: fractionalKey ?? this.fractionalKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (queueEntryPublicId.present) {
      map['queue_entry_public_id'] = Variable<String>(queueEntryPublicId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (voteCount.present) {
      map['vote_count'] = Variable<String>(
          QueueEntryViews.$convertervoteCount.toSql(voteCount.value));
    }
    if (scoreReachedAt.present) {
      map['score_reached_at'] = Variable<String>(
          QueueEntryViews.$converterscoreReachedAt.toSql(scoreReachedAt.value));
    }
    if (suggestedById.present) {
      map['suggested_by_id'] = Variable<String>(
          QueueEntryViews.$convertersuggestedById.toSql(suggestedById.value));
    }
    if (viewerHasVoted.present) {
      map['viewer_has_voted'] = Variable<bool>(viewerHasVoted.value);
    }
    if (isDeleted.present) {
      map['is_deleted'] = Variable<bool>(isDeleted.value);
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
    return (StringBuffer('QueueEntryViewsCompanion(')
          ..write('queueEntryPublicId: $queueEntryPublicId, ')
          ..write('eventId: $eventId, ')
          ..write('publicId: $publicId, ')
          ..write('voteCount: $voteCount, ')
          ..write('scoreReachedAt: $scoreReachedAt, ')
          ..write('suggestedById: $suggestedById, ')
          ..write('viewerHasVoted: $viewerHasVoted, ')
          ..write('isDeleted: $isDeleted, ')
          ..write('fractionalKey: $fractionalKey, ')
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
      $customConstraints: 'NOT NULL');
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
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'0\'',
              defaultValue: const CustomExpression('\'0\''))
          .withConverter<Int64>(Tracks.$convertervoteCount);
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
        fractionalKey,
        voteCount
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
  Set<GeneratedColumn> get $primaryKey => {playlistId, trackId, fractionalKey};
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
      voteCount: Tracks.$convertervoteCount.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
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
  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  @override
  List<String> get customConstraints =>
      const ['PRIMARY KEY(playlist_id, track_id, fractional_key)'];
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
  final Int64 voteCount;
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
      required this.fractionalKey,
      required this.voteCount});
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
    {
      map['vote_count'] =
          Variable<String>(Tracks.$convertervoteCount.toSql(voteCount));
    }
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
      voteCount: Value(voteCount),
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
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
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
      'vote_count': serializer.toJson<Int64>(voteCount),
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
          String? fractionalKey,
          Int64? voteCount}) =>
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
        voteCount: voteCount ?? this.voteCount,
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
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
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
          ..write('fractionalKey: $fractionalKey, ')
          ..write('voteCount: $voteCount')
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
      fractionalKey,
      voteCount);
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
          other.fractionalKey == this.fractionalKey &&
          other.voteCount == this.voteCount);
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
  final Value<Int64> voteCount;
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
    this.voteCount = const Value.absent(),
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
    this.voteCount = const Value.absent(),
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
    Expression<String>? voteCount,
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
      if (voteCount != null) 'vote_count': voteCount,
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
      Value<Int64>? voteCount,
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
      voteCount: voteCount ?? this.voteCount,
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
    if (voteCount.present) {
      map['vote_count'] =
          Variable<String>(Tracks.$convertervoteCount.toSql(voteCount.value));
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
          ..write('voteCount: $voteCount, ')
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
      $customConstraints: 'NOT NULL');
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
  late final GeneratedColumnWithTypeConverter<Int64, String> voteCount =
      GeneratedColumn<String>('vote_count', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              $customConstraints: 'NOT NULL DEFAULT \'0\'',
              defaultValue: const CustomExpression('\'0\''))
          .withConverter<Int64>(TrackViews.$convertervoteCount);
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
        fractionalKey,
        voteCount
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
  Set<GeneratedColumn> get $primaryKey => {playlistId, trackId, fractionalKey};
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
      voteCount: TrackViews.$convertervoteCount.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vote_count'])!),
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
  static TypeConverter<Int64, String> $convertervoteCount =
      const Int64StringConverter();
  @override
  List<String> get customConstraints =>
      const ['PRIMARY KEY(playlist_id, track_id, fractional_key)'];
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
  final Int64 voteCount;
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
      required this.fractionalKey,
      required this.voteCount});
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
    {
      map['vote_count'] =
          Variable<String>(TrackViews.$convertervoteCount.toSql(voteCount));
    }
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
      voteCount: Value(voteCount),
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
      voteCount: serializer.fromJson<Int64>(json['vote_count']),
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
      'vote_count': serializer.toJson<Int64>(voteCount),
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
          String? fractionalKey,
          Int64? voteCount}) =>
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
        voteCount: voteCount ?? this.voteCount,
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
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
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
          ..write('fractionalKey: $fractionalKey, ')
          ..write('voteCount: $voteCount')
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
      fractionalKey,
      voteCount);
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
          other.fractionalKey == this.fractionalKey &&
          other.voteCount == this.voteCount);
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
  final Value<Int64> voteCount;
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
    this.voteCount = const Value.absent(),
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
    this.voteCount = const Value.absent(),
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
    Expression<String>? voteCount,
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
      if (voteCount != null) 'vote_count': voteCount,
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
      Value<Int64>? voteCount,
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
      voteCount: voteCount ?? this.voteCount,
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
    if (voteCount.present) {
      map['vote_count'] = Variable<String>(
          TrackViews.$convertervoteCount.toSql(voteCount.value));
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
          ..write('voteCount: $voteCount, ')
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
  late final UserViews userViews = UserViews(this);
  late final Users users = Users(this);
  late final Events events = Events(this);
  late final QueueEntries queueEntries = QueueEntries(this);
  late final Index idxQueueEntriesEvent = Index('idx_queue_entries_event',
      'CREATE INDEX idx_queue_entries_event ON queue_entries (event_id)');
  late final EventViews eventViews = EventViews(this);
  late final QueueEntryViews queueEntryViews = QueueEntryViews(this);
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
  Selectable<UserState> getUserById(String aggregateId) {
    return customSelect(
        'SELECT u.aggregate_id AS aggregateId, u.is_deleted AS isDeleted, u.first_name AS firstName, u.last_name AS lastName, u.bio AS bio, u.birth_date AS birthDate, u.city AS city, u.country_code AS countryCode, u.phone_number AS phoneNumber, u.first_name_visibility AS firstNameVisibility, u.last_name_visibility AS lastNameVisibility, u.bio_visibility AS bioVisibility, u.birth_date_visibility AS birthDateVisibility, u.location_visibility AS locationVisibility, u.phone_visibility AS phoneVisibility, u.preferences_visibility AS preferencesVisibility, u.is_loading AS isLoading FROM users AS u WHERE u.aggregate_id = ?1',
        variables: [
          Variable<String>(aggregateId)
        ],
        readsFrom: {
          this.users,
        }).map((QueryRow row) => UserState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          firstName: row.readNullable<String>('firstName'),
          lastName: row.readNullable<String>('lastName'),
          bio: row.readNullable<String>('bio'),
          birthDate: row.readNullable<String>('birthDate'),
          city: row.readNullable<String>('city'),
          countryCode: row.readNullable<String>('countryCode'),
          phoneNumber: row.readNullable<String>('phoneNumber'),
          firstNameVisibility: row.read<String>('firstNameVisibility'),
          lastNameVisibility: row.read<String>('lastNameVisibility'),
          bioVisibility: row.read<String>('bioVisibility'),
          birthDateVisibility: row.read<String>('birthDateVisibility'),
          locationVisibility: row.read<String>('locationVisibility'),
          phoneVisibility: row.read<String>('phoneVisibility'),
          preferencesVisibility: row.read<String>('preferencesVisibility'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Selectable<UserState> getUserViewById(String aggregateId) {
    return customSelect(
        'SELECT u.aggregate_id AS aggregateId, u.is_deleted AS isDeleted, u.first_name AS firstName, u.last_name AS lastName, u.bio AS bio, u.birth_date AS birthDate, u.city AS city, u.country_code AS countryCode, u.phone_number AS phoneNumber, u.first_name_visibility AS firstNameVisibility, u.last_name_visibility AS lastNameVisibility, u.bio_visibility AS bioVisibility, u.birth_date_visibility AS birthDateVisibility, u.location_visibility AS locationVisibility, u.phone_visibility AS phoneVisibility, u.preferences_visibility AS preferencesVisibility, u.is_loading AS isLoading FROM user_views AS u WHERE u.aggregate_id = ?1',
        variables: [
          Variable<String>(aggregateId)
        ],
        readsFrom: {
          this.userViews,
        }).map((QueryRow row) => UserState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          firstName: row.readNullable<String>('firstName'),
          lastName: row.readNullable<String>('lastName'),
          bio: row.readNullable<String>('bio'),
          birthDate: row.readNullable<String>('birthDate'),
          city: row.readNullable<String>('city'),
          countryCode: row.readNullable<String>('countryCode'),
          phoneNumber: row.readNullable<String>('phoneNumber'),
          firstNameVisibility: row.read<String>('firstNameVisibility'),
          lastNameVisibility: row.read<String>('lastNameVisibility'),
          bioVisibility: row.read<String>('bioVisibility'),
          birthDateVisibility: row.read<String>('birthDateVisibility'),
          locationVisibility: row.read<String>('locationVisibility'),
          phoneVisibility: row.read<String>('phoneVisibility'),
          preferencesVisibility: row.read<String>('preferencesVisibility'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Future<int> insertUser(
      String aggregateId,
      bool isDeleted,
      String? firstName,
      String? lastName,
      String? bio,
      String? birthDate,
      String? city,
      String? countryCode,
      String? phoneNumber,
      String firstNameVisibility,
      String lastNameVisibility,
      String bioVisibility,
      String birthDateVisibility,
      String locationVisibility,
      String phoneVisibility,
      String preferencesVisibility,
      bool isLoading) {
    return customInsert(
      'INSERT INTO users (aggregate_id, is_deleted, first_name, last_name, bio, birth_date, city, country_code, phone_number, first_name_visibility, last_name_visibility, bio_visibility, birth_date_visibility, location_visibility, phone_visibility, preferences_visibility, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15, ?16, ?17)',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<String>(firstName),
        Variable<String>(lastName),
        Variable<String>(bio),
        Variable<String>(birthDate),
        Variable<String>(city),
        Variable<String>(countryCode),
        Variable<String>(phoneNumber),
        Variable<String>(firstNameVisibility),
        Variable<String>(lastNameVisibility),
        Variable<String>(bioVisibility),
        Variable<String>(birthDateVisibility),
        Variable<String>(locationVisibility),
        Variable<String>(phoneVisibility),
        Variable<String>(preferencesVisibility),
        Variable<bool>(isLoading)
      ],
      updates: {this.users},
    );
  }

  Future<int> deleteUser(String aggregateId) {
    return customUpdate(
      'DELETE FROM users WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.users},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> updateUserProfile(
      String? firstName,
      String? lastName,
      String? bio,
      String? birthDate,
      String? city,
      String? countryCode,
      String? phoneNumber,
      String firstNameVisibility,
      String lastNameVisibility,
      String bioVisibility,
      String birthDateVisibility,
      String locationVisibility,
      String phoneVisibility,
      String preferencesVisibility,
      String aggregateId) {
    return customUpdate(
      'UPDATE users SET first_name = ?1, last_name = ?2, bio = ?3, birth_date = ?4, city = ?5, country_code = ?6, phone_number = ?7, first_name_visibility = ?8, last_name_visibility = ?9, bio_visibility = ?10, birth_date_visibility = ?11, location_visibility = ?12, phone_visibility = ?13, preferences_visibility = ?14 WHERE aggregate_id = ?15',
      variables: [
        Variable<String>(firstName),
        Variable<String>(lastName),
        Variable<String>(bio),
        Variable<String>(birthDate),
        Variable<String>(city),
        Variable<String>(countryCode),
        Variable<String>(phoneNumber),
        Variable<String>(firstNameVisibility),
        Variable<String>(lastNameVisibility),
        Variable<String>(bioVisibility),
        Variable<String>(birthDateVisibility),
        Variable<String>(locationVisibility),
        Variable<String>(phoneVisibility),
        Variable<String>(preferencesVisibility),
        Variable<String>(aggregateId)
      ],
      updates: {this.users},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> setMusicPreferences(String aggregateId) {
    return customUpdate(
      'UPDATE users SET preferences_visibility = preferences_visibility WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.users},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updateUserCanonicalCapabilities(
      LocalCapabilities capabilities, String aggregateId) {
    return customUpdate(
      'UPDATE users SET capabilities = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<String>(Users.$convertercapabilities.toSql(capabilities)),
        Variable<String>(aggregateId)
      ],
      updates: {this.users},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> clearUserViews() {
    return customUpdate(
      'DELETE FROM user_views',
      variables: [],
      updates: {this.userViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> copyCanonicalUsersToViews() {
    return customInsert(
      'INSERT OR REPLACE INTO user_views (aggregate_id, is_deleted, first_name, last_name, bio, birth_date, city, country_code, phone_number, first_name_visibility, last_name_visibility, bio_visibility, birth_date_visibility, location_visibility, phone_visibility, preferences_visibility, is_loading, capabilities) SELECT aggregate_id, is_deleted, first_name, last_name, bio, birth_date, city, country_code, phone_number, first_name_visibility, last_name_visibility, bio_visibility, birth_date_visibility, location_visibility, phone_visibility, preferences_visibility, is_loading, capabilities FROM users',
      variables: [],
      updates: {this.userViews},
    );
  }

  Future<int> upsertUserView(
      String aggregateId,
      bool isDeleted,
      String? firstName,
      String? lastName,
      String? bio,
      String? birthDate,
      String? city,
      String? countryCode,
      String? phoneNumber,
      String firstNameVisibility,
      String lastNameVisibility,
      String bioVisibility,
      String birthDateVisibility,
      String locationVisibility,
      String phoneVisibility,
      String preferencesVisibility,
      bool isLoading) {
    return customInsert(
      'INSERT INTO user_views (aggregate_id, is_deleted, first_name, last_name, bio, birth_date, city, country_code, phone_number, first_name_visibility, last_name_visibility, bio_visibility, birth_date_visibility, location_visibility, phone_visibility, preferences_visibility, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, ?13, ?14, ?15, ?16, ?17) ON CONFLICT (aggregate_id) DO UPDATE SET is_deleted = excluded.is_deleted, first_name = excluded.first_name, last_name = excluded.last_name, bio = excluded.bio, birth_date = excluded.birth_date, city = excluded.city, country_code = excluded.country_code, phone_number = excluded.phone_number, first_name_visibility = excluded.first_name_visibility, last_name_visibility = excluded.last_name_visibility, bio_visibility = excluded.bio_visibility, birth_date_visibility = excluded.birth_date_visibility, location_visibility = excluded.location_visibility, phone_visibility = excluded.phone_visibility, preferences_visibility = excluded.preferences_visibility, is_loading = excluded.is_loading',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<String>(firstName),
        Variable<String>(lastName),
        Variable<String>(bio),
        Variable<String>(birthDate),
        Variable<String>(city),
        Variable<String>(countryCode),
        Variable<String>(phoneNumber),
        Variable<String>(firstNameVisibility),
        Variable<String>(lastNameVisibility),
        Variable<String>(bioVisibility),
        Variable<String>(birthDateVisibility),
        Variable<String>(locationVisibility),
        Variable<String>(phoneVisibility),
        Variable<String>(preferencesVisibility),
        Variable<bool>(isLoading)
      ],
      updates: {this.userViews},
    );
  }

  Future<int> deleteUserView(String aggregateId) {
    return customUpdate(
      'DELETE FROM user_views WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.userViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> insertEvent(
      String aggregateId,
      bool isDeleted,
      EventLifeCycleState status,
      String voteLicense,
      Int64 voteCount,
      String currentTrackId,
      bool isPaused,
      int positionMs,
      bool isLoading) {
    return customInsert(
      'INSERT INTO events (aggregate_id, is_deleted, status, vote_license, vote_count, current_track_id, is_paused, position_ms, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<int>(Events.$converterstatus.toSql(status)),
        Variable<String>(voteLicense),
        Variable<String>(Events.$convertervoteCount.toSql(voteCount)),
        Variable<String>(currentTrackId),
        Variable<bool>(isPaused),
        Variable<int>(positionMs),
        Variable<bool>(isLoading)
      ],
      updates: {this.events},
    );
  }

  Future<int> updateEventVoteLicense(String newVoteLicense, String eventId) {
    return customUpdate(
      'UPDATE events SET vote_license = ?1 WHERE aggregate_id = ?2',
      variables: [Variable<String>(newVoteLicense), Variable<String>(eventId)],
      updates: {this.events},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updateEventPlayback(
      bool isPaused, int positionMs, String eventId) {
    return customUpdate(
      'UPDATE events SET is_paused = ?1, position_ms = ?2 WHERE aggregate_id = ?3',
      variables: [
        Variable<bool>(isPaused),
        Variable<int>(positionMs),
        Variable<String>(eventId)
      ],
      updates: {this.events},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updateEventCurrentTrack(String currentTrackId, String eventId) {
    return customUpdate(
      'UPDATE events SET current_track_id = ?1 WHERE aggregate_id = ?2',
      variables: [Variable<String>(currentTrackId), Variable<String>(eventId)],
      updates: {this.events},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> updateEventStatus(EventLifeCycleState status, String eventId) {
    return customUpdate(
      'UPDATE events SET status = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<int>(Events.$converterstatus.toSql(status)),
        Variable<String>(eventId)
      ],
      updates: {this.events},
      updateKind: UpdateKind.update,
    );
  }

  Selectable<EventState> getEventById(String eventId) {
    return customSelect(
        'SELECT e.aggregate_id AS aggregateId, e.is_deleted AS isDeleted, e.status AS status, c.barrier AS lamportClock, e.vote_license AS voteLicense, e.vote_count AS voteCount, e.current_track_id AS currentTrackId, e.is_paused AS isPaused, e.position_ms AS positionMs, e.is_loading AS isLoading FROM events AS e INNER JOIN clocks AS c ON c.id =(e.aggregate_id || \':root\')WHERE e.aggregate_id = ?1',
        variables: [
          Variable<String>(eventId)
        ],
        readsFrom: {
          this.events,
          this.clocks,
        }).map((QueryRow row) => EventState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          status: Events.$converterstatus.fromSql(row.read<int>('status')),
          lamportClock: Clocks.$converterbarrier
              .fromSql(row.read<String>('lamportClock')),
          voteLicense: row.read<String>('voteLicense'),
          voteCount:
              Events.$convertervoteCount.fromSql(row.read<String>('voteCount')),
          currentTrackId: row.read<String>('currentTrackId'),
          isPaused: row.read<bool>('isPaused'),
          positionMs: row.read<int>('positionMs'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Future<int> insertQueueEntry(
      String queueEntryPublicId,
      String eventId,
      String publicId,
      Int64 voteCount,
      Int64 scoreReachedAt,
      Int64 suggestedById,
      bool viewerHasVoted,
      bool isDeleted,
      String fractionalKey) {
    return customInsert(
      'INSERT INTO queue_entries (queue_entry_public_id, event_id, public_id, vote_count, score_reached_at, suggested_by_id, viewer_has_voted, is_deleted, fractional_key) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)',
      variables: [
        Variable<String>(queueEntryPublicId),
        Variable<String>(eventId),
        Variable<String>(publicId),
        Variable<String>(QueueEntries.$convertervoteCount.toSql(voteCount)),
        Variable<String>(
            QueueEntries.$converterscoreReachedAt.toSql(scoreReachedAt)),
        Variable<String>(
            QueueEntries.$convertersuggestedById.toSql(suggestedById)),
        Variable<bool>(viewerHasVoted),
        Variable<bool>(isDeleted),
        Variable<String>(fractionalKey)
      ],
      updates: {this.queueEntries},
    );
  }

  Future<int> updateQueueEntryVoteCount(
      Int64 voteCount, String queueEntryPublicId, String eventId) {
    return customUpdate(
      'UPDATE queue_entries SET vote_count = ?1 WHERE queue_entry_public_id = ?2 AND event_id = ?3',
      variables: [
        Variable<String>(QueueEntries.$convertervoteCount.toSql(voteCount)),
        Variable<String>(queueEntryPublicId),
        Variable<String>(eventId)
      ],
      updates: {this.queueEntries},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> removeQueueEntry(String queueEntryPublicId, String eventId) {
    return customUpdate(
      'DELETE FROM queue_entries WHERE queue_entry_public_id = ?1 AND event_id = ?2',
      variables: [
        Variable<String>(queueEntryPublicId),
        Variable<String>(eventId)
      ],
      updates: {this.queueEntries},
      updateKind: UpdateKind.delete,
    );
  }

  Selectable<GetQueueEntriesForEventResult> getQueueEntriesForEvent(
      String eventId) {
    return customSelect(
        'SELECT q.*, c.barrier AS barrier FROM queue_entries AS q INNER JOIN clocks AS c ON c.id =(q.event_id || \':\' || q.queue_entry_public_id)WHERE q.event_id = ?1',
        variables: [
          Variable<String>(eventId)
        ],
        readsFrom: {
          this.clocks,
          this.queueEntries,
        }).map((QueryRow row) => GetQueueEntriesForEventResult(
          queueEntryPublicId: row.read<String>('queue_entry_public_id'),
          eventId: row.read<String>('event_id'),
          publicId: row.read<String>('public_id'),
          voteCount: QueueEntries.$convertervoteCount
              .fromSql(row.read<String>('vote_count')),
          scoreReachedAt: QueueEntries.$converterscoreReachedAt
              .fromSql(row.read<String>('score_reached_at')),
          suggestedById: QueueEntries.$convertersuggestedById
              .fromSql(row.read<String>('suggested_by_id')),
          viewerHasVoted: row.read<bool>('viewer_has_voted'),
          isDeleted: row.read<bool>('is_deleted'),
          fractionalKey: row.read<String>('fractional_key'),
          barrier:
              Clocks.$converterbarrier.fromSql(row.read<String>('barrier')),
        ));
  }

  Selectable<EventState> getEventViewById(String eventId) {
    return customSelect(
        'SELECT ev.aggregate_id AS aggregateId, ev.is_deleted AS isDeleted, ev.status AS status, c.barrier AS lamportClock, ev.vote_license AS voteLicense, ev.vote_count AS voteCount, ev.current_track_id AS currentTrackId, ev.is_paused AS isPaused, ev.position_ms AS positionMs, ev.is_loading AS isLoading FROM event_views AS ev INNER JOIN clocks AS c ON c.id =(ev.aggregate_id || \':root\')WHERE ev.aggregate_id = ?1',
        variables: [
          Variable<String>(eventId)
        ],
        readsFrom: {
          this.eventViews,
          this.clocks,
        }).map((QueryRow row) => EventState.fromDb(
          aggregateId: row.read<String>('aggregateId'),
          isDeleted: row.read<bool>('isDeleted'),
          status: EventViews.$converterstatus.fromSql(row.read<int>('status')),
          lamportClock: Clocks.$converterbarrier
              .fromSql(row.read<String>('lamportClock')),
          voteLicense: row.read<String>('voteLicense'),
          voteCount: EventViews.$convertervoteCount
              .fromSql(row.read<String>('voteCount')),
          currentTrackId: row.read<String>('currentTrackId'),
          isPaused: row.read<bool>('isPaused'),
          positionMs: row.read<int>('positionMs'),
          isLoading: row.read<bool>('isLoading'),
        ));
  }

  Selectable<GetQueueEntryViewsForEventResult> getQueueEntryViewsForEvent(
      String eventId) {
    return customSelect(
        'SELECT qv.*, c.barrier AS barrier FROM queue_entry_views AS qv INNER JOIN clocks AS c ON c.id =(qv.event_id || \':\' || qv.queue_entry_public_id)WHERE qv.event_id = ?1',
        variables: [
          Variable<String>(eventId)
        ],
        readsFrom: {
          this.clocks,
          this.queueEntryViews,
        }).map((QueryRow row) => GetQueueEntryViewsForEventResult(
          queueEntryPublicId: row.read<String>('queue_entry_public_id'),
          eventId: row.read<String>('event_id'),
          publicId: row.read<String>('public_id'),
          voteCount: QueueEntryViews.$convertervoteCount
              .fromSql(row.read<String>('vote_count')),
          scoreReachedAt: QueueEntryViews.$converterscoreReachedAt
              .fromSql(row.read<String>('score_reached_at')),
          suggestedById: QueueEntryViews.$convertersuggestedById
              .fromSql(row.read<String>('suggested_by_id')),
          viewerHasVoted: row.read<bool>('viewer_has_voted'),
          isDeleted: row.read<bool>('is_deleted'),
          fractionalKey: row.read<String>('fractional_key'),
          barrier:
              Clocks.$converterbarrier.fromSql(row.read<String>('barrier')),
        ));
  }

  Future<int> clearEventViews() {
    return customUpdate(
      'DELETE FROM event_views',
      variables: [],
      updates: {this.eventViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> clearQueueEntryViews() {
    return customUpdate(
      'DELETE FROM queue_entry_views',
      variables: [],
      updates: {this.queueEntryViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> copyCanonicalEventsToViews() {
    return customInsert(
      'INSERT INTO event_views (aggregate_id, is_deleted, status, vote_license, vote_count, current_track_id, is_paused, position_ms, is_loading, capabilities) SELECT aggregate_id, is_deleted, status, vote_license, vote_count, current_track_id, is_paused, position_ms, is_loading, capabilities FROM events',
      variables: [],
      updates: {this.eventViews},
    );
  }

  Future<int> copyCanonicalQueueEntriesToViews() {
    return customInsert(
      'INSERT INTO queue_entry_views (queue_entry_public_id, event_id, public_id, vote_count, score_reached_at, suggested_by_id, viewer_has_voted, is_deleted, fractional_key) SELECT queue_entry_public_id, event_id, public_id, vote_count, score_reached_at, suggested_by_id, viewer_has_voted, is_deleted, fractional_key FROM queue_entries',
      variables: [],
      updates: {this.queueEntryViews},
    );
  }

  Future<int> upsertEventView(
      String aggregateId,
      bool isDeleted,
      EventLifeCycleState status,
      String voteLicense,
      Int64 voteCount,
      String currentTrackId,
      bool isPaused,
      int positionMs,
      bool isLoading) {
    return customInsert(
      'INSERT INTO event_views (aggregate_id, is_deleted, status, vote_license, vote_count, current_track_id, is_paused, position_ms, is_loading) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9) ON CONFLICT (aggregate_id) DO UPDATE SET is_deleted = excluded.is_deleted, status = excluded.status, vote_license = excluded.vote_license, vote_count = excluded.vote_count, current_track_id = excluded.current_track_id, is_paused = excluded.is_paused, position_ms = excluded.position_ms, is_loading = excluded.is_loading',
      variables: [
        Variable<String>(aggregateId),
        Variable<bool>(isDeleted),
        Variable<int>(EventViews.$converterstatus.toSql(status)),
        Variable<String>(voteLicense),
        Variable<String>(EventViews.$convertervoteCount.toSql(voteCount)),
        Variable<String>(currentTrackId),
        Variable<bool>(isPaused),
        Variable<int>(positionMs),
        Variable<bool>(isLoading)
      ],
      updates: {this.eventViews},
    );
  }

  Future<int> deleteQueueEntryViewsForEvent(String eventId) {
    return customUpdate(
      'DELETE FROM queue_entry_views WHERE event_id = ?1',
      variables: [Variable<String>(eventId)],
      updates: {this.queueEntryViews},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> insertQueueEntryView(
      String queueEntryPublicId,
      String eventId,
      String publicId,
      Int64 voteCount,
      Int64 scoreReachedAt,
      Int64 suggestedById,
      bool viewerHasVoted,
      bool isDeleted,
      String fractionalKey) {
    return customInsert(
      'INSERT INTO queue_entry_views (queue_entry_public_id, event_id, public_id, vote_count, score_reached_at, suggested_by_id, viewer_has_voted, is_deleted, fractional_key) VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9)',
      variables: [
        Variable<String>(queueEntryPublicId),
        Variable<String>(eventId),
        Variable<String>(publicId),
        Variable<String>(QueueEntryViews.$convertervoteCount.toSql(voteCount)),
        Variable<String>(
            QueueEntryViews.$converterscoreReachedAt.toSql(scoreReachedAt)),
        Variable<String>(
            QueueEntryViews.$convertersuggestedById.toSql(suggestedById)),
        Variable<bool>(viewerHasVoted),
        Variable<bool>(isDeleted),
        Variable<String>(fractionalKey)
      ],
      updates: {this.queueEntryViews},
    );
  }

  Future<int> updateEventCanonicalCapabilities(
      LocalCapabilities capabilities, String aggregateId) {
    return customUpdate(
      'UPDATE events SET capabilities = ?1 WHERE aggregate_id = ?2',
      variables: [
        Variable<String>(Events.$convertercapabilities.toSql(capabilities)),
        Variable<String>(aggregateId)
      ],
      updates: {this.events},
      updateKind: UpdateKind.update,
    );
  }

  Future<int> deleteEvent(String aggregateId) {
    return customUpdate(
      'DELETE FROM events WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.events},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> deleteEventView(String aggregateId) {
    return customUpdate(
      'DELETE FROM event_views WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.eventViews},
      updateKind: UpdateKind.delete,
    );
  }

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
          voteCount: Tracks.$convertervoteCount
              .fromSql(row.read<String>('vote_count')),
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
          voteCount: TrackViews.$convertervoteCount
              .fromSql(row.read<String>('vote_count')),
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

  Future<int> updatePlaylistCanonicalCapabilities(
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

  Future<int> deletePlaylist(String aggregateId) {
    return customUpdate(
      'DELETE FROM playlists WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.playlists},
      updateKind: UpdateKind.delete,
    );
  }

  Future<int> deletePlaylistView(String aggregateId) {
    return customUpdate(
      'DELETE FROM playlist_views WHERE aggregate_id = ?1',
      variables: [Variable<String>(aggregateId)],
      updates: {this.playlistViews},
      updateKind: UpdateKind.delete,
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
        userViews,
        users,
        events,
        queueEntries,
        idxQueueEntriesEvent,
        eventViews,
        queueEntryViews,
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
            on: TableUpdateQuery.onTableName('events',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('queue_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('event_views',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('queue_entry_views', kind: UpdateKind.delete),
            ],
          ),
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
typedef $UserViewsCreateCompanionBuilder = UserViewsCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  Value<String?> firstName,
  Value<String?> lastName,
  Value<String?> bio,
  Value<String?> birthDate,
  Value<String?> city,
  Value<String?> countryCode,
  Value<String?> phoneNumber,
  Value<String> firstNameVisibility,
  Value<String> lastNameVisibility,
  Value<String> bioVisibility,
  Value<String> birthDateVisibility,
  Value<String> locationVisibility,
  Value<String> phoneVisibility,
  Value<String> preferencesVisibility,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $UserViewsUpdateCompanionBuilder = UserViewsCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<String?> firstName,
  Value<String?> lastName,
  Value<String?> bio,
  Value<String?> birthDate,
  Value<String?> city,
  Value<String?> countryCode,
  Value<String?> phoneNumber,
  Value<String> firstNameVisibility,
  Value<String> lastNameVisibility,
  Value<String> bioVisibility,
  Value<String> birthDateVisibility,
  Value<String> locationVisibility,
  Value<String> phoneVisibility,
  Value<String> preferencesVisibility,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

class $UserViewsFilterComposer extends Composer<_$AppDatabase, UserViews> {
  $UserViewsFilterComposer({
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

  ColumnFilters<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $UserViewsOrderingComposer extends Composer<_$AppDatabase, UserViews> {
  $UserViewsOrderingComposer({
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

  ColumnOrderings<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $UserViewsAnnotationComposer extends Composer<_$AppDatabase, UserViews> {
  $UserViewsAnnotationComposer({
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

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility, builder: (column) => column);

  GeneratedColumn<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility, builder: (column) => column);

  GeneratedColumn<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility, builder: (column) => column);

  GeneratedColumn<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility, builder: (column) => column);

  GeneratedColumn<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility, builder: (column) => column);

  GeneratedColumn<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility, builder: (column) => column);

  GeneratedColumn<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);
}

class $UserViewsTableManager extends RootTableManager<
    _$AppDatabase,
    UserViews,
    UserView,
    $UserViewsFilterComposer,
    $UserViewsOrderingComposer,
    $UserViewsAnnotationComposer,
    $UserViewsCreateCompanionBuilder,
    $UserViewsUpdateCompanionBuilder,
    (UserView, BaseReferences<_$AppDatabase, UserViews, UserView>),
    UserView,
    PrefetchHooks Function()> {
  $UserViewsTableManager(_$AppDatabase db, UserViews table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UserViewsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UserViewsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UserViewsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> firstName = const Value.absent(),
            Value<String?> lastName = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> birthDate = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String> firstNameVisibility = const Value.absent(),
            Value<String> lastNameVisibility = const Value.absent(),
            Value<String> bioVisibility = const Value.absent(),
            Value<String> birthDateVisibility = const Value.absent(),
            Value<String> locationVisibility = const Value.absent(),
            Value<String> phoneVisibility = const Value.absent(),
            Value<String> preferencesVisibility = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserViewsCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            firstName: firstName,
            lastName: lastName,
            bio: bio,
            birthDate: birthDate,
            city: city,
            countryCode: countryCode,
            phoneNumber: phoneNumber,
            firstNameVisibility: firstNameVisibility,
            lastNameVisibility: lastNameVisibility,
            bioVisibility: bioVisibility,
            birthDateVisibility: birthDateVisibility,
            locationVisibility: locationVisibility,
            phoneVisibility: phoneVisibility,
            preferencesVisibility: preferencesVisibility,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> firstName = const Value.absent(),
            Value<String?> lastName = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> birthDate = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String> firstNameVisibility = const Value.absent(),
            Value<String> lastNameVisibility = const Value.absent(),
            Value<String> bioVisibility = const Value.absent(),
            Value<String> birthDateVisibility = const Value.absent(),
            Value<String> locationVisibility = const Value.absent(),
            Value<String> phoneVisibility = const Value.absent(),
            Value<String> preferencesVisibility = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UserViewsCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            firstName: firstName,
            lastName: lastName,
            bio: bio,
            birthDate: birthDate,
            city: city,
            countryCode: countryCode,
            phoneNumber: phoneNumber,
            firstNameVisibility: firstNameVisibility,
            lastNameVisibility: lastNameVisibility,
            bioVisibility: bioVisibility,
            birthDateVisibility: birthDateVisibility,
            locationVisibility: locationVisibility,
            phoneVisibility: phoneVisibility,
            preferencesVisibility: preferencesVisibility,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<UserViews, UserView>(table),
                    BaseReferences<_$AppDatabase, UserViews, UserView>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $UserViewsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    UserViews,
    UserView,
    $UserViewsFilterComposer,
    $UserViewsOrderingComposer,
    $UserViewsAnnotationComposer,
    $UserViewsCreateCompanionBuilder,
    $UserViewsUpdateCompanionBuilder,
    (UserView, BaseReferences<_$AppDatabase, UserViews, UserView>),
    UserView,
    PrefetchHooks Function()>;
typedef $UsersCreateCompanionBuilder = UsersCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  Value<String?> firstName,
  Value<String?> lastName,
  Value<String?> bio,
  Value<String?> birthDate,
  Value<String?> city,
  Value<String?> countryCode,
  Value<String?> phoneNumber,
  Value<String> firstNameVisibility,
  Value<String> lastNameVisibility,
  Value<String> bioVisibility,
  Value<String> birthDateVisibility,
  Value<String> locationVisibility,
  Value<String> phoneVisibility,
  Value<String> preferencesVisibility,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $UsersUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<String?> firstName,
  Value<String?> lastName,
  Value<String?> bio,
  Value<String?> birthDate,
  Value<String?> city,
  Value<String?> countryCode,
  Value<String?> phoneNumber,
  Value<String> firstNameVisibility,
  Value<String> lastNameVisibility,
  Value<String> bioVisibility,
  Value<String> birthDateVisibility,
  Value<String> locationVisibility,
  Value<String> phoneVisibility,
  Value<String> preferencesVisibility,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

class $UsersFilterComposer extends Composer<_$AppDatabase, Users> {
  $UsersFilterComposer({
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

  ColumnFilters<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));
}

class $UsersOrderingComposer extends Composer<_$AppDatabase, Users> {
  $UsersOrderingComposer({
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

  ColumnOrderings<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bio => $composableBuilder(
      column: $table.bio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get birthDate => $composableBuilder(
      column: $table.birthDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get city => $composableBuilder(
      column: $table.city, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $UsersAnnotationComposer extends Composer<_$AppDatabase, Users> {
  $UsersAnnotationComposer({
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

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<String> get bio =>
      $composableBuilder(column: $table.bio, builder: (column) => column);

  GeneratedColumn<String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
      column: $table.phoneNumber, builder: (column) => column);

  GeneratedColumn<String> get firstNameVisibility => $composableBuilder(
      column: $table.firstNameVisibility, builder: (column) => column);

  GeneratedColumn<String> get lastNameVisibility => $composableBuilder(
      column: $table.lastNameVisibility, builder: (column) => column);

  GeneratedColumn<String> get bioVisibility => $composableBuilder(
      column: $table.bioVisibility, builder: (column) => column);

  GeneratedColumn<String> get birthDateVisibility => $composableBuilder(
      column: $table.birthDateVisibility, builder: (column) => column);

  GeneratedColumn<String> get locationVisibility => $composableBuilder(
      column: $table.locationVisibility, builder: (column) => column);

  GeneratedColumn<String> get phoneVisibility => $composableBuilder(
      column: $table.phoneVisibility, builder: (column) => column);

  GeneratedColumn<String> get preferencesVisibility => $composableBuilder(
      column: $table.preferencesVisibility, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);
}

class $UsersTableManager extends RootTableManager<
    _$AppDatabase,
    Users,
    User,
    $UsersFilterComposer,
    $UsersOrderingComposer,
    $UsersAnnotationComposer,
    $UsersCreateCompanionBuilder,
    $UsersUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, Users, User>),
    User,
    PrefetchHooks Function()> {
  $UsersTableManager(_$AppDatabase db, Users table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $UsersFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $UsersOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $UsersAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> firstName = const Value.absent(),
            Value<String?> lastName = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> birthDate = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String> firstNameVisibility = const Value.absent(),
            Value<String> lastNameVisibility = const Value.absent(),
            Value<String> bioVisibility = const Value.absent(),
            Value<String> birthDateVisibility = const Value.absent(),
            Value<String> locationVisibility = const Value.absent(),
            Value<String> phoneVisibility = const Value.absent(),
            Value<String> preferencesVisibility = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            firstName: firstName,
            lastName: lastName,
            bio: bio,
            birthDate: birthDate,
            city: city,
            countryCode: countryCode,
            phoneNumber: phoneNumber,
            firstNameVisibility: firstNameVisibility,
            lastNameVisibility: lastNameVisibility,
            bioVisibility: bioVisibility,
            birthDateVisibility: birthDateVisibility,
            locationVisibility: locationVisibility,
            phoneVisibility: phoneVisibility,
            preferencesVisibility: preferencesVisibility,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            Value<String?> firstName = const Value.absent(),
            Value<String?> lastName = const Value.absent(),
            Value<String?> bio = const Value.absent(),
            Value<String?> birthDate = const Value.absent(),
            Value<String?> city = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<String?> phoneNumber = const Value.absent(),
            Value<String> firstNameVisibility = const Value.absent(),
            Value<String> lastNameVisibility = const Value.absent(),
            Value<String> bioVisibility = const Value.absent(),
            Value<String> birthDateVisibility = const Value.absent(),
            Value<String> locationVisibility = const Value.absent(),
            Value<String> phoneVisibility = const Value.absent(),
            Value<String> preferencesVisibility = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UsersCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            firstName: firstName,
            lastName: lastName,
            bio: bio,
            birthDate: birthDate,
            city: city,
            countryCode: countryCode,
            phoneNumber: phoneNumber,
            firstNameVisibility: firstNameVisibility,
            lastNameVisibility: lastNameVisibility,
            bioVisibility: bioVisibility,
            birthDateVisibility: birthDateVisibility,
            locationVisibility: locationVisibility,
            phoneVisibility: phoneVisibility,
            preferencesVisibility: preferencesVisibility,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Users, User>(table),
                    BaseReferences<_$AppDatabase, Users, User>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $UsersProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Users,
    User,
    $UsersFilterComposer,
    $UsersOrderingComposer,
    $UsersAnnotationComposer,
    $UsersCreateCompanionBuilder,
    $UsersUpdateCompanionBuilder,
    (User, BaseReferences<_$AppDatabase, Users, User>),
    User,
    PrefetchHooks Function()>;
typedef $EventsCreateCompanionBuilder = EventsCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  required EventLifeCycleState status,
  Value<String> voteLicense,
  Value<Int64> voteCount,
  Value<String> currentTrackId,
  Value<bool> isPaused,
  Value<int> positionMs,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $EventsUpdateCompanionBuilder = EventsCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<EventLifeCycleState> status,
  Value<String> voteLicense,
  Value<Int64> voteCount,
  Value<String> currentTrackId,
  Value<bool> isPaused,
  Value<int> positionMs,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

final class $EventsReferences
    extends BaseReferences<_$AppDatabase, Events, Event> {
  $EventsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<QueueEntries, List<QueueEntryData>>
      _queueEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.queueEntries,
              aliasName: 'events__aggregate_id__queue_entries__event_id');

  $QueueEntriesProcessedTableManager get queueEntriesRefs {
    final manager = $QueueEntriesTableManager($_db, $_db.queueEntries).filter(
        (f) => f.eventId.aggregateId
            .sqlEquals($_itemColumn<String>('aggregate_id')!));

    final cache = $_typedResult.readTableOrNull(_queueEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $EventsFilterComposer extends Composer<_$AppDatabase, Events> {
  $EventsFilterComposer({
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

  ColumnWithTypeConverterFilters<EventLifeCycleState, EventLifeCycleState, int>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPaused => $composableBuilder(
      column: $table.isPaused, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  Expression<bool> queueEntriesRefs(
      Expression<bool> Function($QueueEntriesFilterComposer f) f) {
    final $QueueEntriesFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.queueEntries,
        getReferencedColumn: (t) => t.eventId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $QueueEntriesFilterComposer(
              $db: $db,
              $table: $db.queueEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $EventsOrderingComposer extends Composer<_$AppDatabase, Events> {
  $EventsOrderingComposer({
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

  ColumnOrderings<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPaused => $composableBuilder(
      column: $table.isPaused, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $EventsAnnotationComposer extends Composer<_$AppDatabase, Events> {
  $EventsAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<EventLifeCycleState, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumn<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId, builder: (column) => column);

  GeneratedColumn<bool> get isPaused =>
      $composableBuilder(column: $table.isPaused, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);

  Expression<T> queueEntriesRefs<T extends Object>(
      Expression<T> Function($QueueEntriesAnnotationComposer a) f) {
    final $QueueEntriesAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.queueEntries,
        getReferencedColumn: (t) => t.eventId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $QueueEntriesAnnotationComposer(
              $db: $db,
              $table: $db.queueEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $EventsTableManager extends RootTableManager<
    _$AppDatabase,
    Events,
    Event,
    $EventsFilterComposer,
    $EventsOrderingComposer,
    $EventsAnnotationComposer,
    $EventsCreateCompanionBuilder,
    $EventsUpdateCompanionBuilder,
    (Event, $EventsReferences),
    Event,
    PrefetchHooks Function({bool queueEntriesRefs})> {
  $EventsTableManager(_$AppDatabase db, Events table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<EventLifeCycleState> status = const Value.absent(),
            Value<String> voteLicense = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<String> currentTrackId = const Value.absent(),
            Value<bool> isPaused = const Value.absent(),
            Value<int> positionMs = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EventsCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            voteLicense: voteLicense,
            voteCount: voteCount,
            currentTrackId: currentTrackId,
            isPaused: isPaused,
            positionMs: positionMs,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            required EventLifeCycleState status,
            Value<String> voteLicense = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<String> currentTrackId = const Value.absent(),
            Value<bool> isPaused = const Value.absent(),
            Value<int> positionMs = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EventsCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            voteLicense: voteLicense,
            voteCount: voteCount,
            currentTrackId: currentTrackId,
            isPaused: isPaused,
            positionMs: positionMs,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Events, Event>(table),
                    $EventsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({queueEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (queueEntriesRefs) db.queueEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (queueEntriesRefs)
                    await $_getPrefetchedData<Event, Events, QueueEntryData>(
                        currentTable: table,
                        referencedTable:
                            $EventsReferences._queueEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $EventsReferences(db, table, p0).queueEntriesRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.eventId == item.aggregateId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $EventsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Events,
    Event,
    $EventsFilterComposer,
    $EventsOrderingComposer,
    $EventsAnnotationComposer,
    $EventsCreateCompanionBuilder,
    $EventsUpdateCompanionBuilder,
    (Event, $EventsReferences),
    Event,
    PrefetchHooks Function({bool queueEntriesRefs})>;
typedef $QueueEntriesCreateCompanionBuilder = QueueEntriesCompanion Function({
  required String queueEntryPublicId,
  required String eventId,
  required String publicId,
  required Int64 voteCount,
  required Int64 scoreReachedAt,
  required Int64 suggestedById,
  Value<bool> viewerHasVoted,
  Value<bool> isDeleted,
  Value<String> fractionalKey,
  Value<int> rowid,
});
typedef $QueueEntriesUpdateCompanionBuilder = QueueEntriesCompanion Function({
  Value<String> queueEntryPublicId,
  Value<String> eventId,
  Value<String> publicId,
  Value<Int64> voteCount,
  Value<Int64> scoreReachedAt,
  Value<Int64> suggestedById,
  Value<bool> viewerHasVoted,
  Value<bool> isDeleted,
  Value<String> fractionalKey,
  Value<int> rowid,
});

final class $QueueEntriesReferences
    extends BaseReferences<_$AppDatabase, QueueEntries, QueueEntryData> {
  $QueueEntriesReferences(super.$_db, super.$_table, super.$_typedResult);

  static Events _eventIdTable(_$AppDatabase db) =>
      db.events.createAlias('queue_entries__event_id__events__aggregate_id');

  $EventsProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $EventsTableManager($_db, $_db.events)
        .filter((f) => f.aggregateId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $QueueEntriesFilterComposer
    extends Composer<_$AppDatabase, QueueEntries> {
  $QueueEntriesFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get publicId => $composableBuilder(
      column: $table.publicId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get scoreReachedAt =>
      $composableBuilder(
          column: $table.scoreReachedAt,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get suggestedById =>
      $composableBuilder(
          column: $table.suggestedById,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => ColumnFilters(column));

  $EventsFilterComposer get eventId {
    final $EventsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.events,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventsFilterComposer(
              $db: $db,
              $table: $db.events,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntriesOrderingComposer
    extends Composer<_$AppDatabase, QueueEntries> {
  $QueueEntriesOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get publicId => $composableBuilder(
      column: $table.publicId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scoreReachedAt => $composableBuilder(
      column: $table.scoreReachedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get suggestedById => $composableBuilder(
      column: $table.suggestedById,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey,
      builder: (column) => ColumnOrderings(column));

  $EventsOrderingComposer get eventId {
    final $EventsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.events,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventsOrderingComposer(
              $db: $db,
              $table: $db.events,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntriesAnnotationComposer
    extends Composer<_$AppDatabase, QueueEntries> {
  $QueueEntriesAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId, builder: (column) => column);

  GeneratedColumn<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get scoreReachedAt =>
      $composableBuilder(
          column: $table.scoreReachedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get suggestedById =>
      $composableBuilder(
          column: $table.suggestedById, builder: (column) => column);

  GeneratedColumn<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => column);

  $EventsAnnotationComposer get eventId {
    final $EventsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.events,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventsAnnotationComposer(
              $db: $db,
              $table: $db.events,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntriesTableManager extends RootTableManager<
    _$AppDatabase,
    QueueEntries,
    QueueEntryData,
    $QueueEntriesFilterComposer,
    $QueueEntriesOrderingComposer,
    $QueueEntriesAnnotationComposer,
    $QueueEntriesCreateCompanionBuilder,
    $QueueEntriesUpdateCompanionBuilder,
    (QueueEntryData, $QueueEntriesReferences),
    QueueEntryData,
    PrefetchHooks Function({bool eventId})> {
  $QueueEntriesTableManager(_$AppDatabase db, QueueEntries table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QueueEntriesFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QueueEntriesOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QueueEntriesAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> queueEntryPublicId = const Value.absent(),
            Value<String> eventId = const Value.absent(),
            Value<String> publicId = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<Int64> scoreReachedAt = const Value.absent(),
            Value<Int64> suggestedById = const Value.absent(),
            Value<bool> viewerHasVoted = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QueueEntriesCompanion(
            queueEntryPublicId: queueEntryPublicId,
            eventId: eventId,
            publicId: publicId,
            voteCount: voteCount,
            scoreReachedAt: scoreReachedAt,
            suggestedById: suggestedById,
            viewerHasVoted: viewerHasVoted,
            isDeleted: isDeleted,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String queueEntryPublicId,
            required String eventId,
            required String publicId,
            required Int64 voteCount,
            required Int64 scoreReachedAt,
            required Int64 suggestedById,
            Value<bool> viewerHasVoted = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QueueEntriesCompanion.insert(
            queueEntryPublicId: queueEntryPublicId,
            eventId: eventId,
            publicId: publicId,
            voteCount: voteCount,
            scoreReachedAt: scoreReachedAt,
            suggestedById: suggestedById,
            viewerHasVoted: viewerHasVoted,
            isDeleted: isDeleted,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<QueueEntries, QueueEntryData>(table),
                    $QueueEntriesReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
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
                if (eventId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.eventId,
                    referencedTable: $QueueEntriesReferences._eventIdTable(db),
                    referencedColumn:
                        $QueueEntriesReferences._eventIdTable(db).aggregateId,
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

typedef $QueueEntriesProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    QueueEntries,
    QueueEntryData,
    $QueueEntriesFilterComposer,
    $QueueEntriesOrderingComposer,
    $QueueEntriesAnnotationComposer,
    $QueueEntriesCreateCompanionBuilder,
    $QueueEntriesUpdateCompanionBuilder,
    (QueueEntryData, $QueueEntriesReferences),
    QueueEntryData,
    PrefetchHooks Function({bool eventId})>;
typedef $EventViewsCreateCompanionBuilder = EventViewsCompanion Function({
  required String aggregateId,
  Value<bool> isDeleted,
  required EventLifeCycleState status,
  Value<String> voteLicense,
  Value<Int64> voteCount,
  Value<String> currentTrackId,
  Value<bool> isPaused,
  Value<int> positionMs,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});
typedef $EventViewsUpdateCompanionBuilder = EventViewsCompanion Function({
  Value<String> aggregateId,
  Value<bool> isDeleted,
  Value<EventLifeCycleState> status,
  Value<String> voteLicense,
  Value<Int64> voteCount,
  Value<String> currentTrackId,
  Value<bool> isPaused,
  Value<int> positionMs,
  Value<bool> isLoading,
  Value<LocalCapabilities> capabilities,
  Value<int> rowid,
});

final class $EventViewsReferences
    extends BaseReferences<_$AppDatabase, EventViews, EventView> {
  $EventViewsReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<QueueEntryViews, List<QueueEntryView>>
      _queueEntryViewsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.queueEntryViews,
              aliasName:
                  'event_views__aggregate_id__queue_entry_views__event_id');

  $QueueEntryViewsProcessedTableManager get queueEntryViewsRefs {
    final manager = $QueueEntryViewsTableManager($_db, $_db.queueEntryViews)
        .filter((f) => f.eventId.aggregateId
            .sqlEquals($_itemColumn<String>('aggregate_id')!));

    final cache =
        $_typedResult.readTableOrNull(_queueEntryViewsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $EventViewsFilterComposer extends Composer<_$AppDatabase, EventViews> {
  $EventViewsFilterComposer({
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

  ColumnWithTypeConverterFilters<EventLifeCycleState, EventLifeCycleState, int>
      get status => $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isPaused => $composableBuilder(
      column: $table.isPaused, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<LocalCapabilities, LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  Expression<bool> queueEntryViewsRefs(
      Expression<bool> Function($QueueEntryViewsFilterComposer f) f) {
    final $QueueEntryViewsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.queueEntryViews,
        getReferencedColumn: (t) => t.eventId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $QueueEntryViewsFilterComposer(
              $db: $db,
              $table: $db.queueEntryViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $EventViewsOrderingComposer extends Composer<_$AppDatabase, EventViews> {
  $EventViewsOrderingComposer({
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

  ColumnOrderings<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isPaused => $composableBuilder(
      column: $table.isPaused, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLoading => $composableBuilder(
      column: $table.isLoading, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get capabilities => $composableBuilder(
      column: $table.capabilities,
      builder: (column) => ColumnOrderings(column));
}

class $EventViewsAnnotationComposer
    extends Composer<_$AppDatabase, EventViews> {
  $EventViewsAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<EventLifeCycleState, int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get voteLicense => $composableBuilder(
      column: $table.voteLicense, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumn<String> get currentTrackId => $composableBuilder(
      column: $table.currentTrackId, builder: (column) => column);

  GeneratedColumn<bool> get isPaused =>
      $composableBuilder(column: $table.isPaused, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
      column: $table.positionMs, builder: (column) => column);

  GeneratedColumn<bool> get isLoading =>
      $composableBuilder(column: $table.isLoading, builder: (column) => column);

  GeneratedColumnWithTypeConverter<LocalCapabilities, String>
      get capabilities => $composableBuilder(
          column: $table.capabilities, builder: (column) => column);

  Expression<T> queueEntryViewsRefs<T extends Object>(
      Expression<T> Function($QueueEntryViewsAnnotationComposer a) f) {
    final $QueueEntryViewsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.aggregateId,
        referencedTable: $db.queueEntryViews,
        getReferencedColumn: (t) => t.eventId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $QueueEntryViewsAnnotationComposer(
              $db: $db,
              $table: $db.queueEntryViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $EventViewsTableManager extends RootTableManager<
    _$AppDatabase,
    EventViews,
    EventView,
    $EventViewsFilterComposer,
    $EventViewsOrderingComposer,
    $EventViewsAnnotationComposer,
    $EventViewsCreateCompanionBuilder,
    $EventViewsUpdateCompanionBuilder,
    (EventView, $EventViewsReferences),
    EventView,
    PrefetchHooks Function({bool queueEntryViewsRefs})> {
  $EventViewsTableManager(_$AppDatabase db, EventViews table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $EventViewsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $EventViewsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $EventViewsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> aggregateId = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<EventLifeCycleState> status = const Value.absent(),
            Value<String> voteLicense = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<String> currentTrackId = const Value.absent(),
            Value<bool> isPaused = const Value.absent(),
            Value<int> positionMs = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EventViewsCompanion(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            voteLicense: voteLicense,
            voteCount: voteCount,
            currentTrackId: currentTrackId,
            isPaused: isPaused,
            positionMs: positionMs,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String aggregateId,
            Value<bool> isDeleted = const Value.absent(),
            required EventLifeCycleState status,
            Value<String> voteLicense = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<String> currentTrackId = const Value.absent(),
            Value<bool> isPaused = const Value.absent(),
            Value<int> positionMs = const Value.absent(),
            Value<bool> isLoading = const Value.absent(),
            Value<LocalCapabilities> capabilities = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EventViewsCompanion.insert(
            aggregateId: aggregateId,
            isDeleted: isDeleted,
            status: status,
            voteLicense: voteLicense,
            voteCount: voteCount,
            currentTrackId: currentTrackId,
            isPaused: isPaused,
            positionMs: positionMs,
            isLoading: isLoading,
            capabilities: capabilities,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<EventViews, EventView>(table),
                    $EventViewsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({queueEntryViewsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (queueEntryViewsRefs) db.queueEntryViews
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (queueEntryViewsRefs)
                    await $_getPrefetchedData<EventView, EventViews,
                            QueueEntryView>(
                        currentTable: table,
                        referencedTable:
                            $EventViewsReferences._queueEntryViewsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $EventViewsReferences(db, table, p0)
                                .queueEntryViewsRefs,
                        referencedItemsForCurrentItem:
                            (item, referencedItems) => referencedItems
                                .where((e) => e.eventId == item.aggregateId),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $EventViewsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    EventViews,
    EventView,
    $EventViewsFilterComposer,
    $EventViewsOrderingComposer,
    $EventViewsAnnotationComposer,
    $EventViewsCreateCompanionBuilder,
    $EventViewsUpdateCompanionBuilder,
    (EventView, $EventViewsReferences),
    EventView,
    PrefetchHooks Function({bool queueEntryViewsRefs})>;
typedef $QueueEntryViewsCreateCompanionBuilder = QueueEntryViewsCompanion
    Function({
  required String queueEntryPublicId,
  required String eventId,
  required String publicId,
  required Int64 voteCount,
  required Int64 scoreReachedAt,
  required Int64 suggestedById,
  Value<bool> viewerHasVoted,
  Value<bool> isDeleted,
  Value<String> fractionalKey,
  Value<int> rowid,
});
typedef $QueueEntryViewsUpdateCompanionBuilder = QueueEntryViewsCompanion
    Function({
  Value<String> queueEntryPublicId,
  Value<String> eventId,
  Value<String> publicId,
  Value<Int64> voteCount,
  Value<Int64> scoreReachedAt,
  Value<Int64> suggestedById,
  Value<bool> viewerHasVoted,
  Value<bool> isDeleted,
  Value<String> fractionalKey,
  Value<int> rowid,
});

final class $QueueEntryViewsReferences
    extends BaseReferences<_$AppDatabase, QueueEntryViews, QueueEntryView> {
  $QueueEntryViewsReferences(super.$_db, super.$_table, super.$_typedResult);

  static EventViews _eventIdTable(_$AppDatabase db) => db.eventViews
      .createAlias('queue_entry_views__event_id__event_views__aggregate_id');

  $EventViewsProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $EventViewsTableManager($_db, $_db.eventViews)
        .filter((f) => f.aggregateId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $QueueEntryViewsFilterComposer
    extends Composer<_$AppDatabase, QueueEntryViews> {
  $QueueEntryViewsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get publicId => $composableBuilder(
      column: $table.publicId, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get scoreReachedAt =>
      $composableBuilder(
          column: $table.scoreReachedAt,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<Int64, Int64, String> get suggestedById =>
      $composableBuilder(
          column: $table.suggestedById,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => ColumnFilters(column));

  $EventViewsFilterComposer get eventId {
    final $EventViewsFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.eventViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventViewsFilterComposer(
              $db: $db,
              $table: $db.eventViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntryViewsOrderingComposer
    extends Composer<_$AppDatabase, QueueEntryViews> {
  $QueueEntryViewsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get publicId => $composableBuilder(
      column: $table.publicId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get scoreReachedAt => $composableBuilder(
      column: $table.scoreReachedAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get suggestedById => $composableBuilder(
      column: $table.suggestedById,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isDeleted => $composableBuilder(
      column: $table.isDeleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey,
      builder: (column) => ColumnOrderings(column));

  $EventViewsOrderingComposer get eventId {
    final $EventViewsOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.eventViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventViewsOrderingComposer(
              $db: $db,
              $table: $db.eventViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntryViewsAnnotationComposer
    extends Composer<_$AppDatabase, QueueEntryViews> {
  $QueueEntryViewsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get queueEntryPublicId => $composableBuilder(
      column: $table.queueEntryPublicId, builder: (column) => column);

  GeneratedColumn<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get scoreReachedAt =>
      $composableBuilder(
          column: $table.scoreReachedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Int64, String> get suggestedById =>
      $composableBuilder(
          column: $table.suggestedById, builder: (column) => column);

  GeneratedColumn<bool> get viewerHasVoted => $composableBuilder(
      column: $table.viewerHasVoted, builder: (column) => column);

  GeneratedColumn<bool> get isDeleted =>
      $composableBuilder(column: $table.isDeleted, builder: (column) => column);

  GeneratedColumn<String> get fractionalKey => $composableBuilder(
      column: $table.fractionalKey, builder: (column) => column);

  $EventViewsAnnotationComposer get eventId {
    final $EventViewsAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.eventId,
        referencedTable: $db.eventViews,
        getReferencedColumn: (t) => t.aggregateId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $EventViewsAnnotationComposer(
              $db: $db,
              $table: $db.eventViews,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $QueueEntryViewsTableManager extends RootTableManager<
    _$AppDatabase,
    QueueEntryViews,
    QueueEntryView,
    $QueueEntryViewsFilterComposer,
    $QueueEntryViewsOrderingComposer,
    $QueueEntryViewsAnnotationComposer,
    $QueueEntryViewsCreateCompanionBuilder,
    $QueueEntryViewsUpdateCompanionBuilder,
    (QueueEntryView, $QueueEntryViewsReferences),
    QueueEntryView,
    PrefetchHooks Function({bool eventId})> {
  $QueueEntryViewsTableManager(_$AppDatabase db, QueueEntryViews table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $QueueEntryViewsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $QueueEntryViewsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $QueueEntryViewsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> queueEntryPublicId = const Value.absent(),
            Value<String> eventId = const Value.absent(),
            Value<String> publicId = const Value.absent(),
            Value<Int64> voteCount = const Value.absent(),
            Value<Int64> scoreReachedAt = const Value.absent(),
            Value<Int64> suggestedById = const Value.absent(),
            Value<bool> viewerHasVoted = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QueueEntryViewsCompanion(
            queueEntryPublicId: queueEntryPublicId,
            eventId: eventId,
            publicId: publicId,
            voteCount: voteCount,
            scoreReachedAt: scoreReachedAt,
            suggestedById: suggestedById,
            viewerHasVoted: viewerHasVoted,
            isDeleted: isDeleted,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String queueEntryPublicId,
            required String eventId,
            required String publicId,
            required Int64 voteCount,
            required Int64 scoreReachedAt,
            required Int64 suggestedById,
            Value<bool> viewerHasVoted = const Value.absent(),
            Value<bool> isDeleted = const Value.absent(),
            Value<String> fractionalKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              QueueEntryViewsCompanion.insert(
            queueEntryPublicId: queueEntryPublicId,
            eventId: eventId,
            publicId: publicId,
            voteCount: voteCount,
            scoreReachedAt: scoreReachedAt,
            suggestedById: suggestedById,
            viewerHasVoted: viewerHasVoted,
            isDeleted: isDeleted,
            fractionalKey: fractionalKey,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<QueueEntryViews, QueueEntryView>(table),
                    $QueueEntryViewsReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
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
                if (eventId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.eventId,
                    referencedTable:
                        $QueueEntryViewsReferences._eventIdTable(db),
                    referencedColumn: $QueueEntryViewsReferences
                        ._eventIdTable(db)
                        .aggregateId,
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

typedef $QueueEntryViewsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    QueueEntryViews,
    QueueEntryView,
    $QueueEntryViewsFilterComposer,
    $QueueEntryViewsOrderingComposer,
    $QueueEntryViewsAnnotationComposer,
    $QueueEntryViewsCreateCompanionBuilder,
    $QueueEntryViewsUpdateCompanionBuilder,
    (QueueEntryView, $QueueEntryViewsReferences),
    QueueEntryView,
    PrefetchHooks Function({bool eventId})>;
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
  Value<Int64> voteCount,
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
  Value<Int64> voteCount,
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

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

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

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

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

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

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
            Value<Int64> voteCount = const Value.absent(),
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
            voteCount: voteCount,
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
            Value<Int64> voteCount = const Value.absent(),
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
            voteCount: voteCount,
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
  Value<Int64> voteCount,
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
  Value<Int64> voteCount,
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

  ColumnWithTypeConverterFilters<Int64, Int64, String> get voteCount =>
      $composableBuilder(
          column: $table.voteCount,
          builder: (column) => ColumnWithTypeConverterFilters(column));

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

  ColumnOrderings<String> get voteCount => $composableBuilder(
      column: $table.voteCount, builder: (column) => ColumnOrderings(column));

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

  GeneratedColumnWithTypeConverter<Int64, String> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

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
            Value<Int64> voteCount = const Value.absent(),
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
            voteCount: voteCount,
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
            Value<Int64> voteCount = const Value.absent(),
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
            voteCount: voteCount,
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
  $UserViewsTableManager get userViews =>
      $UserViewsTableManager(_db, _db.userViews);
  $UsersTableManager get users => $UsersTableManager(_db, _db.users);
  $EventsTableManager get events => $EventsTableManager(_db, _db.events);
  $QueueEntriesTableManager get queueEntries =>
      $QueueEntriesTableManager(_db, _db.queueEntries);
  $EventViewsTableManager get eventViews =>
      $EventViewsTableManager(_db, _db.eventViews);
  $QueueEntryViewsTableManager get queueEntryViews =>
      $QueueEntryViewsTableManager(_db, _db.queueEntryViews);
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

class GetQueueEntriesForEventResult {
  final String queueEntryPublicId;
  final String eventId;
  final String publicId;
  final Int64 voteCount;
  final Int64 scoreReachedAt;
  final Int64 suggestedById;
  final bool viewerHasVoted;
  final bool isDeleted;
  final String fractionalKey;
  final ({String clientId, Int64 clock}) barrier;
  GetQueueEntriesForEventResult({
    required this.queueEntryPublicId,
    required this.eventId,
    required this.publicId,
    required this.voteCount,
    required this.scoreReachedAt,
    required this.suggestedById,
    required this.viewerHasVoted,
    required this.isDeleted,
    required this.fractionalKey,
    required this.barrier,
  });
}

class GetQueueEntryViewsForEventResult {
  final String queueEntryPublicId;
  final String eventId;
  final String publicId;
  final Int64 voteCount;
  final Int64 scoreReachedAt;
  final Int64 suggestedById;
  final bool viewerHasVoted;
  final bool isDeleted;
  final String fractionalKey;
  final ({String clientId, Int64 clock}) barrier;
  GetQueueEntryViewsForEventResult({
    required this.queueEntryPublicId,
    required this.eventId,
    required this.publicId,
    required this.voteCount,
    required this.scoreReachedAt,
    required this.suggestedById,
    required this.viewerHasVoted,
    required this.isDeleted,
    required this.fractionalKey,
    required this.barrier,
  });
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
  final Int64 voteCount;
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
    required this.voteCount,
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
  final Int64 voteCount;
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
    required this.voteCount,
    required this.barrier,
  });
}
