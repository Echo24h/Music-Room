// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

enum AlbumField implements DatabaseField {
  id('id', PayloadWeight.scalar),
  artistId('artist_id', PayloadWeight.scalar),
  title('title', PayloadWeight.scalar),
  releaseYear('release_year', PayloadWeight.scalar),
  totalTracks('total_tracks', PayloadWeight.scalar),
  explicitContent('explicit_content', PayloadWeight.scalar),
  genreTags('genre_tags', PayloadWeight.composite),
  editorialNotes('editorial_notes', PayloadWeight.composite),
  coverArtHiRes('cover_art_hi_res', PayloadWeight.heavyBlob),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const AlbumField(this.columnName, this.weight);

  @override
  String get tableName => 'albums';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

enum ArtistField implements DatabaseField {
  id('id', PayloadWeight.scalar),
  name('name', PayloadWeight.scalar),
  countryCode('country_code', PayloadWeight.scalar),
  monthlyListeners('monthly_listeners', PayloadWeight.scalar),
  verifiedBadge('verified_badge', PayloadWeight.scalar),
  biographyJson('biography_json', PayloadWeight.composite),
  socialLinks('social_links', PayloadWeight.composite),
  avatarImage('avatar_image', PayloadWeight.heavyBlob),
  headerBannerImage('header_banner_image', PayloadWeight.heavyBlob),
  hydrationStatus('hydration_status', PayloadWeight.scalar),
;

  const ArtistField(this.columnName, this.weight);

  @override
  String get tableName => 'artists';

  @override
  final String columnName;

  @override
  final PayloadWeight weight;
}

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

typedef DriftTableSelector = TableInfo<Table, dynamic> Function(AppDatabase db);

abstract final class GeneratedTableSelectors {
  static final Map<String, DriftTableSelector> tableMap = {
    'albums': (db) => db.albums,
    'artists': (db) => db.artists,
    'songs': (db) => db.songs,
    'user_profiles': (db) => db.userProfiles,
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
    'albums': AlbumField.values,
    'artists': ArtistField.values,
    'songs': SongField.values,
    'user_profiles': UserProfileField.values,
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
      case 'albums':
        return {
          'artist_id': '',
          'title': 'Album $id',
        };
      case 'artists':
        return {
          'name': 'Artist $id',
        };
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
