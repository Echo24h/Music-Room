//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class V1PlaybackStateDTO {
  /// Returns a new [V1PlaybackStateDTO] instance.
  V1PlaybackStateDTO({
    this.playing,
    this.currentPositionMs,
    this.updatedAtTimestamp,
  });

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  bool? playing;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? currentPositionMs;

  ///
  /// Please note: This property should have been non-nullable! Since the specification file
  /// does not include a default value (using the "default:" property), however, the generated
  /// source code must fall back to having a nullable type.
  /// Consider adding a "default:" property in the specification file to hide this note.
  ///
  String? updatedAtTimestamp;

  @override
  bool operator ==(Object other) => identical(this, other) || other is V1PlaybackStateDTO &&
    other.playing == playing &&
    other.currentPositionMs == currentPositionMs &&
    other.updatedAtTimestamp == updatedAtTimestamp;

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (playing == null ? 0 : playing!.hashCode) +
    (currentPositionMs == null ? 0 : currentPositionMs!.hashCode) +
    (updatedAtTimestamp == null ? 0 : updatedAtTimestamp!.hashCode);

  @override
  String toString() => 'V1PlaybackStateDTO[playing=$playing, currentPositionMs=$currentPositionMs, updatedAtTimestamp=$updatedAtTimestamp]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
    if (this.playing != null) {
      json[r'playing'] = this.playing;
    } else {
      json[r'playing'] = null;
    }
    if (this.currentPositionMs != null) {
      json[r'current_position_ms'] = this.currentPositionMs;
    } else {
      json[r'current_position_ms'] = null;
    }
    if (this.updatedAtTimestamp != null) {
      json[r'updated_at_timestamp'] = this.updatedAtTimestamp;
    } else {
      json[r'updated_at_timestamp'] = null;
    }
    return json;
  }

  /// Returns a new [V1PlaybackStateDTO] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static V1PlaybackStateDTO? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return V1PlaybackStateDTO(
        playing: mapValueOfType<bool>(json, r'playing'),
        currentPositionMs: mapValueOfType<String>(json, r'current_position_ms'),
        updatedAtTimestamp: mapValueOfType<String>(json, r'updated_at_timestamp'),
      );
    }
    return null;
  }

  static List<V1PlaybackStateDTO> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <V1PlaybackStateDTO>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = V1PlaybackStateDTO.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, V1PlaybackStateDTO> mapFromJson(dynamic json) {
    final map = <String, V1PlaybackStateDTO>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = V1PlaybackStateDTO.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of V1PlaybackStateDTO-objects as value to a dart map
  static Map<String, List<V1PlaybackStateDTO>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<V1PlaybackStateDTO>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = V1PlaybackStateDTO.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

