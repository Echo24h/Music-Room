//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class V1PlaylistDTO {
  /// Returns a new [V1PlaylistDTO] instance.
  V1PlaylistDTO({
    this.id,
    this.title,
    this.imageUrl,
    this.trackCount,
    this.isMyPlaylist,
    this.participantAvatars = const [],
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
  String? imageUrl;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  int? trackCount;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? isMyPlaylist;

  List<String> participantAvatars;

  @override
  bool operator ==(Object other) => identical(this, other) || other is V1PlaylistDTO &&
    other.id == id &&
    other.title == title &&
    other.imageUrl == imageUrl &&
    other.trackCount == trackCount &&
    other.isMyPlaylist == isMyPlaylist &&
    _deepEquality.equals(other.participantAvatars, participantAvatars);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (id == null ? 0 : id!.hashCode) +
    (title == null ? 0 : title!.hashCode) +
    (imageUrl == null ? 0 : imageUrl!.hashCode) +
    (trackCount == null ? 0 : trackCount!.hashCode) +
    (isMyPlaylist == null ? 0 : isMyPlaylist!.hashCode) +
    (participantAvatars.hashCode);

  @override
  String toString() => 'V1PlaylistDTO[id=$id, title=$title, imageUrl=$imageUrl, trackCount=$trackCount, isMyPlaylist=$isMyPlaylist, participantAvatars=$participantAvatars]';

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
    if (this.imageUrl != null) {
      json[r'image_url'] = this.imageUrl;
    } else {
      json[r'image_url'] = null;
    }
    if (this.trackCount != null) {
      json[r'track_count'] = this.trackCount;
    } else {
      json[r'track_count'] = null;
    }
    if (this.isMyPlaylist != null) {
      json[r'is_my_playlist'] = this.isMyPlaylist;
    } else {
      json[r'is_my_playlist'] = null;
    }
      json[r'participant_avatars'] = this.participantAvatars;
    return json;
  }

  /// Returns a new [V1PlaylistDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static V1PlaylistDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return V1PlaylistDTO(
        id: mapValueOfType<String>(json, r'id'),
        title: mapValueOfType<String>(json, r'title'),
        imageUrl: mapValueOfType<String>(json, r'image_url'),
        trackCount: mapValueOfType<int>(json, r'track_count'),
        isMyPlaylist: mapValueOfType<bool>(json, r'is_my_playlist'),
        participantAvatars: json[r'participant_avatars'] is Iterable
            ? (json[r'participant_avatars'] as Iterable).cast<String>().toList(growable: false)
            : const [],
      );
    }
    return null;
  }

  static List<V1PlaylistDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <V1PlaylistDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = V1PlaylistDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, V1PlaylistDTO> mapFromJson(dynamic json) {
    final map = <String, V1PlaylistDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = V1PlaylistDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of V1PlaylistDTO-objects as value to a dart map
  static Map<String, List<V1PlaylistDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<V1PlaylistDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = V1PlaylistDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

