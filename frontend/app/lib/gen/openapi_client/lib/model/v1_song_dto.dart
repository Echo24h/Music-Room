//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class V1SongDTO {
  /// Returns a new [V1SongDTO] instance.
  V1SongDTO({
    this.id,
    this.title,
    this.artist,
    this.duration,
    this.albumArtUrl,
    this.isLiked,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? id;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? title;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? artist;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? duration;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? albumArtUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isLiked;

  @override
  bool operator ==(Object other) => identical(this, other) || other is V1SongDTO &&
    other.id == id &&
    other.title == title &&
    other.artist == artist &&
    other.duration == duration &&
    other.albumArtUrl == albumArtUrl &&
    other.isLiked == isLiked;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (artist == null ? 0 : artist!.hashCode) +
    (duration == null ? 0 : duration!.hashCode) +
    (albumArtUrl == null ? 0 : albumArtUrl!.hashCode) +
    (isLiked == null ? 0 : isLiked!.hashCode);

  @override
  String toString() => 'V1SongDTO[id=$id, title=$title, artist=$artist, duration=$duration, albumArtUrl=$albumArtUrl, isLiked=$isLiked]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.id != null) {
      json[r'id'] = this.id;
    } else {
      json[r'id'] = null;
    }
    if (this.title != null) {
      json[r'title'] = this.title;
    } else {
      json[r'title'] = null;
    }
    if (this.artist != null) {
      json[r'artist'] = this.artist;
    } else {
      json[r'artist'] = null;
    }
    if (this.duration != null) {
      json[r'duration'] = this.duration;
    } else {
      json[r'duration'] = null;
    }
    if (this.albumArtUrl != null) {
      json[r'album_art_url'] = this.albumArtUrl;
    } else {
      json[r'album_art_url'] = null;
    }
    if (this.isLiked != null) {
      json[r'is_liked'] = this.isLiked;
    } else {
      json[r'is_liked'] = null;
    }
    return json;
  }

  /// Returns a new [V1SongDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static V1SongDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return V1SongDTO(
        id: mapValueOfType<String>(json, r'id'),
        title: mapValueOfType<String>(json, r'title'),
        artist: mapValueOfType<String>(json, r'artist'),
        duration: mapValueOfType<String>(json, r'duration'),
        albumArtUrl: mapValueOfType<String>(json, r'album_art_url'),
        isLiked: mapValueOfType<bool>(json, r'is_liked'),
      );
    }
    return null;
  }

  static List<V1SongDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <V1SongDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = V1SongDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, V1SongDTO> mapFromJson(dynamic json) {
    final map = <String, V1SongDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = V1SongDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of V1SongDTO-objects as value to a dart map
  static Map<String, List<V1SongDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<V1SongDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = V1SongDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

