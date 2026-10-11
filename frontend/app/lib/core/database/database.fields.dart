// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

enum SongField implements DatabaseField {
  id('id', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  artist('artist', PayloadWeight.scalar),
  lyrics('lyrics', PayloadWeight.scalar),
  bpm('bpm', PayloadWeight.scalar),
  audioKey('audio_key', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const SongField(this.columnName, this.weight);

  @override
  String get tableName => 'songs';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum UserProfileField implements DatabaseField {
  id('id', PayloadWeight.scalar),
  handle('handle', PayloadWeight.scalar),
  createdAt('created_at', PayloadWeight.scalar),
  followersCount('followers_count', PayloadWeight.scalar),
  followingCount('following_count', PayloadWeight.scalar),
  isPremium('is_premium', PayloadWeight.scalar),
  preferencesJson('preferences_json', PayloadWeight.composite),
  profilePhoto('profile_photo', PayloadWeight.heavyBlob),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const UserProfileField(this.columnName, this.weight);

  @override
  String get tableName => 'user_profiles';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum ClockField implements DatabaseField {
  id('id', PayloadWeight.scalar),
  barrier('barrier', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const ClockField(this.columnName, this.weight);

  @override
  String get tableName => 'clocks';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum EventField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  status('status', PayloadWeight.scalar),
  voteLicense('vote_license', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  currentTrackId('current_track_id', PayloadWeight.scalar),
  isPaused('is_paused', PayloadWeight.scalar),
  positionMs('position_ms', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const EventField(this.columnName, this.weight);

  @override
  String get tableName => 'events';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum EventViewField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  status('status', PayloadWeight.scalar),
  voteLicense('vote_license', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  currentTrackId('current_track_id', PayloadWeight.scalar),
  isPaused('is_paused', PayloadWeight.scalar),
  positionMs('position_ms', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const EventViewField(this.columnName, this.weight);

  @override
  String get tableName => 'event_views';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum QueueEntryViewField implements DatabaseField {
  queueEntryPublicId('queue_entry_public_id', PayloadWeight.scalar),
  eventId('event_id', PayloadWeight.scalar),
  publicId('public_id', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  scoreReachedAt('score_reached_at', PayloadWeight.scalar),
  suggestedById('suggested_by_id', PayloadWeight.scalar),
  viewerHasVoted('viewer_has_voted', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  fractionalKey('fractional_key', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const QueueEntryViewField(this.columnName, this.weight);

  @override
  String get tableName => 'queue_entry_views';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum PlaylistField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  status('status', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  visibility('visibility', PayloadWeight.scalar),
  editLicense('edit_license', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const PlaylistField(this.columnName, this.weight);

  @override
  String get tableName => 'playlists';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum PlaylistViewField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  status('status', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  visibility('visibility', PayloadWeight.scalar),
  editLicense('edit_license', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const PlaylistViewField(this.columnName, this.weight);

  @override
  String get tableName => 'playlist_views';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum TrackViewField implements DatabaseField {
  trackId('track_id', PayloadWeight.scalar),
  playlistId('playlist_id', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  artist('artist', PayloadWeight.scalar),
  durationMs('duration_ms', PayloadWeight.scalar),
  positionMs('position_ms', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  isArchived('is_archived', PayloadWeight.scalar),
  isOver('is_over', PayloadWeight.scalar),
  restoreSequence('restore_sequence', PayloadWeight.scalar),
  fractionalKey('fractional_key', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const TrackViewField(this.columnName, this.weight);

  @override
  String get tableName => 'track_views';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum QueueEntrieField implements DatabaseField {
  queueEntryPublicId('queue_entry_public_id', PayloadWeight.scalar),
  eventId('event_id', PayloadWeight.scalar),
  publicId('public_id', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  scoreReachedAt('score_reached_at', PayloadWeight.scalar),
  suggestedById('suggested_by_id', PayloadWeight.scalar),
  viewerHasVoted('viewer_has_voted', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  fractionalKey('fractional_key', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const QueueEntrieField(this.columnName, this.weight);

  @override
  String get tableName => 'queue_entries';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum SessionMetadataField implements DatabaseField {
  key('key', PayloadWeight.scalar),
  value('value', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const SessionMetadataField(this.columnName, this.weight);

  @override
  String get tableName => 'session_metadata';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum TrackField implements DatabaseField {
  trackId('track_id', PayloadWeight.scalar),
  playlistId('playlist_id', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  artist('artist', PayloadWeight.scalar),
  durationMs('duration_ms', PayloadWeight.scalar),
  positionMs('position_ms', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  isArchived('is_archived', PayloadWeight.scalar),
  isOver('is_over', PayloadWeight.scalar),
  restoreSequence('restore_sequence', PayloadWeight.scalar),
  fractionalKey('fractional_key', PayloadWeight.scalar),
  voteCount('vote_count', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const TrackField(this.columnName, this.weight);

  @override
  String get tableName => 'tracks';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum UserField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  firstName('first_name', PayloadWeight.scalar),
  lastName('last_name', PayloadWeight.scalar),
  bio('bio', PayloadWeight.scalar),
  birthDate('birth_date', PayloadWeight.scalar),
  city('city', PayloadWeight.scalar),
  countryCode('country_code', PayloadWeight.scalar),
  phoneNumber('phone_number', PayloadWeight.scalar),
  firstNameVisibility('first_name_visibility', PayloadWeight.scalar),
  lastNameVisibility('last_name_visibility', PayloadWeight.scalar),
  bioVisibility('bio_visibility', PayloadWeight.scalar),
  birthDateVisibility('birth_date_visibility', PayloadWeight.scalar),
  locationVisibility('location_visibility', PayloadWeight.scalar),
  phoneVisibility('phone_visibility', PayloadWeight.scalar),
  preferencesVisibility('preferences_visibility', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const UserField(this.columnName, this.weight);

  @override
  String get tableName => 'users';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum UserViewField implements DatabaseField {
  aggregateId('aggregate_id', PayloadWeight.scalar),
  isDeleted('is_deleted', PayloadWeight.scalar),
  firstName('first_name', PayloadWeight.scalar),
  lastName('last_name', PayloadWeight.scalar),
  bio('bio', PayloadWeight.scalar),
  birthDate('birth_date', PayloadWeight.scalar),
  city('city', PayloadWeight.scalar),
  countryCode('country_code', PayloadWeight.scalar),
  phoneNumber('phone_number', PayloadWeight.scalar),
  firstNameVisibility('first_name_visibility', PayloadWeight.scalar),
  lastNameVisibility('last_name_visibility', PayloadWeight.scalar),
  bioVisibility('bio_visibility', PayloadWeight.scalar),
  birthDateVisibility('birth_date_visibility', PayloadWeight.scalar),
  locationVisibility('location_visibility', PayloadWeight.scalar),
  phoneVisibility('phone_visibility', PayloadWeight.scalar),
  preferencesVisibility('preferences_visibility', PayloadWeight.scalar),
  isLoading('is_loading', PayloadWeight.scalar),
  capabilities('capabilities', PayloadWeight.scalar),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const UserViewField(this.columnName, this.weight);

  @override
  String get tableName => 'user_views';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

typedef DriftTableSelector = TableInfo<Table, dynamic> Function(AppDatabase db);

abstract final class GeneratedTableSelectors {
  static final Map<String, DriftTableSelector> tableMap = {
    'songs': (db) => db.songs,
    'user_profiles': (db) => db.userProfiles,
    'clocks': (db) => db.clocks,
    'events': (db) => db.events,
    'event_views': (db) => db.eventViews,
    'queue_entry_views': (db) => db.queueEntryViews,
    'playlists': (db) => db.playlists,
    'playlist_views': (db) => db.playlistViews,
    'track_views': (db) => db.trackViews,
    'queue_entries': (db) => db.queueEntries,
    'session_metadata': (db) => db.sessionMetadata,
    'tracks': (db) => db.tracks,
    'users': (db) => db.users,
    'user_views': (db) => db.userViews,
  };

  static DriftTableSelector resolve(String tableName) {
    final selector = tableMap[tableName];
    if (selector == null) {
      throw ArgumentError('Table "$tableName" is not registered in GeneratedTableSelectors.');
    }
    return selector;
  }
}

abstract final class GeneratedTableRegistry {
  /// All registered DatabaseField enum values grouped by SQL table name.
  static final Map<String, List<DatabaseField>> fieldsByTable = {
    'songs': SongField.values,
    'user_profiles': UserProfileField.values,
    'clocks': ClockField.values,
    'events': EventField.values,
    'event_views': EventViewField.values,
    'queue_entry_views': QueueEntryViewField.values,
    'playlists': PlaylistField.values,
    'playlist_views': PlaylistViewField.values,
    'track_views': TrackViewField.values,
    'queue_entries': QueueEntrieField.values,
    'session_metadata': SessionMetadataField.values,
    'tracks': TrackField.values,
    'users': UserField.values,
    'user_views': UserViewField.values,
  };

  /// Resolves a typed DatabaseField from table name and column name.
  static DatabaseField? resolveField(String tableName, String columnName) {
    final fields = fieldsByTable[tableName];
    if (fields == null) return null;
    for (final field in fields) {
      if (field.columnName == columnName) return field;
    }
    return null;
  }

  /// Generates default non-null insert values for sparse records of [tableName].
  static Map<String, dynamic> generateSparseDefaults(String tableName, String id) {
    switch (tableName) {
      case 'songs':
        return {
          'title': 'Track $id',
          'artist': 'Unknown Artist',
          'lyrics': '',
        };
      case 'user_profiles':
        return {
          'handle': 'user_$id',
          'created_at': DateTime.now().millisecondsSinceEpoch,
        };
      case 'clocks':
        return {
          'barrier': '',
        };
      case 'events':
        return {
          'is_deleted': false,
          'status': '',
          'vote_license': '',
          'vote_count': 0,
          'current_track_id': '',
          'is_paused': false,
          'position_ms': 0,
          'is_loading': false,
          'capabilities': '',
        };
      case 'event_views':
        return {
          'is_deleted': false,
          'status': '',
          'vote_license': '',
          'vote_count': 0,
          'current_track_id': '',
          'is_paused': false,
          'position_ms': 0,
          'is_loading': false,
          'capabilities': '',
        };
      case 'queue_entry_views':
        return {
          'event_id': '',
          'public_id': '',
          'vote_count': 0,
          'score_reached_at': DateTime.now().millisecondsSinceEpoch,
          'suggested_by_id': 0,
          'viewer_has_voted': false,
          'is_deleted': false,
          'fractional_key': '',
        };
      case 'playlists':
        return {
          'is_deleted': false,
          'status': '',
          'title': 'Playlist $id',
          'visibility': '',
          'edit_license': '',
          'is_loading': false,
          'capabilities': '',
        };
      case 'playlist_views':
        return {
          'is_deleted': false,
          'status': '',
          'title': 'PlaylistView $id',
          'visibility': '',
          'edit_license': '',
          'is_loading': false,
          'capabilities': '',
        };
      case 'track_views':
        return {
          'track_id': '',
          'playlist_id': '',
          'title': 'TrackView $id',
          'artist': 'Unknown Artist',
          'duration_ms': 0,
          'position_ms': 0,
          'is_deleted': false,
          'is_archived': false,
          'is_over': 0,
          'restore_sequence': 0,
          'fractional_key': '',
          'vote_count': 0,
        };
      case 'queue_entries':
        return {
          'event_id': '',
          'public_id': '',
          'vote_count': 0,
          'score_reached_at': DateTime.now().millisecondsSinceEpoch,
          'suggested_by_id': 0,
          'viewer_has_voted': false,
          'is_deleted': false,
          'fractional_key': '',
        };
      case 'session_metadata':
        return {
          'value': '',
        };
      case 'tracks':
        return {
          'track_id': '',
          'playlist_id': '',
          'title': 'Track $id',
          'artist': 'Unknown Artist',
          'duration_ms': 0,
          'position_ms': 0,
          'is_deleted': false,
          'is_archived': false,
          'is_over': 0,
          'restore_sequence': 0,
          'fractional_key': '',
          'vote_count': 0,
        };
      case 'users':
        return {
          'is_deleted': false,
          'first_name_visibility': '',
          'last_name_visibility': '',
          'bio_visibility': '',
          'birth_date_visibility': '',
          'location_visibility': '',
          'phone_visibility': '',
          'preferences_visibility': '',
          'is_loading': false,
          'capabilities': '',
        };
      case 'user_views':
        return {
          'is_deleted': false,
          'first_name_visibility': '',
          'last_name_visibility': '',
          'bio_visibility': '',
          'birth_date_visibility': '',
          'location_visibility': '',
          'phone_visibility': '',
          'preferences_visibility': '',
          'is_loading': false,
          'capabilities': '',
        };
      default:
        return const <String, dynamic>{};
    }
  }

  /// Parses a raw server payload map into a typed `Map<DatabaseField, dynamic>`.
  static Map<DatabaseField, dynamic> parsePatch(String tableName, Map<String, dynamic> rawPatch) {
    final fields = fieldsByTable[tableName];
    if (fields == null) return const <DatabaseField, dynamic>{};
    final typed = <DatabaseField, dynamic>{};
    for (final field in fields) {
      if (field.columnName == 'id') continue;
      if (rawPatch.containsKey(field.columnName)) {
        typed[field] = rawPatch[field.columnName];
      }
    }
    return typed;
  }
}
