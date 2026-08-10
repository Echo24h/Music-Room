//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class V1SongDetailDTO {
  /// Returns a new [V1SongDetailDTO] instance.
  V1SongDetailDTO({
    this.song,
    this.playbackState,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  V1SongDTO? song;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  V1PlaybackStateDTO? playbackState;

  @override
  bool operator ==(Object other) => identical(this, other) || other is V1SongDetailDTO &&
    other.song == song &&
    other.playbackState == playbackState;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (song == null ? 0 : song!.hashCode) +
    (playbackState == null ? 0 : playbackState!.hashCode);

  @override
  String toString() => 'V1SongDetailDTO[song=$song, playbackState=$playbackState]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.song != null) {
      json[r'song'] = this.song;
    } else {
      json[r'song'] = null;
    }
    if (this.playbackState != null) {
      json[r'playback_state'] = this.playbackState;
    } else {
      json[r'playback_state'] = null;
    }
    return json;
  }

  /// Returns a new [V1SongDetailDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static V1SongDetailDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return V1SongDetailDTO(
        song: V1SongDTO.fromJson(json[r'song']),
        playbackState: V1PlaybackStateDTO.fromJson(json[r'playback_state']),
      );
    }
    return null;
  }

  static List<V1SongDetailDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <V1SongDetailDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = V1SongDetailDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, V1SongDetailDTO> mapFromJson(dynamic json) {
    final map = <String, V1SongDetailDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = V1SongDetailDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of V1SongDetailDTO-objects as value to a dart map
  static Map<String, List<V1SongDetailDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<V1SongDetailDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = V1SongDetailDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

