// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/music_service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import '../dto/common.pb.dart' as $2;
import '../dto/music.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

enum SyncSongDetailRequest_Action { playSong, updateProgress, notSet }

class SyncSongDetailRequest extends $pb.GeneratedMessage {
  factory SyncSongDetailRequest({
    $1.PlaySongActionDTO? playSong,
    $2.UpdateProgressDTO? updateProgress,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<$1.PlaySongActionDTO>(1, _omitFieldNames ? '' : 'playSong',
        subBuilder: $1.PlaySongActionDTO.create)
    ..aOM<$2.UpdateProgressDTO>(2, _omitFieldNames ? '' : 'updateProgress',
        subBuilder: $2.UpdateProgressDTO.create)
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
  $1.PlaySongActionDTO get playSong => $_getN(0);
  @$pb.TagNumber(1)
  set playSong($1.PlaySongActionDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaySong() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaySong() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaySongActionDTO ensurePlaySong() => $_ensure(0);

  @$pb.TagNumber(2)
  $2.UpdateProgressDTO get updateProgress => $_getN(1);
  @$pb.TagNumber(2)
  set updateProgress($2.UpdateProgressDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateProgress() => $_clearField(2);
  @$pb.TagNumber(2)
  $2.UpdateProgressDTO ensureUpdateProgress() => $_ensure(1);
}

enum SyncSongDetailResponse_Action { playSong, updateProgress, notSet }

class SyncSongDetailResponse extends $pb.GeneratedMessage {
  factory SyncSongDetailResponse({
    $1.PlaySongActionDTO? playSong,
    $2.UpdateProgressDTO? updateProgress,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<$1.PlaySongActionDTO>(1, _omitFieldNames ? '' : 'playSong',
        subBuilder: $1.PlaySongActionDTO.create)
    ..aOM<$2.UpdateProgressDTO>(2, _omitFieldNames ? '' : 'updateProgress',
        subBuilder: $2.UpdateProgressDTO.create)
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
  $1.PlaySongActionDTO get playSong => $_getN(0);
  @$pb.TagNumber(1)
  set playSong($1.PlaySongActionDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaySong() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaySong() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaySongActionDTO ensurePlaySong() => $_ensure(0);

  @$pb.TagNumber(2)
  $2.UpdateProgressDTO get updateProgress => $_getN(1);
  @$pb.TagNumber(2)
  set updateProgress($2.UpdateProgressDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasUpdateProgress() => $_has(1);
  @$pb.TagNumber(2)
  void clearUpdateProgress() => $_clearField(2);
  @$pb.TagNumber(2)
  $2.UpdateProgressDTO ensureUpdateProgress() => $_ensure(1);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $1.SongDetailDTO? songDetail,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.SongDetailDTO>(1, _omitFieldNames ? '' : 'songDetail',
        subBuilder: $1.SongDetailDTO.create)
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
  $1.SongDetailDTO get songDetail => $_getN(0);
  @$pb.TagNumber(1)
  set songDetail($1.SongDetailDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongDetail() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongDetail() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.SongDetailDTO ensureSongDetail() => $_ensure(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $1.SongDetailDTO? songDetail,
    $1.PlaybackStateDTO? playbackState,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2])
    ..aOM<$1.SongDetailDTO>(1, _omitFieldNames ? '' : 'songDetail',
        subBuilder: $1.SongDetailDTO.create)
    ..aOM<$1.PlaybackStateDTO>(2, _omitFieldNames ? '' : 'playbackState',
        subBuilder: $1.PlaybackStateDTO.create)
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
  $1.SongDetailDTO get songDetail => $_getN(0);
  @$pb.TagNumber(1)
  set songDetail($1.SongDetailDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongDetail() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongDetail() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.SongDetailDTO ensureSongDetail() => $_ensure(0);

  @$pb.TagNumber(2)
  $1.PlaybackStateDTO get playbackState => $_getN(1);
  @$pb.TagNumber(2)
  set playbackState($1.PlaybackStateDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasPlaybackState() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlaybackState() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.PlaybackStateDTO ensurePlaybackState() => $_ensure(1);
}

enum WatchSongsResponse_Event { songAdded, songDeleted, heartbeat, notSet }

class WatchSongsResponse extends $pb.GeneratedMessage {
  factory WatchSongsResponse({
    $1.SongAddedDTO? songAdded,
    $1.SongDeletedDTO? songDeleted,
    $2.ServerHeartbeatDTO? heartbeat,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2, 3])
    ..aOM<$1.SongAddedDTO>(1, _omitFieldNames ? '' : 'songAdded',
        subBuilder: $1.SongAddedDTO.create)
    ..aOM<$1.SongDeletedDTO>(2, _omitFieldNames ? '' : 'songDeleted',
        subBuilder: $1.SongDeletedDTO.create)
    ..aOM<$2.ServerHeartbeatDTO>(3, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: $2.ServerHeartbeatDTO.create)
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
  $1.SongAddedDTO get songAdded => $_getN(0);
  @$pb.TagNumber(1)
  set songAdded($1.SongAddedDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongAdded() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongAdded() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.SongAddedDTO ensureSongAdded() => $_ensure(0);

  @$pb.TagNumber(2)
  $1.SongDeletedDTO get songDeleted => $_getN(1);
  @$pb.TagNumber(2)
  set songDeleted($1.SongDeletedDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSongDeleted() => $_has(1);
  @$pb.TagNumber(2)
  void clearSongDeleted() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.SongDeletedDTO ensureSongDeleted() => $_ensure(1);

  @$pb.TagNumber(3)
  $2.ServerHeartbeatDTO get heartbeat => $_getN(2);
  @$pb.TagNumber(3)
  set heartbeat($2.ServerHeartbeatDTO value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartbeat() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartbeat() => $_clearField(3);
  @$pb.TagNumber(3)
  $2.ServerHeartbeatDTO ensureHeartbeat() => $_ensure(2);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $core.Iterable<$1.PlaylistDTO>? playlists,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..pPM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlists',
        subBuilder: $1.PlaylistDTO.create)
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
  $pb.PbList<$1.PlaylistDTO> get playlists => $_getList(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $core.Iterable<$1.SongDTO>? songs,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..pPM<$1.SongDTO>(1, _omitFieldNames ? '' : 'songs',
        subBuilder: $1.SongDTO.create)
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
  $pb.PbList<$1.SongDTO> get songs => $_getList(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $1.SongDTO? song,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.SongDTO>(1, _omitFieldNames ? '' : 'song',
        subBuilder: $1.SongDTO.create)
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
  $1.SongDTO get song => $_getN(0);
  @$pb.TagNumber(1)
  set song($1.SongDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSong() => $_has(0);
  @$pb.TagNumber(1)
  void clearSong() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.SongDTO ensureSong() => $_ensure(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $core.Iterable<$1.SongDTO>? songs,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..pPM<$1.SongDTO>(1, _omitFieldNames ? '' : 'songs',
        subBuilder: $1.SongDTO.create)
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
  $pb.PbList<$1.SongDTO> get songs => $_getList(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $1.SongAddedDTO? songAdded,
    $1.SongDeletedDTO? songDeleted,
    $2.ServerHeartbeatDTO? heartbeat,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..oo(0, [1, 2, 3])
    ..aOM<$1.SongAddedDTO>(1, _omitFieldNames ? '' : 'songAdded',
        subBuilder: $1.SongAddedDTO.create)
    ..aOM<$1.SongDeletedDTO>(2, _omitFieldNames ? '' : 'songDeleted',
        subBuilder: $1.SongDeletedDTO.create)
    ..aOM<$2.ServerHeartbeatDTO>(3, _omitFieldNames ? '' : 'heartbeat',
        subBuilder: $2.ServerHeartbeatDTO.create)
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
  $1.SongAddedDTO get songAdded => $_getN(0);
  @$pb.TagNumber(1)
  set songAdded($1.SongAddedDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSongAdded() => $_has(0);
  @$pb.TagNumber(1)
  void clearSongAdded() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.SongAddedDTO ensureSongAdded() => $_ensure(0);

  @$pb.TagNumber(2)
  $1.SongDeletedDTO get songDeleted => $_getN(1);
  @$pb.TagNumber(2)
  set songDeleted($1.SongDeletedDTO value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSongDeleted() => $_has(1);
  @$pb.TagNumber(2)
  void clearSongDeleted() => $_clearField(2);
  @$pb.TagNumber(2)
  $1.SongDeletedDTO ensureSongDeleted() => $_ensure(1);

  @$pb.TagNumber(3)
  $2.ServerHeartbeatDTO get heartbeat => $_getN(2);
  @$pb.TagNumber(3)
  set heartbeat($2.ServerHeartbeatDTO value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasHeartbeat() => $_has(2);
  @$pb.TagNumber(3)
  void clearHeartbeat() => $_clearField(3);
  @$pb.TagNumber(3)
  $2.ServerHeartbeatDTO ensureHeartbeat() => $_ensure(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
