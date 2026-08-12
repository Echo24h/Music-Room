//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;

class V1GetMusicEventsResponse {
  /// Returns a new [V1GetMusicEventsResponse] instance.
  V1GetMusicEventsResponse({
    this.events = const [],
  });

  List<V1MusicEventDTO> events;

  @override
  bool operator ==(Object other) => identical(this, other) || other is V1GetMusicEventsResponse &&
    _deepEquality.equals(other.events, events);

  @override
  int get hashCode =>
    // ignore: unnecessary_parenthesis
    (events.hashCode);

  @override
  String toString() => 'V1GetMusicEventsResponse[events=$events]';

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};
      json[r'events'] = this.events;
    return json;
  }

  /// Returns a new [V1GetMusicEventsResponse] instance and imports its values from
  /// [value] if it's a [Map], null otherwise.
  // ignore: prefer_constructors_over_static_methods
  static V1GetMusicEventsResponse? fromJson(dynamic value) {
    if (value is Map) {
      final json = value.cast<String, dynamic>();

      // Ensure that the map contains the required keys.
      // Note 1: the values aren't checked for validity beyond being non-null.
      // Note 2: this code is stripped in release mode!
      assert(() {
        return true;
      }());

      return V1GetMusicEventsResponse(
        events: V1MusicEventDTO.listFromJson(json[r'events']),
      );
    }
    return null;
  }

  static List<V1GetMusicEventsResponse> listFromJson(dynamic json, {bool growable = false,}) {
    final result = <V1GetMusicEventsResponse>[];
    if (json is List && json.isNotEmpty) {
      for (final row in json) {
        final value = V1GetMusicEventsResponse.fromJson(row);
        if (value != null) {
          result.add(value);
        }
      }
    }
    return result.toList(growable: growable);
  }

  static Map<String, V1GetMusicEventsResponse> mapFromJson(dynamic json) {
    final map = <String, V1GetMusicEventsResponse>{};
    if (json is Map && json.isNotEmpty) {
      json = json.cast<String, dynamic>(); // ignore: parameter_assignments
      for (final entry in json.entries) {
        final value = V1GetMusicEventsResponse.fromJson(entry.value);
        if (value != null) {
          map[entry.key] = value;
        }
      }
    }
    return map;
  }

  // maps a json object with a list of V1GetMusicEventsResponse-objects as value to a dart map
  static Map<String, List<V1GetMusicEventsResponse>> mapListFromJson(dynamic json, {bool growable = false,}) {
    final map = <String, List<V1GetMusicEventsResponse>>{};
    if (json is Map && json.isNotEmpty) {
      // ignore: parameter_assignments
      json = json.cast<String, dynamic>();
      for (final entry in json.entries) {
        map[entry.key] = V1GetMusicEventsResponse.listFromJson(entry.value, growable: growable,);
      }
    }
    return map;
  }

  /// The list of required keys that must be present in a JSON.
  static const requiredKeys = <String>{
  };
}

