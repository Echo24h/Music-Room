// This is a generated file - do not edit.
//
// Generated from app/v1/contracts.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/any.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CloseStreamActionDTO extends $pb.GeneratedMessage {
  factory CloseStreamActionDTO() => create();

  CloseStreamActionDTO._();

  factory CloseStreamActionDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CloseStreamActionDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CloseStreamActionDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseStreamActionDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CloseStreamActionDTO copyWith(void Function(CloseStreamActionDTO) updates) =>
      super.copyWith((message) => updates(message as CloseStreamActionDTO))
          as CloseStreamActionDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CloseStreamActionDTO create() => CloseStreamActionDTO._();
  @$core.override
  CloseStreamActionDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CloseStreamActionDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CloseStreamActionDTO>(create);
  static CloseStreamActionDTO? _defaultInstance;
}

/// Fallback message for unhandled, generic, or raw binary payloads.
class RawPayloadDTO extends $pb.GeneratedMessage {
  factory RawPayloadDTO({
    $core.List<$core.int>? data,
  }) {
    final result = create();
    if (data != null) result.data = data;
    return result;
  }

  RawPayloadDTO._();

  factory RawPayloadDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RawPayloadDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RawPayloadDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RawPayloadDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RawPayloadDTO copyWith(void Function(RawPayloadDTO) updates) =>
      super.copyWith((message) => updates(message as RawPayloadDTO))
          as RawPayloadDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RawPayloadDTO create() => RawPayloadDTO._();
  @$core.override
  RawPayloadDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RawPayloadDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RawPayloadDTO>(create);
  static RawPayloadDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);
}

