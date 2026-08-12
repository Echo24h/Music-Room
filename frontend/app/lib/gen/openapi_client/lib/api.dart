//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

library openapi.api;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:collection/collection.dart';
import 'package:http/http.dart';
import 'package:intl/intl.dart';
import 'package:meta/meta.dart';

part 'api_client.dart';
part 'api_helper.dart';
part 'api_exception.dart';
part 'auth/authentication.dart';
part 'auth/api_key_auth.dart';
part 'auth/oauth.dart';
part 'auth/http_basic_auth.dart';
part 'auth/http_bearer_auth.dart';

part 'api/event_service_api.dart';
part 'api/music_service_api.dart';
part 'api/user_service_api.dart';

part 'model/protobuf_any.dart';
part 'model/rpc_status.dart';
part 'model/v1_friend_dto.dart';
part 'model/v1_get_friend_response.dart';
part 'model/v1_get_friends_response.dart';
part 'model/v1_get_music_event_response.dart';
part 'model/v1_get_music_events_response.dart';
part 'model/v1_get_playlists_response.dart';
part 'model/v1_get_song_detail_response.dart';
part 'model/v1_get_song_response.dart';
part 'model/v1_get_songs_response.dart';
part 'model/v1_get_user_response.dart';
part 'model/v1_music_event_dto.dart';
part 'model/v1_playback_state_dto.dart';
part 'model/v1_playlist_dto.dart';
part 'model/v1_search_songs_response.dart';
part 'model/v1_song_dto.dart';
part 'model/v1_song_detail_dto.dart';
part 'model/v1_user_dto.dart';


/// An [ApiClient] instance that uses the default values obtained from
/// the OpenAPI specification file.
var defaultApiClient = ApiClient();

const _delimiters = {'csv': ',', 'ssv': ' ', 'tsv': '\t', 'pipes': '|'};
const _dateEpochMarker = 'epoch';
const _deepEquality = DeepCollectionEquality();
final _dateFormatter = DateFormat('yyyy-MM-dd');
final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

bool _isEpochMarker(String? pattern) => pattern == _dateEpochMarker || pattern == '/$_dateEpochMarker/';
