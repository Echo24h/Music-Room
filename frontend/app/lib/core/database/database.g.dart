// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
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

class Artists extends Table with TableInfo<Artists, Artist> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Artists(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'PRIMARY KEY NOT NULL');
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _countryCodeMeta =
      const VerificationMeta('countryCode');
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
      'country_code', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _monthlyListenersMeta =
      const VerificationMeta('monthlyListeners');
  late final GeneratedColumn<int> monthlyListeners = GeneratedColumn<int>(
      'monthly_listeners', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _verifiedBadgeMeta =
      const VerificationMeta('verifiedBadge');
  late final GeneratedColumn<bool> verifiedBadge = GeneratedColumn<bool>(
      'verified_badge', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _biographyJsonMeta =
      const VerificationMeta('biographyJson');
  late final GeneratedColumn<String> biographyJson = GeneratedColumn<String>(
      'biography_json', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _socialLinksMeta =
      const VerificationMeta('socialLinks');
  late final GeneratedColumn<String> socialLinks = GeneratedColumn<String>(
      'social_links', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _avatarImageMeta =
      const VerificationMeta('avatarImage');
  late final GeneratedColumn<Uint8List> avatarImage =
      GeneratedColumn<Uint8List>('avatar_image', aliasedName, true,
          type: DriftSqlType.blob,
          requiredDuringInsert: false,
          $customConstraints: '');
  static const VerificationMeta _headerBannerImageMeta =
      const VerificationMeta('headerBannerImage');
  late final GeneratedColumn<Uint8List> headerBannerImage =
      GeneratedColumn<Uint8List>('header_banner_image', aliasedName, true,
          type: DriftSqlType.blob,
          requiredDuringInsert: false,
          $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        name,
        countryCode,
        monthlyListeners,
        verifiedBadge,
        biographyJson,
        socialLinks,
        avatarImage,
        headerBannerImage
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artists';
  @override
  VerificationContext validateIntegrity(Insertable<Artist> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('country_code')) {
      context.handle(
          _countryCodeMeta,
          countryCode.isAcceptableOrUnknown(
              data['country_code']!, _countryCodeMeta));
    }
    if (data.containsKey('monthly_listeners')) {
      context.handle(
          _monthlyListenersMeta,
          monthlyListeners.isAcceptableOrUnknown(
              data['monthly_listeners']!, _monthlyListenersMeta));
    }
    if (data.containsKey('verified_badge')) {
      context.handle(
          _verifiedBadgeMeta,
          verifiedBadge.isAcceptableOrUnknown(
              data['verified_badge']!, _verifiedBadgeMeta));
    }
    if (data.containsKey('biography_json')) {
      context.handle(
          _biographyJsonMeta,
          biographyJson.isAcceptableOrUnknown(
              data['biography_json']!, _biographyJsonMeta));
    }
    if (data.containsKey('social_links')) {
      context.handle(
          _socialLinksMeta,
          socialLinks.isAcceptableOrUnknown(
              data['social_links']!, _socialLinksMeta));
    }
    if (data.containsKey('avatar_image')) {
      context.handle(
          _avatarImageMeta,
          avatarImage.isAcceptableOrUnknown(
              data['avatar_image']!, _avatarImageMeta));
    }
    if (data.containsKey('header_banner_image')) {
      context.handle(
          _headerBannerImageMeta,
          headerBannerImage.isAcceptableOrUnknown(
              data['header_banner_image']!, _headerBannerImageMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Artist map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Artist(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      countryCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}country_code']),
      monthlyListeners: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}monthly_listeners']),
      verifiedBadge: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}verified_badge']),
      biographyJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}biography_json']),
      socialLinks: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}social_links']),
      avatarImage: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}avatar_image']),
      headerBannerImage: attachedDatabase.typeMapping.read(
          DriftSqlType.blob, data['${effectivePrefix}header_banner_image']),
    );
  }

  @override
  Artists createAlias(String alias) {
    return Artists(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Artist extends DataClass implements Insertable<Artist> {
  final String id;
  final String name;
  final String? countryCode;

  /// Hydrated scalars
  final int? monthlyListeners;

  /// @hydrate
  final bool? verifiedBadge;

  /// @hydrate
  /// Hydrated composite (JSON / rich text)
  final String? biographyJson;

  /// @hydrate, weight: composite
  final String? socialLinks;

  /// @hydrate, weight: composite
  /// Hydrated heavy assets (Images & banners)
  final Uint8List? avatarImage;

  /// @hydrate
  final Uint8List? headerBannerImage;
  const Artist(
      {required this.id,
      required this.name,
      this.countryCode,
      this.monthlyListeners,
      this.verifiedBadge,
      this.biographyJson,
      this.socialLinks,
      this.avatarImage,
      this.headerBannerImage});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || countryCode != null) {
      map['country_code'] = Variable<String>(countryCode);
    }
    if (!nullToAbsent || monthlyListeners != null) {
      map['monthly_listeners'] = Variable<int>(monthlyListeners);
    }
    if (!nullToAbsent || verifiedBadge != null) {
      map['verified_badge'] = Variable<bool>(verifiedBadge);
    }
    if (!nullToAbsent || biographyJson != null) {
      map['biography_json'] = Variable<String>(biographyJson);
    }
    if (!nullToAbsent || socialLinks != null) {
      map['social_links'] = Variable<String>(socialLinks);
    }
    if (!nullToAbsent || avatarImage != null) {
      map['avatar_image'] = Variable<Uint8List>(avatarImage);
    }
    if (!nullToAbsent || headerBannerImage != null) {
      map['header_banner_image'] = Variable<Uint8List>(headerBannerImage);
    }
    return map;
  }

  ArtistsCompanion toCompanion(bool nullToAbsent) {
    return ArtistsCompanion(
      id: Value(id),
      name: Value(name),
      countryCode: countryCode == null && nullToAbsent
          ? const Value.absent()
          : Value(countryCode),
      monthlyListeners: monthlyListeners == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyListeners),
      verifiedBadge: verifiedBadge == null && nullToAbsent
          ? const Value.absent()
          : Value(verifiedBadge),
      biographyJson: biographyJson == null && nullToAbsent
          ? const Value.absent()
          : Value(biographyJson),
      socialLinks: socialLinks == null && nullToAbsent
          ? const Value.absent()
          : Value(socialLinks),
      avatarImage: avatarImage == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarImage),
      headerBannerImage: headerBannerImage == null && nullToAbsent
          ? const Value.absent()
          : Value(headerBannerImage),
    );
  }

  factory Artist.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Artist(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      countryCode: serializer.fromJson<String?>(json['country_code']),
      monthlyListeners: serializer.fromJson<int?>(json['monthly_listeners']),
      verifiedBadge: serializer.fromJson<bool?>(json['verified_badge']),
      biographyJson: serializer.fromJson<String?>(json['biography_json']),
      socialLinks: serializer.fromJson<String?>(json['social_links']),
      avatarImage: serializer.fromJson<Uint8List?>(json['avatar_image']),
      headerBannerImage:
          serializer.fromJson<Uint8List?>(json['header_banner_image']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'country_code': serializer.toJson<String?>(countryCode),
      'monthly_listeners': serializer.toJson<int?>(monthlyListeners),
      'verified_badge': serializer.toJson<bool?>(verifiedBadge),
      'biography_json': serializer.toJson<String?>(biographyJson),
      'social_links': serializer.toJson<String?>(socialLinks),
      'avatar_image': serializer.toJson<Uint8List?>(avatarImage),
      'header_banner_image': serializer.toJson<Uint8List?>(headerBannerImage),
    };
  }

  Artist copyWith(
          {String? id,
          String? name,
          Value<String?> countryCode = const Value.absent(),
          Value<int?> monthlyListeners = const Value.absent(),
          Value<bool?> verifiedBadge = const Value.absent(),
          Value<String?> biographyJson = const Value.absent(),
          Value<String?> socialLinks = const Value.absent(),
          Value<Uint8List?> avatarImage = const Value.absent(),
          Value<Uint8List?> headerBannerImage = const Value.absent()}) =>
      Artist(
        id: id ?? this.id,
        name: name ?? this.name,
        countryCode: countryCode.present ? countryCode.value : this.countryCode,
        monthlyListeners: monthlyListeners.present
            ? monthlyListeners.value
            : this.monthlyListeners,
        verifiedBadge:
            verifiedBadge.present ? verifiedBadge.value : this.verifiedBadge,
        biographyJson:
            biographyJson.present ? biographyJson.value : this.biographyJson,
        socialLinks: socialLinks.present ? socialLinks.value : this.socialLinks,
        avatarImage: avatarImage.present ? avatarImage.value : this.avatarImage,
        headerBannerImage: headerBannerImage.present
            ? headerBannerImage.value
            : this.headerBannerImage,
      );
  Artist copyWithCompanion(ArtistsCompanion data) {
    return Artist(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      countryCode:
          data.countryCode.present ? data.countryCode.value : this.countryCode,
      monthlyListeners: data.monthlyListeners.present
          ? data.monthlyListeners.value
          : this.monthlyListeners,
      verifiedBadge: data.verifiedBadge.present
          ? data.verifiedBadge.value
          : this.verifiedBadge,
      biographyJson: data.biographyJson.present
          ? data.biographyJson.value
          : this.biographyJson,
      socialLinks:
          data.socialLinks.present ? data.socialLinks.value : this.socialLinks,
      avatarImage:
          data.avatarImage.present ? data.avatarImage.value : this.avatarImage,
      headerBannerImage: data.headerBannerImage.present
          ? data.headerBannerImage.value
          : this.headerBannerImage,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Artist(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryCode: $countryCode, ')
          ..write('monthlyListeners: $monthlyListeners, ')
          ..write('verifiedBadge: $verifiedBadge, ')
          ..write('biographyJson: $biographyJson, ')
          ..write('socialLinks: $socialLinks, ')
          ..write('avatarImage: $avatarImage, ')
          ..write('headerBannerImage: $headerBannerImage')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      name,
      countryCode,
      monthlyListeners,
      verifiedBadge,
      biographyJson,
      socialLinks,
      $driftBlobEquality.hash(avatarImage),
      $driftBlobEquality.hash(headerBannerImage));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Artist &&
          other.id == this.id &&
          other.name == this.name &&
          other.countryCode == this.countryCode &&
          other.monthlyListeners == this.monthlyListeners &&
          other.verifiedBadge == this.verifiedBadge &&
          other.biographyJson == this.biographyJson &&
          other.socialLinks == this.socialLinks &&
          $driftBlobEquality.equals(other.avatarImage, this.avatarImage) &&
          $driftBlobEquality.equals(
              other.headerBannerImage, this.headerBannerImage));
}