class SocketRequestDTO extends $pb.GeneratedMessage {
  factory SocketRequestDTO({
    $core.String? id,
    $core.String? event,
    $1.Any? payload,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (event != null) result.event = event;
    if (payload != null) result.payload = payload;
    return result;
  }

  SocketRequestDTO._();

  factory SocketRequestDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SocketRequestDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocketRequestDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'event')
    ..aOM<$1.Any>(3, _omitFieldNames ? '' : 'payload',
        subBuilder: $1.Any.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocketRequestDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocketRequestDTO copyWith(void Function(SocketRequestDTO) updates) =>
      super.copyWith((message) => updates(message as SocketRequestDTO))
          as SocketRequestDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SocketRequestDTO create() => SocketRequestDTO._();
  @$core.override
  SocketRequestDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SocketRequestDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocketRequestDTO>(create);
  static SocketRequestDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get event => $_getSZ(1);
  @$pb.TagNumber(2)
  set event($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEvent() => $_has(1);
  @$pb.TagNumber(2)
  void clearEvent() => $_clearField(2);

  /// Holds typed binary Protobuf payloads
  @$pb.TagNumber(3)
  $1.Any get payload => $_getN(2);
  @$pb.TagNumber(3)
  set payload($1.Any value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPayload() => $_has(2);
  @$pb.TagNumber(3)
  void clearPayload() => $_clearField(3);
  @$pb.TagNumber(3)
  $1.Any ensurePayload() => $_ensure(2);
}

class SocketResponseDTO extends $pb.GeneratedMessage {
  factory SocketResponseDTO({
    $core.String? id,
    $core.int? statusCode,
    $1.Any? data,
    $core.String? errorMessage,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (statusCode != null) result.statusCode = statusCode;
    if (data != null) result.data = data;
    if (errorMessage != null) result.errorMessage = errorMessage;
    return result;
  }

  SocketResponseDTO._();

  factory SocketResponseDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SocketResponseDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SocketResponseDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'statusCode')
    ..aOM<$1.Any>(3, _omitFieldNames ? '' : 'data', subBuilder: $1.Any.create)
    ..aOS(4, _omitFieldNames ? '' : 'errorMessage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocketResponseDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SocketResponseDTO copyWith(void Function(SocketResponseDTO) updates) =>
      super.copyWith((message) => updates(message as SocketResponseDTO))
          as SocketResponseDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SocketResponseDTO create() => SocketResponseDTO._();
  @$core.override
  SocketResponseDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SocketResponseDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SocketResponseDTO>(create);
  static SocketResponseDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get statusCode => $_getIZ(1);
  @$pb.TagNumber(2)
  set statusCode($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatusCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatusCode() => $_clearField(2);

  @$pb.TagNumber(3)
  $1.Any get data => $_getN(2);
  @$pb.TagNumber(3)
  set data($1.Any value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasData() => $_has(2);
  @$pb.TagNumber(3)
  void clearData() => $_clearField(3);
  @$pb.TagNumber(3)
  $1.Any ensureData() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get errorMessage => $_getSZ(3);
  @$pb.TagNumber(4)
  set errorMessage($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasErrorMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearErrorMessage() => $_clearField(4);
}

class SongDTO extends $pb.GeneratedMessage {
  factory SongDTO({
    $core.String? id,
    $core.String? title,
    $core.String? artist,
    $core.String? duration,
    $core.String? albumArtUrl,
    $core.bool? isLiked,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (artist != null) result.artist = artist;
    if (duration != null) result.duration = duration;
    if (albumArtUrl != null) result.albumArtUrl = albumArtUrl;
    if (isLiked != null) result.isLiked = isLiked;
    return result;
  }

  SongDTO._();

  factory SongDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SongDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SongDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'artist')
    ..aOS(4, _omitFieldNames ? '' : 'duration')
    ..aOS(5, _omitFieldNames ? '' : 'albumArtUrl')
    ..aOB(6, _omitFieldNames ? '' : 'isLiked')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDTO copyWith(void Function(SongDTO) updates) =>
      super.copyWith((message) => updates(message as SongDTO)) as SongDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SongDTO create() => SongDTO._();
  @$core.override
  SongDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SongDTO getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SongDTO>(create);
  static SongDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get artist => $_getSZ(2);
  @$pb.TagNumber(3)
  set artist($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasArtist() => $_has(2);
  @$pb.TagNumber(3)
  void clearArtist() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get duration => $_getSZ(3);
  @$pb.TagNumber(4)
  set duration($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDuration() => $_has(3);
  @$pb.TagNumber(4)
  void clearDuration() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get albumArtUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set albumArtUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAlbumArtUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearAlbumArtUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isLiked => $_getBF(5);
  @$pb.TagNumber(6)
  set isLiked($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsLiked() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsLiked() => $_clearField(6);
}

class SongDetailDTO extends $pb.GeneratedMessage {
  factory SongDetailDTO({
    SongDTO? song,
    PlaybackStateDTO? playbackState,
  }) {
    final result = create();
    if (song != null) result.song = song;
    if (playbackState != null) result.playbackState = playbackState;
    return result;
  }

  SongDetailDTO._();

  factory SongDetailDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SongDetailDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SongDetailDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<SongDTO>(1, _omitFieldNames ? '' : 'song', subBuilder: SongDTO.create)
    ..aOM<PlaybackStateDTO>(2, _omitFieldNames ? '' : 'playbackState',
        subBuilder: PlaybackStateDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDetailDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDetailDTO copyWith(void Function(SongDetailDTO) updates) =>
      super.copyWith((message) => updates(message as SongDetailDTO))
          as SongDetailDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SongDetailDTO create() => SongDetailDTO._();
  @$core.override
  SongDetailDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SongDetailDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SongDetailDTO>(create);
  static SongDetailDTO? _defaultInstance;

  @$pb.TagNumber(1)
  SongDTO get song => $_getN(0);
  @$pb.TagNumber(1)
  set song(SongDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSong() => $_has(0);
  @$pb.TagNumber(1)
  void clearSong() => $_clearField(1);
  @$pb.TagNumber(1)
  SongDTO ensureSong() => $_ensure(0);

  @$pb.TagNumber(2)
  PlaybackStateDTO get playbackState => $_getN(1);
  @$pb.TagNumber(2)
  set playbackState(PlaybackStateDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPlaybackState() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlaybackState() => $_clearField(2);
  @$pb.TagNumber(2)
  PlaybackStateDTO ensurePlaybackState() => $_ensure(1);
}

class PlaylistDTO extends $pb.GeneratedMessage {
  factory PlaylistDTO({
    $core.String? id,
    $core.String? title,
    $core.String? imageUrl,
    $core.int? trackCount,
    $core.bool? isMyPlaylist,
    $core.Iterable<$core.String>? participantAvatars,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (trackCount != null) result.trackCount = trackCount;
    if (isMyPlaylist != null) result.isMyPlaylist = isMyPlaylist;
    if (participantAvatars != null)
      result.participantAvatars.addAll(participantAvatars);
    return result;
  }

  PlaylistDTO._();

  factory PlaylistDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlaylistDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlaylistDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'imageUrl')
    ..aI(4, _omitFieldNames ? '' : 'trackCount')
    ..aOB(5, _omitFieldNames ? '' : 'isMyPlaylist')
    ..pPS(6, _omitFieldNames ? '' : 'participantAvatars')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaylistDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaylistDTO copyWith(void Function(PlaylistDTO) updates) =>
      super.copyWith((message) => updates(message as PlaylistDTO))
          as PlaylistDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlaylistDTO create() => PlaylistDTO._();
  @$core.override
  PlaylistDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlaylistDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlaylistDTO>(create);
  static PlaylistDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get imageUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set imageUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get trackCount => $_getIZ(3);
  @$pb.TagNumber(4)
  set trackCount($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTrackCount() => $_has(3);
  @$pb.TagNumber(4)
  void clearTrackCount() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isMyPlaylist => $_getBF(4);
  @$pb.TagNumber(5)
  set isMyPlaylist($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsMyPlaylist() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsMyPlaylist() => $_clearField(5);

  @$pb.TagNumber(6)
  $pb.PbList<$core.String> get participantAvatars => $_getList(5);
}

class GetPlaylistsRequest extends $pb.GeneratedMessage {
  factory GetPlaylistsRequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  GetPlaylistsRequest._();

  factory GetPlaylistsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPlaylistsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPlaylistsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistsRequest copyWith(void Function(GetPlaylistsRequest) updates) =>
      super.copyWith((message) => updates(message as GetPlaylistsRequest))
          as GetPlaylistsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPlaylistsRequest create() => GetPlaylistsRequest._();
  @$core.override
  GetPlaylistsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPlaylistsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPlaylistsRequest>(create);
  static GetPlaylistsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GetPlaylistsResponse extends $pb.GeneratedMessage {
  factory GetPlaylistsResponse({
    $core.Iterable<PlaylistDTO>? playlists,
  }) {
    final result = create();
    if (playlists != null) result.playlists.addAll(playlists);
    return result;
  }

  GetPlaylistsResponse._();

  factory GetPlaylistsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPlaylistsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPlaylistsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..pPM<PlaylistDTO>(1, _omitFieldNames ? '' : 'playlists',
        subBuilder: PlaylistDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistsResponse copyWith(void Function(GetPlaylistsResponse) updates) =>
      super.copyWith((message) => updates(message as GetPlaylistsResponse))
          as GetPlaylistsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPlaylistsResponse create() => GetPlaylistsResponse._();
  @$core.override
  GetPlaylistsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPlaylistsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPlaylistsResponse>(create);
  static GetPlaylistsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PlaylistDTO> get playlists => $_getList(0);
}

class GetPlaylistRequest extends $pb.GeneratedMessage {
  factory GetPlaylistRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetPlaylistRequest._();

  factory GetPlaylistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPlaylistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPlaylistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistRequest copyWith(void Function(GetPlaylistRequest) updates) =>
      super.copyWith((message) => updates(message as GetPlaylistRequest))
          as GetPlaylistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPlaylistRequest create() => GetPlaylistRequest._();
  @$core.override
  GetPlaylistRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPlaylistRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPlaylistRequest>(create);
  static GetPlaylistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetSongsRequest extends $pb.GeneratedMessage {
  factory GetSongsRequest({
    $core.String? playlistId,
  }) {
    final result = create();
    if (playlistId != null) result.playlistId = playlistId;
    return result;
  }

  GetSongsRequest._();

  factory GetSongsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'playlistId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongsRequest copyWith(void Function(GetSongsRequest) updates) =>
      super.copyWith((message) => updates(message as GetSongsRequest))
          as GetSongsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongsRequest create() => GetSongsRequest._();
  @$core.override
  GetSongsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongsRequest>(create);
  static GetSongsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playlistId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playlistId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylistId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylistId() => $_clearField(1);
}

class GetSongsResponse extends $pb.GeneratedMessage {
  factory GetSongsResponse({
    $core.Iterable<SongDTO>? songs,
  }) {
    final result = create();
    if (songs != null) result.songs.addAll(songs);
    return result;
  }

  GetSongsResponse._();

  factory GetSongsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..pPM<SongDTO>(1, _omitFieldNames ? '' : 'songs',
        subBuilder: SongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongsResponse copyWith(void Function(GetSongsResponse) updates) =>
      super.copyWith((message) => updates(message as GetSongsResponse))
          as GetSongsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongsResponse create() => GetSongsResponse._();
  @$core.override
  GetSongsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongsResponse>(create);
  static GetSongsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SongDTO> get songs => $_getList(0);
}

class GetSongRequest extends $pb.GeneratedMessage {
  factory GetSongRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetSongRequest._();

  factory GetSongRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongRequest copyWith(void Function(GetSongRequest) updates) =>
      super.copyWith((message) => updates(message as GetSongRequest))
          as GetSongRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongRequest create() => GetSongRequest._();
  @$core.override
  GetSongRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongRequest>(create);
  static GetSongRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetSongResponse extends $pb.GeneratedMessage {
  factory GetSongResponse({
    SongDTO? song,
  }) {
    final result = create();
    if (song != null) result.song = song;
    return result;
  }

  GetSongResponse._();

  factory GetSongResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<SongDTO>(1, _omitFieldNames ? '' : 'song', subBuilder: SongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongResponse copyWith(void Function(GetSongResponse) updates) =>
      super.copyWith((message) => updates(message as GetSongResponse))
          as GetSongResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongResponse create() => GetSongResponse._();
  @$core.override
  GetSongResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongResponse>(create);
  static GetSongResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SongDTO get song => $_getN(0);
  @$pb.TagNumber(1)
  set song(SongDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSong() => $_has(0);
  @$pb.TagNumber(1)
  void clearSong() => $_clearField(1);
  @$pb.TagNumber(1)
  SongDTO ensureSong() => $_ensure(0);
}

class SearchSongsRequest extends $pb.GeneratedMessage {
  factory SearchSongsRequest({
    $core.String? query,
  }) {
    final result = create();
    if (query != null) result.query = query;
    return result;
  }

  SearchSongsRequest._();

  factory SearchSongsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchSongsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchSongsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'query')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchSongsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchSongsRequest copyWith(void Function(SearchSongsRequest) updates) =>
      super.copyWith((message) => updates(message as SearchSongsRequest))
          as SearchSongsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchSongsRequest create() => SearchSongsRequest._();
  @$core.override
  SearchSongsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchSongsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchSongsRequest>(create);
  static SearchSongsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get query => $_getSZ(0);
  @$pb.TagNumber(1)
  set query($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasQuery() => $_has(0);
  @$pb.TagNumber(1)
  void clearQuery() => $_clearField(1);
}

class SearchSongsResponse extends $pb.GeneratedMessage {
  factory SearchSongsResponse({
    $core.Iterable<SongDTO>? songs,
  }) {
    final result = create();
    if (songs != null) result.songs.addAll(songs);
    return result;
  }

  SearchSongsResponse._();

  factory SearchSongsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SearchSongsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SearchSongsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..pPM<SongDTO>(1, _omitFieldNames ? '' : 'songs',
        subBuilder: SongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchSongsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SearchSongsResponse copyWith(void Function(SearchSongsResponse) updates) =>
      super.copyWith((message) => updates(message as SearchSongsResponse))
          as SearchSongsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SearchSongsResponse create() => SearchSongsResponse._();
  @$core.override
  SearchSongsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SearchSongsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SearchSongsResponse>(create);
  static SearchSongsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<SongDTO> get songs => $_getList(0);
}

class WatchSongsRequest extends $pb.GeneratedMessage {
  factory WatchSongsRequest({
    $core.String? filter,
  }) {
    final result = create();
    if (filter != null) result.filter = filter;
    return result;
  }

  WatchSongsRequest._();

  factory WatchSongsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WatchSongsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchSongsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'filter')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongsRequest copyWith(void Function(WatchSongsRequest) updates) =>
      super.copyWith((message) => updates(message as WatchSongsRequest))
          as WatchSongsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WatchSongsRequest create() => WatchSongsRequest._();
  @$core.override
  WatchSongsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WatchSongsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchSongsRequest>(create);
  static WatchSongsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get filter => $_getSZ(0);
  @$pb.TagNumber(1)
  set filter($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFilter() => $_has(0);
  @$pb.TagNumber(1)
  void clearFilter() => $_clearField(1);
}

class SyncSongsRequest extends $pb.GeneratedMessage {
  factory SyncSongsRequest({
    $core.String? filter,
  }) {
    final result = create();
    if (filter != null) result.filter = filter;
    return result;
  }

  SyncSongsRequest._();

  factory SyncSongsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncSongsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncSongsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'filter')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongsRequest copyWith(void Function(SyncSongsRequest) updates) =>
      super.copyWith((message) => updates(message as SyncSongsRequest))
          as SyncSongsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncSongsRequest create() => SyncSongsRequest._();
  @$core.override
  SyncSongsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncSongsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncSongsRequest>(create);
  static SyncSongsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get filter => $_getSZ(0);
  @$pb.TagNumber(1)
  set filter($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFilter() => $_has(0);
  @$pb.TagNumber(1)
  void clearFilter() => $_clearField(1);
}

enum SyncSongsResponse_Event { songAdded, songDeleted, heartbeat, notSet }

class SyncSongsResponse extends $pb.GeneratedMessage {
  factory SyncSongsResponse({
    SongAddedDTO? songAdded,
    SongDeletedDTO? songDeleted,
    ServerHeartbeatDTO? heartbeat,
  }) {
    final result = create();
    if (songAdded != null) result.songAdded = songAdded;
    if (songDeleted != null) result.songDeleted = songDeleted;
    if (heartbeat != null) result.heartbeat = heartbeat;
    return result;
  }

  SyncSongsResponse._();

  factory SyncSongsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncSongsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SyncSongsResponse_Event>
      _SyncSongsResponse_EventByTag = {
    1: SyncSongsResponse_Event.songAdded,
    2: SyncSongsResponse_Event.songDeleted,
    3: SyncSongsResponse_Event.heartbeat,
    0: SyncSongsResponse_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncSongsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2, 3])
    ..aOM<SongAddedDTO>(1, _omitFieldNames ? '' : 'songAdded',
        subBuilder: SongAddedDTO.create)
    ..aOM<SongDeletedDTO>(2, _omitFieldNames ? '' : 'songDeleted',
        subBuilder: SongDeletedDTO.create)
    ..aOM<ServerHeartbeatDTO>(3, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: ServerHeartbeatDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongsResponse copyWith(void Function(SyncSongsResponse) updates) =>
      super.copyWith((message) => updates(message as SyncSongsResponse))
          as SyncSongsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncSongsResponse create() => SyncSongsResponse._();
  @$core.override
  SyncSongsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncSongsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncSongsResponse>(create);
  static SyncSongsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  SyncSongsResponse_Event whichEvent() =>
      _SyncSongsResponse_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SongAddedDTO get songAdded => $_getN(0);
  @$pb.TagNumber(1)
  set songAdded(SongAddedDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongAdded() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongAdded() => $_clearField(1);
  @$pb.TagNumber(1)
  SongAddedDTO ensureSongAdded() => $_ensure(0);

  @$pb.TagNumber(2)
  SongDeletedDTO get songDeleted => $_getN(1);
  @$pb.TagNumber(2)
  set songDeleted(SongDeletedDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSongDeleted() => $_has(1);
  @$pb.TagNumber(2)
  void clearSongDeleted() => $_clearField(2);
  @$pb.TagNumber(2)
  SongDeletedDTO ensureSongDeleted() => $_ensure(1);

  @$pb.TagNumber(3)
  ServerHeartbeatDTO get heartbeat => $_getN(2);
  @$pb.TagNumber(3)
  set heartbeat(ServerHeartbeatDTO value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartbeat() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartbeat() => $_clearField(3);
  @$pb.TagNumber(3)
  ServerHeartbeatDTO ensureHeartbeat() => $_ensure(2);
}

class UpdateProgressDTO extends $pb.GeneratedMessage {
  factory UpdateProgressDTO({
    $fixnum.Int64? positionMs,
  }) {
    final result = create();
    if (positionMs != null) result.positionMs = positionMs;
    return result;
  }

  UpdateProgressDTO._();

  factory UpdateProgressDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UpdateProgressDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UpdateProgressDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'positionMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProgressDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UpdateProgressDTO copyWith(void Function(UpdateProgressDTO) updates) =>
      super.copyWith((message) => updates(message as UpdateProgressDTO))
          as UpdateProgressDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UpdateProgressDTO create() => UpdateProgressDTO._();
  @$core.override
  UpdateProgressDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UpdateProgressDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<UpdateProgressDTO>(create);
  static UpdateProgressDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get positionMs => $_getI64(0);
  @$pb.TagNumber(1)
  set positionMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPositionMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearPositionMs() => $_clearField(1);
}

class PlaySongActionDTO extends $pb.GeneratedMessage {
  factory PlaySongActionDTO({
    $fixnum.Int64? startPositionMs,
  }) {
    final result = create();
    if (startPositionMs != null) result.startPositionMs = startPositionMs;
    return result;
  }

  PlaySongActionDTO._();

  factory PlaySongActionDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlaySongActionDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlaySongActionDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'startPositionMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaySongActionDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaySongActionDTO copyWith(void Function(PlaySongActionDTO) updates) =>
      super.copyWith((message) => updates(message as PlaySongActionDTO))
          as PlaySongActionDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlaySongActionDTO create() => PlaySongActionDTO._();
  @$core.override
  PlaySongActionDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlaySongActionDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlaySongActionDTO>(create);
  static PlaySongActionDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get startPositionMs => $_getI64(0);
  @$pb.TagNumber(1)
  set startPositionMs($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartPositionMs() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartPositionMs() => $_clearField(1);
}

class PlaybackStateDTO extends $pb.GeneratedMessage {
  factory PlaybackStateDTO({
    $core.bool? playing,
    $fixnum.Int64? currentPositionMs,
    $fixnum.Int64? updatedAtTimestamp,
  }) {
    final result = create();
    if (playing != null) result.playing = playing;
    if (currentPositionMs != null) result.currentPositionMs = currentPositionMs;
    if (updatedAtTimestamp != null)
      result.updatedAtTimestamp = updatedAtTimestamp;
    return result;
  }

  PlaybackStateDTO._();

  factory PlaybackStateDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlaybackStateDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlaybackStateDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOB(1, _omitFieldNames ? '' : 'playing')
    ..aInt64(2, _omitFieldNames ? '' : 'currentPositionMs')
    ..aInt64(3, _omitFieldNames ? '' : 'updatedAtTimestamp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaybackStateDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaybackStateDTO copyWith(void Function(PlaybackStateDTO) updates) =>
      super.copyWith((message) => updates(message as PlaybackStateDTO))
          as PlaybackStateDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlaybackStateDTO create() => PlaybackStateDTO._();
  @$core.override
  PlaybackStateDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlaybackStateDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlaybackStateDTO>(create);
  static PlaybackStateDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get playing => $_getBF(0);
  @$pb.TagNumber(1)
  set playing($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaying() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaying() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get currentPositionMs => $_getI64(1);
  @$pb.TagNumber(2)
  set currentPositionMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrentPositionMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrentPositionMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get updatedAtTimestamp => $_getI64(2);
  @$pb.TagNumber(3)
  set updatedAtTimestamp($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdatedAtTimestamp() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdatedAtTimestamp() => $_clearField(3);
}

enum SyncSongDetailRequest_Action { playSong, updateProgress, notSet }

class SyncSongDetailRequest extends $pb.GeneratedMessage {
  factory SyncSongDetailRequest({
    PlaySongActionDTO? playSong,
    UpdateProgressDTO? updateProgress,
  }) {
    final result = create();
    if (playSong != null) result.playSong = playSong;
    if (updateProgress != null) result.updateProgress = updateProgress;
    return result;
  }

  SyncSongDetailRequest._();

  factory SyncSongDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncSongDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SyncSongDetailRequest_Action>
      _SyncSongDetailRequest_ActionByTag = {
    1: SyncSongDetailRequest_Action.playSong,
    2: SyncSongDetailRequest_Action.updateProgress,
    0: SyncSongDetailRequest_Action.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncSongDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<PlaySongActionDTO>(1, _omitFieldNames ? '' : 'playSong',
        subBuilder: PlaySongActionDTO.create)
    ..aOM<UpdateProgressDTO>(2, _omitFieldNames ? '' : 'updateProgress',
        subBuilder: UpdateProgressDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongDetailRequest copyWith(
          void Function(SyncSongDetailRequest) updates) =>
      super.copyWith((message) => updates(message as SyncSongDetailRequest))
          as SyncSongDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncSongDetailRequest create() => SyncSongDetailRequest._();
  @$core.override
  SyncSongDetailRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncSongDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncSongDetailRequest>(create);
  static SyncSongDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SyncSongDetailRequest_Action whichAction() =>
      _SyncSongDetailRequest_ActionByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearAction() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  PlaySongActionDTO get playSong => $_getN(0);
  @$pb.TagNumber(1)
  set playSong(PlaySongActionDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaySong() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaySong() => $_clearField(1);
  @$pb.TagNumber(1)
  PlaySongActionDTO ensurePlaySong() => $_ensure(0);

  @$pb.TagNumber(2)
  UpdateProgressDTO get updateProgress => $_getN(1);
  @$pb.TagNumber(2)
  set updateProgress(UpdateProgressDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateProgress() => $_clearField(2);
  @$pb.TagNumber(2)
  UpdateProgressDTO ensureUpdateProgress() => $_ensure(1);
}

enum SyncSongDetailResponse_Action { playSong, updateProgress, notSet }

class SyncSongDetailResponse extends $pb.GeneratedMessage {
  factory SyncSongDetailResponse({
    PlaySongActionDTO? playSong,
    UpdateProgressDTO? updateProgress,
  }) {
    final result = create();
    if (playSong != null) result.playSong = playSong;
    if (updateProgress != null) result.updateProgress = updateProgress;
    return result;
  }

  SyncSongDetailResponse._();

  factory SyncSongDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SyncSongDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, SyncSongDetailResponse_Action>
      _SyncSongDetailResponse_ActionByTag = {
    1: SyncSongDetailResponse_Action.playSong,
    2: SyncSongDetailResponse_Action.updateProgress,
    0: SyncSongDetailResponse_Action.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SyncSongDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<PlaySongActionDTO>(1, _omitFieldNames ? '' : 'playSong',
        subBuilder: PlaySongActionDTO.create)
    ..aOM<UpdateProgressDTO>(2, _omitFieldNames ? '' : 'updateProgress',
        subBuilder: UpdateProgressDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SyncSongDetailResponse copyWith(
          void Function(SyncSongDetailResponse) updates) =>
      super.copyWith((message) => updates(message as SyncSongDetailResponse))
          as SyncSongDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SyncSongDetailResponse create() => SyncSongDetailResponse._();
  @$core.override
  SyncSongDetailResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SyncSongDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SyncSongDetailResponse>(create);
  static SyncSongDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  SyncSongDetailResponse_Action whichAction() =>
      _SyncSongDetailResponse_ActionByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearAction() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  PlaySongActionDTO get playSong => $_getN(0);
  @$pb.TagNumber(1)
  set playSong(PlaySongActionDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaySong() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaySong() => $_clearField(1);
  @$pb.TagNumber(1)
  PlaySongActionDTO ensurePlaySong() => $_ensure(0);

  @$pb.TagNumber(2)
  UpdateProgressDTO get updateProgress => $_getN(1);
  @$pb.TagNumber(2)
  set updateProgress(UpdateProgressDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateProgress() => $_clearField(2);
  @$pb.TagNumber(2)
  UpdateProgressDTO ensureUpdateProgress() => $_ensure(1);
}

class GetSongDetailRequest extends $pb.GeneratedMessage {
  factory GetSongDetailRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetSongDetailRequest._();

  factory GetSongDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongDetailRequest copyWith(void Function(GetSongDetailRequest) updates) =>
      super.copyWith((message) => updates(message as GetSongDetailRequest))
          as GetSongDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongDetailRequest create() => GetSongDetailRequest._();
  @$core.override
  GetSongDetailRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongDetailRequest>(create);
  static GetSongDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetSongDetailResponse extends $pb.GeneratedMessage {
  factory GetSongDetailResponse({
    SongDetailDTO? songDetail,
  }) {
    final result = create();
    if (songDetail != null) result.songDetail = songDetail;
    return result;
  }

  GetSongDetailResponse._();

  factory GetSongDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetSongDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetSongDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<SongDetailDTO>(1, _omitFieldNames ? '' : 'songDetail',
        subBuilder: SongDetailDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetSongDetailResponse copyWith(
          void Function(GetSongDetailResponse) updates) =>
      super.copyWith((message) => updates(message as GetSongDetailResponse))
          as GetSongDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetSongDetailResponse create() => GetSongDetailResponse._();
  @$core.override
  GetSongDetailResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetSongDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetSongDetailResponse>(create);
  static GetSongDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  SongDetailDTO get songDetail => $_getN(0);
  @$pb.TagNumber(1)
  set songDetail(SongDetailDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongDetail() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongDetail() => $_clearField(1);
  @$pb.TagNumber(1)
  SongDetailDTO ensureSongDetail() => $_ensure(0);
}

class WatchSongDetailRequest extends $pb.GeneratedMessage {
  factory WatchSongDetailRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  WatchSongDetailRequest._();

  factory WatchSongDetailRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WatchSongDetailRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchSongDetailRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongDetailRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongDetailRequest copyWith(
          void Function(WatchSongDetailRequest) updates) =>
      super.copyWith((message) => updates(message as WatchSongDetailRequest))
          as WatchSongDetailRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WatchSongDetailRequest create() => WatchSongDetailRequest._();
  @$core.override
  WatchSongDetailRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WatchSongDetailRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchSongDetailRequest>(create);
  static WatchSongDetailRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

enum WatchSongDetailResponse_Update { songDetail, playbackState, notSet }

class WatchSongDetailResponse extends $pb.GeneratedMessage {
  factory WatchSongDetailResponse({
    SongDetailDTO? songDetail,
    PlaybackStateDTO? playbackState,
  }) {
    final result = create();
    if (songDetail != null) result.songDetail = songDetail;
    if (playbackState != null) result.playbackState = playbackState;
    return result;
  }

  WatchSongDetailResponse._();

  factory WatchSongDetailResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WatchSongDetailResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, WatchSongDetailResponse_Update>
      _WatchSongDetailResponse_UpdateByTag = {
    1: WatchSongDetailResponse_Update.songDetail,
    2: WatchSongDetailResponse_Update.playbackState,
    0: WatchSongDetailResponse_Update.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchSongDetailResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<SongDetailDTO>(1, _omitFieldNames ? '' : 'songDetail',
        subBuilder: SongDetailDTO.create)
    ..aOM<PlaybackStateDTO>(2, _omitFieldNames ? '' : 'playbackState',
        subBuilder: PlaybackStateDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongDetailResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongDetailResponse copyWith(
          void Function(WatchSongDetailResponse) updates) =>
      super.copyWith((message) => updates(message as WatchSongDetailResponse))
          as WatchSongDetailResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WatchSongDetailResponse create() => WatchSongDetailResponse._();
  @$core.override
  WatchSongDetailResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WatchSongDetailResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchSongDetailResponse>(create);
  static WatchSongDetailResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  WatchSongDetailResponse_Update whichUpdate() =>
      _WatchSongDetailResponse_UpdateByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  void clearUpdate() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SongDetailDTO get songDetail => $_getN(0);
  @$pb.TagNumber(1)
  set songDetail(SongDetailDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongDetail() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongDetail() => $_clearField(1);
  @$pb.TagNumber(1)
  SongDetailDTO ensureSongDetail() => $_ensure(0);

  @$pb.TagNumber(2)
  PlaybackStateDTO get playbackState => $_getN(1);
  @$pb.TagNumber(2)
  set playbackState(PlaybackStateDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPlaybackState() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlaybackState() => $_clearField(2);
  @$pb.TagNumber(2)
  PlaybackStateDTO ensurePlaybackState() => $_ensure(1);
}

enum WatchSongsResponse_Event { songAdded, songDeleted, heartbeat, notSet }

class WatchSongsResponse extends $pb.GeneratedMessage {
  factory WatchSongsResponse({
    SongAddedDTO? songAdded,
    SongDeletedDTO? songDeleted,
    ServerHeartbeatDTO? heartbeat,
  }) {
    final result = create();
    if (songAdded != null) result.songAdded = songAdded;
    if (songDeleted != null) result.songDeleted = songDeleted;
    if (heartbeat != null) result.heartbeat = heartbeat;
    return result;
  }

  WatchSongsResponse._();

  factory WatchSongsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WatchSongsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, WatchSongsResponse_Event>
      _WatchSongsResponse_EventByTag = {
    1: WatchSongsResponse_Event.songAdded,
    2: WatchSongsResponse_Event.songDeleted,
    3: WatchSongsResponse_Event.heartbeat,
    0: WatchSongsResponse_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WatchSongsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2, 3])
    ..aOM<SongAddedDTO>(1, _omitFieldNames ? '' : 'songAdded',
        subBuilder: SongAddedDTO.create)
    ..aOM<SongDeletedDTO>(2, _omitFieldNames ? '' : 'songDeleted',
        subBuilder: SongDeletedDTO.create)
    ..aOM<ServerHeartbeatDTO>(3, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: ServerHeartbeatDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WatchSongsResponse copyWith(void Function(WatchSongsResponse) updates) =>
      super.copyWith((message) => updates(message as WatchSongsResponse))
          as WatchSongsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WatchSongsResponse create() => WatchSongsResponse._();
  @$core.override
  WatchSongsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WatchSongsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WatchSongsResponse>(create);
  static WatchSongsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  WatchSongsResponse_Event whichEvent() =>
      _WatchSongsResponse_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  SongAddedDTO get songAdded => $_getN(0);
  @$pb.TagNumber(1)
  set songAdded(SongAddedDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongAdded() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongAdded() => $_clearField(1);
  @$pb.TagNumber(1)
  SongAddedDTO ensureSongAdded() => $_ensure(0);

  @$pb.TagNumber(2)
  SongDeletedDTO get songDeleted => $_getN(1);
  @$pb.TagNumber(2)
  set songDeleted(SongDeletedDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSongDeleted() => $_has(1);
  @$pb.TagNumber(2)
  void clearSongDeleted() => $_clearField(2);
  @$pb.TagNumber(2)
  SongDeletedDTO ensureSongDeleted() => $_ensure(1);

  @$pb.TagNumber(3)
  ServerHeartbeatDTO get heartbeat => $_getN(2);
  @$pb.TagNumber(3)
  set heartbeat(ServerHeartbeatDTO value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartbeat() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartbeat() => $_clearField(3);
  @$pb.TagNumber(3)
  ServerHeartbeatDTO ensureHeartbeat() => $_ensure(2);
}

/// Sub-messages definitions for each variant
class SongAddedDTO extends $pb.GeneratedMessage {
  factory SongAddedDTO({
    SongDTO? song,
  }) {
    final result = create();
    if (song != null) result.song = song;
    return result;
  }

  SongAddedDTO._();

  factory SongAddedDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SongAddedDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SongAddedDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<SongDTO>(1, _omitFieldNames ? '' : 'song', subBuilder: SongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongAddedDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongAddedDTO copyWith(void Function(SongAddedDTO) updates) =>
      super.copyWith((message) => updates(message as SongAddedDTO))
          as SongAddedDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SongAddedDTO create() => SongAddedDTO._();
  @$core.override
  SongAddedDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SongAddedDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SongAddedDTO>(create);
  static SongAddedDTO? _defaultInstance;

  @$pb.TagNumber(1)
  SongDTO get song => $_getN(0);
  @$pb.TagNumber(1)
  set song(SongDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSong() => $_has(0);
  @$pb.TagNumber(1)
  void clearSong() => $_clearField(1);
  @$pb.TagNumber(1)
  SongDTO ensureSong() => $_ensure(0);
}

class SongDeletedDTO extends $pb.GeneratedMessage {
  factory SongDeletedDTO({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  SongDeletedDTO._();

  factory SongDeletedDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SongDeletedDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SongDeletedDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDeletedDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SongDeletedDTO copyWith(void Function(SongDeletedDTO) updates) =>
      super.copyWith((message) => updates(message as SongDeletedDTO))
          as SongDeletedDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SongDeletedDTO create() => SongDeletedDTO._();
  @$core.override
  SongDeletedDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SongDeletedDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SongDeletedDTO>(create);
  static SongDeletedDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class ServerHeartbeatDTO extends $pb.GeneratedMessage {
  factory ServerHeartbeatDTO({
    $fixnum.Int64? timestamp,
  }) {
    final result = create();
    if (timestamp != null) result.timestamp = timestamp;
    return result;
  }

  ServerHeartbeatDTO._();

  factory ServerHeartbeatDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ServerHeartbeatDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerHeartbeatDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'timestamp')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerHeartbeatDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerHeartbeatDTO copyWith(void Function(ServerHeartbeatDTO) updates) =>
      super.copyWith((message) => updates(message as ServerHeartbeatDTO))
          as ServerHeartbeatDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ServerHeartbeatDTO create() => ServerHeartbeatDTO._();
  @$core.override
  ServerHeartbeatDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ServerHeartbeatDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerHeartbeatDTO>(create);
  static ServerHeartbeatDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get timestamp => $_getI64(0);
  @$pb.TagNumber(1)
  set timestamp($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTimestamp() => $_has(0);
  @$pb.TagNumber(1)
  void clearTimestamp() => $_clearField(1);
}

class UserDTO extends $pb.GeneratedMessage {
  factory UserDTO({
    $core.String? id,
    $core.String? username,
    $core.String? avatarUrl,
    $core.Iterable<PlaylistDTO>? playlists,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (username != null) result.username = username;
    if (avatarUrl != null) result.avatarUrl = avatarUrl;
    if (playlists != null) result.playlists.addAll(playlists);
    return result;
  }

  UserDTO._();

  factory UserDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory UserDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'UserDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'avatarUrl')
    ..pPM<PlaylistDTO>(4, _omitFieldNames ? '' : 'playlists',
        subBuilder: PlaylistDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  UserDTO copyWith(void Function(UserDTO) updates) =>
      super.copyWith((message) => updates(message as UserDTO)) as UserDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static UserDTO create() => UserDTO._();
  @$core.override
  UserDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static UserDTO getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<UserDTO>(create);
  static UserDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get avatarUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set avatarUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatarUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatarUrl() => $_clearField(3);

  @$pb.TagNumber(4)
  $pb.PbList<PlaylistDTO> get playlists => $_getList(3);
}

class FriendDTO extends $pb.GeneratedMessage {
  factory FriendDTO({
    $core.String? id,
    $core.String? username,
    $core.String? avatarUrl,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (username != null) result.username = username;
    if (avatarUrl != null) result.avatarUrl = avatarUrl;
    return result;
  }

  FriendDTO._();

  factory FriendDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FriendDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FriendDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'avatarUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FriendDTO copyWith(void Function(FriendDTO) updates) =>
      super.copyWith((message) => updates(message as FriendDTO)) as FriendDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FriendDTO create() => FriendDTO._();
  @$core.override
  FriendDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FriendDTO getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<FriendDTO>(create);
  static FriendDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get avatarUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set avatarUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatarUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatarUrl() => $_clearField(3);
}

class GetUserRequest extends $pb.GeneratedMessage {
  factory GetUserRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetUserRequest._();

  factory GetUserRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetUserRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserRequest copyWith(void Function(GetUserRequest) updates) =>
      super.copyWith((message) => updates(message as GetUserRequest))
          as GetUserRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetUserRequest create() => GetUserRequest._();
  @$core.override
  GetUserRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetUserRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserRequest>(create);
  static GetUserRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetUserResponse extends $pb.GeneratedMessage {
  factory GetUserResponse({
    UserDTO? user,
  }) {
    final result = create();
    if (user != null) result.user = user;
    return result;
  }

  GetUserResponse._();

  factory GetUserResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetUserResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetUserResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<UserDTO>(1, _omitFieldNames ? '' : 'user', subBuilder: UserDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetUserResponse copyWith(void Function(GetUserResponse) updates) =>
      super.copyWith((message) => updates(message as GetUserResponse))
          as GetUserResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetUserResponse create() => GetUserResponse._();
  @$core.override
  GetUserResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetUserResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetUserResponse>(create);
  static GetUserResponse? _defaultInstance;

  @$pb.TagNumber(1)
  UserDTO get user => $_getN(0);
  @$pb.TagNumber(1)
  set user(UserDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasUser() => $_has(0);
  @$pb.TagNumber(1)
  void clearUser() => $_clearField(1);
  @$pb.TagNumber(1)
  UserDTO ensureUser() => $_ensure(0);
}

class GetFriendsRequest extends $pb.GeneratedMessage {
  factory GetFriendsRequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  GetFriendsRequest._();

  factory GetFriendsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetFriendsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFriendsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendsRequest copyWith(void Function(GetFriendsRequest) updates) =>
      super.copyWith((message) => updates(message as GetFriendsRequest))
          as GetFriendsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetFriendsRequest create() => GetFriendsRequest._();
  @$core.override
  GetFriendsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetFriendsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFriendsRequest>(create);
  static GetFriendsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GetFriendsResponse extends $pb.GeneratedMessage {
  factory GetFriendsResponse({
    $core.Iterable<FriendDTO>? friends,
  }) {
    final result = create();
    if (friends != null) result.friends.addAll(friends);
    return result;
  }

  GetFriendsResponse._();

  factory GetFriendsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetFriendsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFriendsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..pPM<FriendDTO>(1, _omitFieldNames ? '' : 'friends',
        subBuilder: FriendDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendsResponse copyWith(void Function(GetFriendsResponse) updates) =>
      super.copyWith((message) => updates(message as GetFriendsResponse))
          as GetFriendsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetFriendsResponse create() => GetFriendsResponse._();
  @$core.override
  GetFriendsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetFriendsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFriendsResponse>(create);
  static GetFriendsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<FriendDTO> get friends => $_getList(0);
}

class GetFriendRequest extends $pb.GeneratedMessage {
  factory GetFriendRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetFriendRequest._();

  factory GetFriendRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetFriendRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFriendRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendRequest copyWith(void Function(GetFriendRequest) updates) =>
      super.copyWith((message) => updates(message as GetFriendRequest))
          as GetFriendRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetFriendRequest create() => GetFriendRequest._();
  @$core.override
  GetFriendRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetFriendRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFriendRequest>(create);
  static GetFriendRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetFriendResponse extends $pb.GeneratedMessage {
  factory GetFriendResponse({
    FriendDTO? friend,
  }) {
    final result = create();
    if (friend != null) result.friend = friend;
    return result;
  }

  GetFriendResponse._();

  factory GetFriendResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetFriendResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetFriendResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<FriendDTO>(1, _omitFieldNames ? '' : 'friend',
        subBuilder: FriendDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetFriendResponse copyWith(void Function(GetFriendResponse) updates) =>
      super.copyWith((message) => updates(message as GetFriendResponse))
          as GetFriendResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetFriendResponse create() => GetFriendResponse._();
  @$core.override
  GetFriendResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetFriendResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetFriendResponse>(create);
  static GetFriendResponse? _defaultInstance;

  @$pb.TagNumber(1)
  FriendDTO get friend => $_getN(0);
  @$pb.TagNumber(1)
  set friend(FriendDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasFriend() => $_has(0);
  @$pb.TagNumber(1)
  void clearFriend() => $_clearField(1);
  @$pb.TagNumber(1)
  FriendDTO ensureFriend() => $_ensure(0);
}

class MusicEventDTO extends $pb.GeneratedMessage {
  factory MusicEventDTO({
    $core.String? id,
    $core.String? title,
    $core.String? description,
    $core.String? imageUrl,
    $core.String? date,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (title != null) result.title = title;
    if (description != null) result.description = description;
    if (imageUrl != null) result.imageUrl = imageUrl;
    if (date != null) result.date = date;
    return result;
  }

  MusicEventDTO._();

  factory MusicEventDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MusicEventDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MusicEventDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'title')
    ..aOS(3, _omitFieldNames ? '' : 'description')
    ..aOS(4, _omitFieldNames ? '' : 'imageUrl')
    ..aOS(5, _omitFieldNames ? '' : 'date')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicEventDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MusicEventDTO copyWith(void Function(MusicEventDTO) updates) =>
      super.copyWith((message) => updates(message as MusicEventDTO))
          as MusicEventDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MusicEventDTO create() => MusicEventDTO._();
  @$core.override
  MusicEventDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MusicEventDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MusicEventDTO>(create);
  static MusicEventDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get title => $_getSZ(1);
  @$pb.TagNumber(2)
  set title($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTitle() => $_has(1);
  @$pb.TagNumber(2)
  void clearTitle() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get description => $_getSZ(2);
  @$pb.TagNumber(3)
  set description($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDescription() => $_has(2);
  @$pb.TagNumber(3)
  void clearDescription() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get imageUrl => $_getSZ(3);
  @$pb.TagNumber(4)
  set imageUrl($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasImageUrl() => $_has(3);
  @$pb.TagNumber(4)
  void clearImageUrl() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get date => $_getSZ(4);
  @$pb.TagNumber(5)
  set date($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasDate() => $_has(4);
  @$pb.TagNumber(5)
  void clearDate() => $_clearField(5);
}

class GetMusicEventsRequest extends $pb.GeneratedMessage {
  factory GetMusicEventsRequest({
    $core.String? userId,
  }) {
    final result = create();
    if (userId != null) result.userId = userId;
    return result;
  }

  GetMusicEventsRequest._();

  factory GetMusicEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMusicEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMusicEventsRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventsRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventsRequest copyWith(
          void Function(GetMusicEventsRequest) updates) =>
      super.copyWith((message) => updates(message as GetMusicEventsRequest))
          as GetMusicEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMusicEventsRequest create() => GetMusicEventsRequest._();
  @$core.override
  GetMusicEventsRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMusicEventsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMusicEventsRequest>(create);
  static GetMusicEventsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get userId => $_getSZ(0);
  @$pb.TagNumber(1)
  set userId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUserId() => $_has(0);
  @$pb.TagNumber(1)
  void clearUserId() => $_clearField(1);
}

class GetMusicEventsResponse extends $pb.GeneratedMessage {
  factory GetMusicEventsResponse({
    $core.Iterable<MusicEventDTO>? events,
  }) {
    final result = create();
    if (events != null) result.events.addAll(events);
    return result;
  }

  GetMusicEventsResponse._();

  factory GetMusicEventsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMusicEventsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMusicEventsResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..pPM<MusicEventDTO>(1, _omitFieldNames ? '' : 'events',
        subBuilder: MusicEventDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventsResponse copyWith(
          void Function(GetMusicEventsResponse) updates) =>
      super.copyWith((message) => updates(message as GetMusicEventsResponse))
          as GetMusicEventsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMusicEventsResponse create() => GetMusicEventsResponse._();
  @$core.override
  GetMusicEventsResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMusicEventsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMusicEventsResponse>(create);
  static GetMusicEventsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<MusicEventDTO> get events => $_getList(0);
}

class GetMusicEventRequest extends $pb.GeneratedMessage {
  factory GetMusicEventRequest({
    $core.String? id,
  }) {
    final result = create();
    if (id != null) result.id = id;
    return result;
  }

  GetMusicEventRequest._();

  factory GetMusicEventRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMusicEventRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMusicEventRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventRequest copyWith(void Function(GetMusicEventRequest) updates) =>
      super.copyWith((message) => updates(message as GetMusicEventRequest))
          as GetMusicEventRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMusicEventRequest create() => GetMusicEventRequest._();
  @$core.override
  GetMusicEventRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMusicEventRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMusicEventRequest>(create);
  static GetMusicEventRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);
}

class GetMusicEventResponse extends $pb.GeneratedMessage {
  factory GetMusicEventResponse({
    MusicEventDTO? event,
  }) {
    final result = create();
    if (event != null) result.event = event;
    return result;
  }

  GetMusicEventResponse._();

  factory GetMusicEventResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetMusicEventResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetMusicEventResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'app.v1'),
      createEmptyInstance: create)
    ..aOM<MusicEventDTO>(1, _omitFieldNames ? '' : 'event',
        subBuilder: MusicEventDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetMusicEventResponse copyWith(
          void Function(GetMusicEventResponse) updates) =>
      super.copyWith((message) => updates(message as GetMusicEventResponse))
          as GetMusicEventResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetMusicEventResponse create() => GetMusicEventResponse._();
  @$core.override
  GetMusicEventResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetMusicEventResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetMusicEventResponse>(create);
  static GetMusicEventResponse? _defaultInstance;

  @$pb.TagNumber(1)
  MusicEventDTO get event => $_getN(0);
  @$pb.TagNumber(1)
  set event(MusicEventDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEvent() => $_has(0);
  @$pb.TagNumber(1)
  void clearEvent() => $_clearField(1);
  @$pb.TagNumber(1)
  MusicEventDTO ensureEvent() => $_ensure(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