class ArtistsCompanion extends UpdateCompanion<Artist> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> countryCode;
  final Value<int?> monthlyListeners;
  final Value<bool?> verifiedBadge;
  final Value<String?> biographyJson;
  final Value<String?> socialLinks;
  final Value<Uint8List?> avatarImage;
  final Value<Uint8List?> headerBannerImage;
  final Value<int> rowid;
  const ArtistsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.monthlyListeners = const Value.absent(),
    this.verifiedBadge = const Value.absent(),
    this.biographyJson = const Value.absent(),
    this.socialLinks = const Value.absent(),
    this.avatarImage = const Value.absent(),
    this.headerBannerImage = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtistsCompanion.insert({
    required String id,
    required String name,
    this.countryCode = const Value.absent(),
    this.monthlyListeners = const Value.absent(),
    this.verifiedBadge = const Value.absent(),
    this.biographyJson = const Value.absent(),
    this.socialLinks = const Value.absent(),
    this.avatarImage = const Value.absent(),
    this.headerBannerImage = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<Artist> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? countryCode,
    Expression<int>? monthlyListeners,
    Expression<bool>? verifiedBadge,
    Expression<String>? biographyJson,
    Expression<String>? socialLinks,
    Expression<Uint8List>? avatarImage,
    Expression<Uint8List>? headerBannerImage,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (countryCode != null) 'country_code': countryCode,
      if (monthlyListeners != null) 'monthly_listeners': monthlyListeners,
      if (verifiedBadge != null) 'verified_badge': verifiedBadge,
      if (biographyJson != null) 'biography_json': biographyJson,
      if (socialLinks != null) 'social_links': socialLinks,
      if (avatarImage != null) 'avatar_image': avatarImage,
      if (headerBannerImage != null) 'header_banner_image': headerBannerImage,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtistsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? countryCode,
      Value<int?>? monthlyListeners,
      Value<bool?>? verifiedBadge,
      Value<String?>? biographyJson,
      Value<String?>? socialLinks,
      Value<Uint8List?>? avatarImage,
      Value<Uint8List?>? headerBannerImage,
      Value<int>? rowid}) {
    return ArtistsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      countryCode: countryCode ?? this.countryCode,
      monthlyListeners: monthlyListeners ?? this.monthlyListeners,
      verifiedBadge: verifiedBadge ?? this.verifiedBadge,
      biographyJson: biographyJson ?? this.biographyJson,
      socialLinks: socialLinks ?? this.socialLinks,
      avatarImage: avatarImage ?? this.avatarImage,
      headerBannerImage: headerBannerImage ?? this.headerBannerImage,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (monthlyListeners.present) {
      map['monthly_listeners'] = Variable<int>(monthlyListeners.value);
    }
    if (verifiedBadge.present) {
      map['verified_badge'] = Variable<bool>(verifiedBadge.value);
    }
    if (biographyJson.present) {
      map['biography_json'] = Variable<String>(biographyJson.value);
    }
    if (socialLinks.present) {
      map['social_links'] = Variable<String>(socialLinks.value);
    }
    if (avatarImage.present) {
      map['avatar_image'] = Variable<Uint8List>(avatarImage.value);
    }
    if (headerBannerImage.present) {
      map['header_banner_image'] = Variable<Uint8List>(headerBannerImage.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtistsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('countryCode: $countryCode, ')
          ..write('monthlyListeners: $monthlyListeners, ')
          ..write('verifiedBadge: $verifiedBadge, ')
          ..write('biographyJson: $biographyJson, ')
          ..write('socialLinks: $socialLinks, ')
          ..write('avatarImage: $avatarImage, ')
          ..write('headerBannerImage: $headerBannerImage, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class Albums extends Table with TableInfo<Albums, Album> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  Albums(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'PRIMARY KEY NOT NULL');
  static const VerificationMeta _artistIdMeta =
      const VerificationMeta('artistId');
  late final GeneratedColumn<String> artistId = GeneratedColumn<String>(
      'artist_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      $customConstraints: 'NOT NULL');
  static const VerificationMeta _releaseYearMeta =
      const VerificationMeta('releaseYear');
  late final GeneratedColumn<int> releaseYear = GeneratedColumn<int>(
      'release_year', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _totalTracksMeta =
      const VerificationMeta('totalTracks');
  late final GeneratedColumn<int> totalTracks = GeneratedColumn<int>(
      'total_tracks', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _explicitContentMeta =
      const VerificationMeta('explicitContent');
  late final GeneratedColumn<bool> explicitContent = GeneratedColumn<bool>(
      'explicit_content', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _genreTagsMeta =
      const VerificationMeta('genreTags');
  late final GeneratedColumn<String> genreTags = GeneratedColumn<String>(
      'genre_tags', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _editorialNotesMeta =
      const VerificationMeta('editorialNotes');
  late final GeneratedColumn<String> editorialNotes = GeneratedColumn<String>(
      'editorial_notes', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      $customConstraints: '');
  static const VerificationMeta _coverArtHiResMeta =
      const VerificationMeta('coverArtHiRes');
  late final GeneratedColumn<Uint8List> coverArtHiRes =
      GeneratedColumn<Uint8List>('cover_art_hi_res', aliasedName, true,
          type: DriftSqlType.blob,
          requiredDuringInsert: false,
          $customConstraints: '');
  @override
  List<GeneratedColumn> get $columns => [
        id,
        artistId,
        title,
        releaseYear,
        totalTracks,
        explicitContent,
        genreTags,
        editorialNotes,
        coverArtHiRes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'albums';
  @override
  VerificationContext validateIntegrity(Insertable<Album> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('artist_id')) {
      context.handle(_artistIdMeta,
          artistId.isAcceptableOrUnknown(data['artist_id']!, _artistIdMeta));
    } else if (isInserting) {
      context.missing(_artistIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('release_year')) {
      context.handle(
          _releaseYearMeta,
          releaseYear.isAcceptableOrUnknown(
              data['release_year']!, _releaseYearMeta));
    }
    if (data.containsKey('total_tracks')) {
      context.handle(
          _totalTracksMeta,
          totalTracks.isAcceptableOrUnknown(
              data['total_tracks']!, _totalTracksMeta));
    }
    if (data.containsKey('explicit_content')) {
      context.handle(
          _explicitContentMeta,
          explicitContent.isAcceptableOrUnknown(
              data['explicit_content']!, _explicitContentMeta));
    }
    if (data.containsKey('genre_tags')) {
      context.handle(_genreTagsMeta,
          genreTags.isAcceptableOrUnknown(data['genre_tags']!, _genreTagsMeta));
    }
    if (data.containsKey('editorial_notes')) {
      context.handle(
          _editorialNotesMeta,
          editorialNotes.isAcceptableOrUnknown(
              data['editorial_notes']!, _editorialNotesMeta));
    }
    if (data.containsKey('cover_art_hi_res')) {
      context.handle(
          _coverArtHiResMeta,
          coverArtHiRes.isAcceptableOrUnknown(
              data['cover_art_hi_res']!, _coverArtHiResMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Album map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Album(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      artistId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}artist_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      releaseYear: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}release_year']),
      totalTracks: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_tracks']),
      explicitContent: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}explicit_content']),
      genreTags: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}genre_tags']),
      editorialNotes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}editorial_notes']),
      coverArtHiRes: attachedDatabase.typeMapping
          .read(DriftSqlType.blob, data['${effectivePrefix}cover_art_hi_res']),
    );
  }

  @override
  Albums createAlias(String alias) {
    return Albums(attachedDatabase, alias);
  }

  @override
  bool get dontWriteConstraints => true;
}

class Album extends DataClass implements Insertable<Album> {
  final String id;
  final String artistId;
  final String title;
  final int? releaseYear;

  /// Hydrated scalar
  final int? totalTracks;

  /// @hydrate
  final bool? explicitContent;

  /// @hydrate
  /// Hydrated composite
  final String? genreTags;

  /// @hydrate, weight: composite
  final String? editorialNotes;

  /// @hydrate, weight: composite
  /// Hydrated heavy asset
  final Uint8List? coverArtHiRes;
  const Album(
      {required this.id,
      required this.artistId,
      required this.title,
      this.releaseYear,
      this.totalTracks,
      this.explicitContent,
      this.genreTags,
      this.editorialNotes,
      this.coverArtHiRes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['artist_id'] = Variable<String>(artistId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || releaseYear != null) {
      map['release_year'] = Variable<int>(releaseYear);
    }
    if (!nullToAbsent || totalTracks != null) {
      map['total_tracks'] = Variable<int>(totalTracks);
    }
    if (!nullToAbsent || explicitContent != null) {
      map['explicit_content'] = Variable<bool>(explicitContent);
    }
    if (!nullToAbsent || genreTags != null) {
      map['genre_tags'] = Variable<String>(genreTags);
    }
    if (!nullToAbsent || editorialNotes != null) {
      map['editorial_notes'] = Variable<String>(editorialNotes);
    }
    if (!nullToAbsent || coverArtHiRes != null) {
      map['cover_art_hi_res'] = Variable<Uint8List>(coverArtHiRes);
    }
    return map;
  }

  AlbumsCompanion toCompanion(bool nullToAbsent) {
    return AlbumsCompanion(
      id: Value(id),
      artistId: Value(artistId),
      title: Value(title),
      releaseYear: releaseYear == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseYear),
      totalTracks: totalTracks == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTracks),
      explicitContent: explicitContent == null && nullToAbsent
          ? const Value.absent()
          : Value(explicitContent),
      genreTags: genreTags == null && nullToAbsent
          ? const Value.absent()
          : Value(genreTags),
      editorialNotes: editorialNotes == null && nullToAbsent
          ? const Value.absent()
          : Value(editorialNotes),
      coverArtHiRes: coverArtHiRes == null && nullToAbsent
          ? const Value.absent()
          : Value(coverArtHiRes),
    );
  }

  factory Album.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Album(
      id: serializer.fromJson<String>(json['id']),
      artistId: serializer.fromJson<String>(json['artist_id']),
      title: serializer.fromJson<String>(json['title']),
      releaseYear: serializer.fromJson<int?>(json['release_year']),
      totalTracks: serializer.fromJson<int?>(json['total_tracks']),
      explicitContent: serializer.fromJson<bool?>(json['explicit_content']),
      genreTags: serializer.fromJson<String?>(json['genre_tags']),
      editorialNotes: serializer.fromJson<String?>(json['editorial_notes']),
      coverArtHiRes: serializer.fromJson<Uint8List?>(json['cover_art_hi_res']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'artist_id': serializer.toJson<String>(artistId),
      'title': serializer.toJson<String>(title),
      'release_year': serializer.toJson<int?>(releaseYear),
      'total_tracks': serializer.toJson<int?>(totalTracks),
      'explicit_content': serializer.toJson<bool?>(explicitContent),
      'genre_tags': serializer.toJson<String?>(genreTags),
      'editorial_notes': serializer.toJson<String?>(editorialNotes),
      'cover_art_hi_res': serializer.toJson<Uint8List?>(coverArtHiRes),
    };
  }

  Album copyWith(
          {String? id,
          String? artistId,
          String? title,
          Value<int?> releaseYear = const Value.absent(),
          Value<int?> totalTracks = const Value.absent(),
          Value<bool?> explicitContent = const Value.absent(),
          Value<String?> genreTags = const Value.absent(),
          Value<String?> editorialNotes = const Value.absent(),
          Value<Uint8List?> coverArtHiRes = const Value.absent()}) =>
      Album(
        id: id ?? this.id,
        artistId: artistId ?? this.artistId,
        title: title ?? this.title,
        releaseYear: releaseYear.present ? releaseYear.value : this.releaseYear,
        totalTracks: totalTracks.present ? totalTracks.value : this.totalTracks,
        explicitContent: explicitContent.present
            ? explicitContent.value
            : this.explicitContent,
        genreTags: genreTags.present ? genreTags.value : this.genreTags,
        editorialNotes:
            editorialNotes.present ? editorialNotes.value : this.editorialNotes,
        coverArtHiRes:
            coverArtHiRes.present ? coverArtHiRes.value : this.coverArtHiRes,
      );
  Album copyWithCompanion(AlbumsCompanion data) {
    return Album(
      id: data.id.present ? data.id.value : this.id,
      artistId: data.artistId.present ? data.artistId.value : this.artistId,
      title: data.title.present ? data.title.value : this.title,
      releaseYear:
          data.releaseYear.present ? data.releaseYear.value : this.releaseYear,
      totalTracks:
          data.totalTracks.present ? data.totalTracks.value : this.totalTracks,
      explicitContent: data.explicitContent.present
          ? data.explicitContent.value
          : this.explicitContent,
      genreTags: data.genreTags.present ? data.genreTags.value : this.genreTags,
      editorialNotes: data.editorialNotes.present
          ? data.editorialNotes.value
          : this.editorialNotes,
      coverArtHiRes: data.coverArtHiRes.present
          ? data.coverArtHiRes.value
          : this.coverArtHiRes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Album(')
          ..write('id: $id, ')
          ..write('artistId: $artistId, ')
          ..write('title: $title, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('totalTracks: $totalTracks, ')
          ..write('explicitContent: $explicitContent, ')
          ..write('genreTags: $genreTags, ')
          ..write('editorialNotes: $editorialNotes, ')
          ..write('coverArtHiRes: $coverArtHiRes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      artistId,
      title,
      releaseYear,
      totalTracks,
      explicitContent,
      genreTags,
      editorialNotes,
      $driftBlobEquality.hash(coverArtHiRes));
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Album &&
          other.id == this.id &&
          other.artistId == this.artistId &&
          other.title == this.title &&
          other.releaseYear == this.releaseYear &&
          other.totalTracks == this.totalTracks &&
          other.explicitContent == this.explicitContent &&
          other.genreTags == this.genreTags &&
          other.editorialNotes == this.editorialNotes &&
          $driftBlobEquality.equals(other.coverArtHiRes, this.coverArtHiRes));
}

class AlbumsCompanion extends UpdateCompanion<Album> {
  final Value<String> id;
  final Value<String> artistId;
  final Value<String> title;
  final Value<int?> releaseYear;
  final Value<int?> totalTracks;
  final Value<bool?> explicitContent;
  final Value<String?> genreTags;
  final Value<String?> editorialNotes;
  final Value<Uint8List?> coverArtHiRes;
  final Value<int> rowid;
  const AlbumsCompanion({
    this.id = const Value.absent(),
    this.artistId = const Value.absent(),
    this.title = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.totalTracks = const Value.absent(),
    this.explicitContent = const Value.absent(),
    this.genreTags = const Value.absent(),
    this.editorialNotes = const Value.absent(),
    this.coverArtHiRes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AlbumsCompanion.insert({
    required String id,
    required String artistId,
    required String title,
    this.releaseYear = const Value.absent(),
    this.totalTracks = const Value.absent(),
    this.explicitContent = const Value.absent(),
    this.genreTags = const Value.absent(),
    this.editorialNotes = const Value.absent(),
    this.coverArtHiRes = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        artistId = Value(artistId),
        title = Value(title);
  static Insertable<Album> custom({
    Expression<String>? id,
    Expression<String>? artistId,
    Expression<String>? title,
    Expression<int>? releaseYear,
    Expression<int>? totalTracks,
    Expression<bool>? explicitContent,
    Expression<String>? genreTags,
    Expression<String>? editorialNotes,
    Expression<Uint8List>? coverArtHiRes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (artistId != null) 'artist_id': artistId,
      if (title != null) 'title': title,
      if (releaseYear != null) 'release_year': releaseYear,
      if (totalTracks != null) 'total_tracks': totalTracks,
      if (explicitContent != null) 'explicit_content': explicitContent,
      if (genreTags != null) 'genre_tags': genreTags,
      if (editorialNotes != null) 'editorial_notes': editorialNotes,
      if (coverArtHiRes != null) 'cover_art_hi_res': coverArtHiRes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AlbumsCompanion copyWith(
      {Value<String>? id,
      Value<String>? artistId,
      Value<String>? title,
      Value<int?>? releaseYear,
      Value<int?>? totalTracks,
      Value<bool?>? explicitContent,
      Value<String?>? genreTags,
      Value<String?>? editorialNotes,
      Value<Uint8List?>? coverArtHiRes,
      Value<int>? rowid}) {
    return AlbumsCompanion(
      id: id ?? this.id,
      artistId: artistId ?? this.artistId,
      title: title ?? this.title,
      releaseYear: releaseYear ?? this.releaseYear,
      totalTracks: totalTracks ?? this.totalTracks,
      explicitContent: explicitContent ?? this.explicitContent,
      genreTags: genreTags ?? this.genreTags,
      editorialNotes: editorialNotes ?? this.editorialNotes,
      coverArtHiRes: coverArtHiRes ?? this.coverArtHiRes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (artistId.present) {
      map['artist_id'] = Variable<String>(artistId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (releaseYear.present) {
      map['release_year'] = Variable<int>(releaseYear.value);
    }
    if (totalTracks.present) {
      map['total_tracks'] = Variable<int>(totalTracks.value);
    }
    if (explicitContent.present) {
      map['explicit_content'] = Variable<bool>(explicitContent.value);
    }
    if (genreTags.present) {
      map['genre_tags'] = Variable<String>(genreTags.value);
    }
    if (editorialNotes.present) {
      map['editorial_notes'] = Variable<String>(editorialNotes.value);
    }
    if (coverArtHiRes.present) {
      map['cover_art_hi_res'] = Variable<Uint8List>(coverArtHiRes.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlbumsCompanion(')
          ..write('id: $id, ')
          ..write('artistId: $artistId, ')
          ..write('title: $title, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('totalTracks: $totalTracks, ')
          ..write('explicitContent: $explicitContent, ')
          ..write('genreTags: $genreTags, ')
          ..write('editorialNotes: $editorialNotes, ')
          ..write('coverArtHiRes: $coverArtHiRes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final UserProfiles userProfiles = UserProfiles(this);
  late final HydrationQueue hydrationQueue = HydrationQueue(this);
  late final Index idxHydrationQueuePending = Index(
      'idx_hydration_queue_pending',
      'CREATE INDEX idx_hydration_queue_pending ON hydration_queue (status, next_retry_at, mode, target_table)');
  late final Songs songs = Songs(this);
  late final Artists artists = Artists(this);
  late final Albums albums = Albums(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        userProfiles,
        hydrationQueue,
        idxHydrationQueuePending,
        songs,
        artists,
        albums
      ];
}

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
typedef $ArtistsCreateCompanionBuilder = ArtistsCompanion Function({
  required String id,
  required String name,
  Value<String?> countryCode,
  Value<int?> monthlyListeners,
  Value<bool?> verifiedBadge,
  Value<String?> biographyJson,
  Value<String?> socialLinks,
  Value<Uint8List?> avatarImage,
  Value<Uint8List?> headerBannerImage,
  Value<int> rowid,
});
typedef $ArtistsUpdateCompanionBuilder = ArtistsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> countryCode,
  Value<int?> monthlyListeners,
  Value<bool?> verifiedBadge,
  Value<String?> biographyJson,
  Value<String?> socialLinks,
  Value<Uint8List?> avatarImage,
  Value<Uint8List?> headerBannerImage,
  Value<int> rowid,
});

class $ArtistsFilterComposer extends Composer<_$AppDatabase, Artists> {
  $ArtistsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get monthlyListeners => $composableBuilder(
      column: $table.monthlyListeners,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get verifiedBadge => $composableBuilder(
      column: $table.verifiedBadge, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get biographyJson => $composableBuilder(
      column: $table.biographyJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get socialLinks => $composableBuilder(
      column: $table.socialLinks, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get avatarImage => $composableBuilder(
      column: $table.avatarImage, builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get headerBannerImage => $composableBuilder(
      column: $table.headerBannerImage,
      builder: (column) => ColumnFilters(column));
}

class $ArtistsOrderingComposer extends Composer<_$AppDatabase, Artists> {
  $ArtistsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get monthlyListeners => $composableBuilder(
      column: $table.monthlyListeners,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get verifiedBadge => $composableBuilder(
      column: $table.verifiedBadge,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get biographyJson => $composableBuilder(
      column: $table.biographyJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get socialLinks => $composableBuilder(
      column: $table.socialLinks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get avatarImage => $composableBuilder(
      column: $table.avatarImage, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get headerBannerImage => $composableBuilder(
      column: $table.headerBannerImage,
      builder: (column) => ColumnOrderings(column));
}

class $ArtistsAnnotationComposer extends Composer<_$AppDatabase, Artists> {
  $ArtistsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
      column: $table.countryCode, builder: (column) => column);

  GeneratedColumn<int> get monthlyListeners => $composableBuilder(
      column: $table.monthlyListeners, builder: (column) => column);

  GeneratedColumn<bool> get verifiedBadge => $composableBuilder(
      column: $table.verifiedBadge, builder: (column) => column);

  GeneratedColumn<String> get biographyJson => $composableBuilder(
      column: $table.biographyJson, builder: (column) => column);

  GeneratedColumn<String> get socialLinks => $composableBuilder(
      column: $table.socialLinks, builder: (column) => column);

  GeneratedColumn<Uint8List> get avatarImage => $composableBuilder(
      column: $table.avatarImage, builder: (column) => column);

  GeneratedColumn<Uint8List> get headerBannerImage => $composableBuilder(
      column: $table.headerBannerImage, builder: (column) => column);
}

class $ArtistsTableManager extends RootTableManager<
    _$AppDatabase,
    Artists,
    Artist,
    $ArtistsFilterComposer,
    $ArtistsOrderingComposer,
    $ArtistsAnnotationComposer,
    $ArtistsCreateCompanionBuilder,
    $ArtistsUpdateCompanionBuilder,
    (Artist, BaseReferences<_$AppDatabase, Artists, Artist>),
    Artist,
    PrefetchHooks Function()> {
  $ArtistsTableManager(_$AppDatabase db, Artists table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $ArtistsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $ArtistsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $ArtistsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> countryCode = const Value.absent(),
            Value<int?> monthlyListeners = const Value.absent(),
            Value<bool?> verifiedBadge = const Value.absent(),
            Value<String?> biographyJson = const Value.absent(),
            Value<String?> socialLinks = const Value.absent(),
            Value<Uint8List?> avatarImage = const Value.absent(),
            Value<Uint8List?> headerBannerImage = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ArtistsCompanion(
            id: id,
            name: name,
            countryCode: countryCode,
            monthlyListeners: monthlyListeners,
            verifiedBadge: verifiedBadge,
            biographyJson: biographyJson,
            socialLinks: socialLinks,
            avatarImage: avatarImage,
            headerBannerImage: headerBannerImage,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> countryCode = const Value.absent(),
            Value<int?> monthlyListeners = const Value.absent(),
            Value<bool?> verifiedBadge = const Value.absent(),
            Value<String?> biographyJson = const Value.absent(),
            Value<String?> socialLinks = const Value.absent(),
            Value<Uint8List?> avatarImage = const Value.absent(),
            Value<Uint8List?> headerBannerImage = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ArtistsCompanion.insert(
            id: id,
            name: name,
            countryCode: countryCode,
            monthlyListeners: monthlyListeners,
            verifiedBadge: verifiedBadge,
            biographyJson: biographyJson,
            socialLinks: socialLinks,
            avatarImage: avatarImage,
            headerBannerImage: headerBannerImage,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Artists, Artist>(table),
                    BaseReferences<_$AppDatabase, Artists, Artist>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $ArtistsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Artists,
    Artist,
    $ArtistsFilterComposer,
    $ArtistsOrderingComposer,
    $ArtistsAnnotationComposer,
    $ArtistsCreateCompanionBuilder,
    $ArtistsUpdateCompanionBuilder,
    (Artist, BaseReferences<_$AppDatabase, Artists, Artist>),
    Artist,
    PrefetchHooks Function()>;
typedef $AlbumsCreateCompanionBuilder = AlbumsCompanion Function({
  required String id,
  required String artistId,
  required String title,
  Value<int?> releaseYear,
  Value<int?> totalTracks,
  Value<bool?> explicitContent,
  Value<String?> genreTags,
  Value<String?> editorialNotes,
  Value<Uint8List?> coverArtHiRes,
  Value<int> rowid,
});
typedef $AlbumsUpdateCompanionBuilder = AlbumsCompanion Function({
  Value<String> id,
  Value<String> artistId,
  Value<String> title,
  Value<int?> releaseYear,
  Value<int?> totalTracks,
  Value<bool?> explicitContent,
  Value<String?> genreTags,
  Value<String?> editorialNotes,
  Value<Uint8List?> coverArtHiRes,
  Value<int> rowid,
});

class $AlbumsFilterComposer extends Composer<_$AppDatabase, Albums> {
  $AlbumsFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get artistId => $composableBuilder(
      column: $table.artistId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get releaseYear => $composableBuilder(
      column: $table.releaseYear, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalTracks => $composableBuilder(
      column: $table.totalTracks, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get explicitContent => $composableBuilder(
      column: $table.explicitContent,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get genreTags => $composableBuilder(
      column: $table.genreTags, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get editorialNotes => $composableBuilder(
      column: $table.editorialNotes,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<Uint8List> get coverArtHiRes => $composableBuilder(
      column: $table.coverArtHiRes, builder: (column) => ColumnFilters(column));
}

class $AlbumsOrderingComposer extends Composer<_$AppDatabase, Albums> {
  $AlbumsOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get artistId => $composableBuilder(
      column: $table.artistId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get releaseYear => $composableBuilder(
      column: $table.releaseYear, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalTracks => $composableBuilder(
      column: $table.totalTracks, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get explicitContent => $composableBuilder(
      column: $table.explicitContent,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get genreTags => $composableBuilder(
      column: $table.genreTags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get editorialNotes => $composableBuilder(
      column: $table.editorialNotes,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<Uint8List> get coverArtHiRes => $composableBuilder(
      column: $table.coverArtHiRes,
      builder: (column) => ColumnOrderings(column));
}

class $AlbumsAnnotationComposer extends Composer<_$AppDatabase, Albums> {
  $AlbumsAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get artistId =>
      $composableBuilder(column: $table.artistId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get releaseYear => $composableBuilder(
      column: $table.releaseYear, builder: (column) => column);

  GeneratedColumn<int> get totalTracks => $composableBuilder(
      column: $table.totalTracks, builder: (column) => column);

  GeneratedColumn<bool> get explicitContent => $composableBuilder(
      column: $table.explicitContent, builder: (column) => column);

  GeneratedColumn<String> get genreTags =>
      $composableBuilder(column: $table.genreTags, builder: (column) => column);

  GeneratedColumn<String> get editorialNotes => $composableBuilder(
      column: $table.editorialNotes, builder: (column) => column);

  GeneratedColumn<Uint8List> get coverArtHiRes => $composableBuilder(
      column: $table.coverArtHiRes, builder: (column) => column);
}

class $AlbumsTableManager extends RootTableManager<
    _$AppDatabase,
    Albums,
    Album,
    $AlbumsFilterComposer,
    $AlbumsOrderingComposer,
    $AlbumsAnnotationComposer,
    $AlbumsCreateCompanionBuilder,
    $AlbumsUpdateCompanionBuilder,
    (Album, BaseReferences<_$AppDatabase, Albums, Album>),
    Album,
    PrefetchHooks Function()> {
  $AlbumsTableManager(_$AppDatabase db, Albums table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $AlbumsFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $AlbumsOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $AlbumsAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> artistId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int?> releaseYear = const Value.absent(),
            Value<int?> totalTracks = const Value.absent(),
            Value<bool?> explicitContent = const Value.absent(),
            Value<String?> genreTags = const Value.absent(),
            Value<String?> editorialNotes = const Value.absent(),
            Value<Uint8List?> coverArtHiRes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AlbumsCompanion(
            id: id,
            artistId: artistId,
            title: title,
            releaseYear: releaseYear,
            totalTracks: totalTracks,
            explicitContent: explicitContent,
            genreTags: genreTags,
            editorialNotes: editorialNotes,
            coverArtHiRes: coverArtHiRes,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String artistId,
            required String title,
            Value<int?> releaseYear = const Value.absent(),
            Value<int?> totalTracks = const Value.absent(),
            Value<bool?> explicitContent = const Value.absent(),
            Value<String?> genreTags = const Value.absent(),
            Value<String?> editorialNotes = const Value.absent(),
            Value<Uint8List?> coverArtHiRes = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              AlbumsCompanion.insert(
            id: id,
            artistId: artistId,
            title: title,
            releaseYear: releaseYear,
            totalTracks: totalTracks,
            explicitContent: explicitContent,
            genreTags: genreTags,
            editorialNotes: editorialNotes,
            coverArtHiRes: coverArtHiRes,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<Albums, Album>(table),
                    BaseReferences<_$AppDatabase, Albums, Album>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $AlbumsProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    Albums,
    Album,
    $AlbumsFilterComposer,
    $AlbumsOrderingComposer,
    $AlbumsAnnotationComposer,
    $AlbumsCreateCompanionBuilder,
    $AlbumsUpdateCompanionBuilder,
    (Album, BaseReferences<_$AppDatabase, Albums, Album>),
    Album,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $UserProfilesTableManager get userProfiles =>
      $UserProfilesTableManager(_db, _db.userProfiles);
  $HydrationQueueTableManager get hydrationQueue =>
      $HydrationQueueTableManager(_db, _db.hydrationQueue);
  $SongsTableManager get songs => $SongsTableManager(_db, _db.songs);
  $ArtistsTableManager get artists => $ArtistsTableManager(_db, _db.artists);
  $AlbumsTableManager get albums => $AlbumsTableManager(_db, _db.albums);
}
