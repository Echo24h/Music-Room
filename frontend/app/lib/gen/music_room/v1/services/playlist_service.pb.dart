// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/playlist_service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import '../dto/playlist.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class CreatePlaylistRequest extends $pb.GeneratedMessage {
  factory CreatePlaylistRequest({
    $fixnum.Int64? ownerId,
    $core.String? name,
    $core.String? visibility,
  }) {
    final result = create();
    if (ownerId != null) result.ownerId = ownerId;
    if (name != null) result.name = name;
    if (visibility != null) result.visibility = visibility;
    return result;
  }

  CreatePlaylistRequest._();

  factory CreatePlaylistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreatePlaylistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePlaylistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'ownerId')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'visibility')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePlaylistRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePlaylistRequest copyWith(
          void Function(CreatePlaylistRequest) updates) =>
      super.copyWith((message) => updates(message as CreatePlaylistRequest))
          as CreatePlaylistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreatePlaylistRequest create() => CreatePlaylistRequest._();
  @$core.override
  CreatePlaylistRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreatePlaylistRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePlaylistRequest>(create);
  static CreatePlaylistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get ownerId => $_getI64(0);
  @$pb.TagNumber(1)
  set ownerId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasOwnerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearOwnerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get visibility => $_getSZ(2);
  @$pb.TagNumber(3)
  set visibility($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasVisibility() => $_has(2);
  @$pb.TagNumber(3)
  void clearVisibility() => $_clearField(3);
}

class CreatePlaylistResponse extends $pb.GeneratedMessage {
  factory CreatePlaylistResponse({
    $1.PlaylistDTO? playlist,
  }) {
    final result = create();
    if (playlist != null) result.playlist = playlist;
    return result;
  }

  CreatePlaylistResponse._();

  factory CreatePlaylistResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreatePlaylistResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreatePlaylistResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlist',
        subBuilder: $1.PlaylistDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePlaylistResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreatePlaylistResponse copyWith(
          void Function(CreatePlaylistResponse) updates) =>
      super.copyWith((message) => updates(message as CreatePlaylistResponse))
          as CreatePlaylistResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreatePlaylistResponse create() => CreatePlaylistResponse._();
  @$core.override
  CreatePlaylistResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreatePlaylistResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreatePlaylistResponse>(create);
  static CreatePlaylistResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PlaylistDTO get playlist => $_getN(0);
  @$pb.TagNumber(1)
  set playlist($1.PlaylistDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylist() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylist() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaylistDTO ensurePlaylist() => $_ensure(0);
}

class SetPlaylistVisibilityRequest extends $pb.GeneratedMessage {
  factory SetPlaylistVisibilityRequest({
    $fixnum.Int64? playlistId,
    $core.String? visibility,
  }) {
    final result = create();
    if (playlistId != null) result.playlistId = playlistId;
    if (visibility != null) result.visibility = visibility;
    return result;
  }

  SetPlaylistVisibilityRequest._();

  factory SetPlaylistVisibilityRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SetPlaylistVisibilityRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPlaylistVisibilityRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'playlistId')
    ..aOS(2, _omitFieldNames ? '' : 'visibility')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPlaylistVisibilityRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPlaylistVisibilityRequest copyWith(
          void Function(SetPlaylistVisibilityRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SetPlaylistVisibilityRequest))
          as SetPlaylistVisibilityRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SetPlaylistVisibilityRequest create() =>
      SetPlaylistVisibilityRequest._();
  @$core.override
  SetPlaylistVisibilityRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SetPlaylistVisibilityRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPlaylistVisibilityRequest>(create);
  static SetPlaylistVisibilityRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get playlistId => $_getI64(0);
  @$pb.TagNumber(1)
  set playlistId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylistId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylistId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get visibility => $_getSZ(1);
  @$pb.TagNumber(2)
  set visibility($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasVisibility() => $_has(1);
  @$pb.TagNumber(2)
  void clearVisibility() => $_clearField(2);
}

class SetPlaylistVisibilityResponse extends $pb.GeneratedMessage {
  factory SetPlaylistVisibilityResponse({
    $1.PlaylistDTO? playlist,
  }) {
    final result = create();
    if (playlist != null) result.playlist = playlist;
    return result;
  }

  SetPlaylistVisibilityResponse._();

  factory SetPlaylistVisibilityResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SetPlaylistVisibilityResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SetPlaylistVisibilityResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlist',
        subBuilder: $1.PlaylistDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPlaylistVisibilityResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SetPlaylistVisibilityResponse copyWith(
          void Function(SetPlaylistVisibilityResponse) updates) =>
      super.copyWith(
              (message) => updates(message as SetPlaylistVisibilityResponse))
          as SetPlaylistVisibilityResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SetPlaylistVisibilityResponse create() =>
      SetPlaylistVisibilityResponse._();
  @$core.override
  SetPlaylistVisibilityResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static SetPlaylistVisibilityResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SetPlaylistVisibilityResponse>(create);
  static SetPlaylistVisibilityResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PlaylistDTO get playlist => $_getN(0);
  @$pb.TagNumber(1)
  set playlist($1.PlaylistDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylist() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylist() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaylistDTO ensurePlaylist() => $_ensure(0);
}

class AddSongToPlaylistRequest extends $pb.GeneratedMessage {
  factory AddSongToPlaylistRequest({
    $fixnum.Int64? playlistId,
    $fixnum.Int64? deezerSongId,
    $fixnum.Int64? userId,
  }) {
    final result = create();
    if (playlistId != null) result.playlistId = playlistId;
    if (deezerSongId != null) result.deezerSongId = deezerSongId;
    if (userId != null) result.userId = userId;
    return result;
  }

  AddSongToPlaylistRequest._();

  factory AddSongToPlaylistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddSongToPlaylistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddSongToPlaylistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'playlistId')
    ..aInt64(2, _omitFieldNames ? '' : 'deezerSongId')
    ..aInt64(3, _omitFieldNames ? '' : 'userId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSongToPlaylistRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSongToPlaylistRequest copyWith(
          void Function(AddSongToPlaylistRequest) updates) =>
      super.copyWith((message) => updates(message as AddSongToPlaylistRequest))
          as AddSongToPlaylistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddSongToPlaylistRequest create() => AddSongToPlaylistRequest._();
  @$core.override
  AddSongToPlaylistRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddSongToPlaylistRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddSongToPlaylistRequest>(create);
  static AddSongToPlaylistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get playlistId => $_getI64(0);
  @$pb.TagNumber(1)
  set playlistId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylistId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylistId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get deezerSongId => $_getI64(1);
  @$pb.TagNumber(2)
  set deezerSongId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeezerSongId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeezerSongId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get userId => $_getI64(2);
  @$pb.TagNumber(3)
  set userId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUserId() => $_has(2);
  @$pb.TagNumber(3)
  void clearUserId() => $_clearField(3);
}

class AddSongToPlaylistResponse extends $pb.GeneratedMessage {
  factory AddSongToPlaylistResponse({
    $1.PlaylistDTO? playlist,
    $core.Iterable<$1.PlaylistSongDTO>? songs,
  }) {
    final result = create();
    if (playlist != null) result.playlist = playlist;
    if (songs != null) result.songs.addAll(songs);
    return result;
  }

  AddSongToPlaylistResponse._();

  factory AddSongToPlaylistResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AddSongToPlaylistResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AddSongToPlaylistResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlist',
        subBuilder: $1.PlaylistDTO.create)
    ..pPM<$1.PlaylistSongDTO>(2, _omitFieldNames ? '' : 'songs',
        subBuilder: $1.PlaylistSongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSongToPlaylistResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AddSongToPlaylistResponse copyWith(
          void Function(AddSongToPlaylistResponse) updates) =>
      super.copyWith((message) => updates(message as AddSongToPlaylistResponse))
          as AddSongToPlaylistResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AddSongToPlaylistResponse create() => AddSongToPlaylistResponse._();
  @$core.override
  AddSongToPlaylistResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AddSongToPlaylistResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AddSongToPlaylistResponse>(create);
  static AddSongToPlaylistResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PlaylistDTO get playlist => $_getN(0);
  @$pb.TagNumber(1)
  set playlist($1.PlaylistDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylist() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylist() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaylistDTO ensurePlaylist() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$1.PlaylistSongDTO> get songs => $_getList(1);
}

class RemoveSongFromPlaylistRequest extends $pb.GeneratedMessage {
  factory RemoveSongFromPlaylistRequest({
    $fixnum.Int64? playlistId,
    $fixnum.Int64? playlistSongId,
  }) {
    final result = create();
    if (playlistId != null) result.playlistId = playlistId;
    if (playlistSongId != null) result.playlistSongId = playlistSongId;
    return result;
  }

  RemoveSongFromPlaylistRequest._();

  factory RemoveSongFromPlaylistRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveSongFromPlaylistRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveSongFromPlaylistRequest',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'playlistId')
    ..aInt64(2, _omitFieldNames ? '' : 'playlistSongId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSongFromPlaylistRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSongFromPlaylistRequest copyWith(
          void Function(RemoveSongFromPlaylistRequest) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveSongFromPlaylistRequest))
          as RemoveSongFromPlaylistRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveSongFromPlaylistRequest create() =>
      RemoveSongFromPlaylistRequest._();
  @$core.override
  RemoveSongFromPlaylistRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveSongFromPlaylistRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveSongFromPlaylistRequest>(create);
  static RemoveSongFromPlaylistRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get playlistId => $_getI64(0);
  @$pb.TagNumber(1)
  set playlistId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylistId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylistId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get playlistSongId => $_getI64(1);
  @$pb.TagNumber(2)
  set playlistSongId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlaylistSongId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlaylistSongId() => $_clearField(2);
}

class RemoveSongFromPlaylistResponse extends $pb.GeneratedMessage {
  factory RemoveSongFromPlaylistResponse({
    $1.PlaylistDTO? playlist,
    $core.Iterable<$1.PlaylistSongDTO>? songs,
  }) {
    final result = create();
    if (playlist != null) result.playlist = playlist;
    if (songs != null) result.songs.addAll(songs);
    return result;
  }

  RemoveSongFromPlaylistResponse._();

  factory RemoveSongFromPlaylistResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RemoveSongFromPlaylistResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RemoveSongFromPlaylistResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlist',
        subBuilder: $1.PlaylistDTO.create)
    ..pPM<$1.PlaylistSongDTO>(2, _omitFieldNames ? '' : 'songs',
        subBuilder: $1.PlaylistSongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSongFromPlaylistResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RemoveSongFromPlaylistResponse copyWith(
          void Function(RemoveSongFromPlaylistResponse) updates) =>
      super.copyWith(
              (message) => updates(message as RemoveSongFromPlaylistResponse))
          as RemoveSongFromPlaylistResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RemoveSongFromPlaylistResponse create() =>
      RemoveSongFromPlaylistResponse._();
  @$core.override
  RemoveSongFromPlaylistResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RemoveSongFromPlaylistResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RemoveSongFromPlaylistResponse>(create);
  static RemoveSongFromPlaylistResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PlaylistDTO get playlist => $_getN(0);
  @$pb.TagNumber(1)
  set playlist($1.PlaylistDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylist() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylist() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaylistDTO ensurePlaylist() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$1.PlaylistSongDTO> get songs => $_getList(1);
}

class GetPlaylistRequest extends $pb.GeneratedMessage {
  factory GetPlaylistRequest({
    $fixnum.Int64? playlistId,
  }) {
    final result = create();
    if (playlistId != null) result.playlistId = playlistId;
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
    ..aInt64(1, _omitFieldNames ? '' : 'playlistId')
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
  $fixnum.Int64 get playlistId => $_getI64(0);
  @$pb.TagNumber(1)
  set playlistId($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylistId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylistId() => $_clearField(1);
}

class GetPlaylistResponse extends $pb.GeneratedMessage {
  factory GetPlaylistResponse({
    $1.PlaylistDTO? playlist,
    $core.Iterable<$1.PlaylistSongDTO>? songs,
  }) {
    final result = create();
    if (playlist != null) result.playlist = playlist;
    if (songs != null) result.songs.addAll(songs);
    return result;
  }

  GetPlaylistResponse._();

  factory GetPlaylistResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetPlaylistResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetPlaylistResponse',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.PlaylistDTO>(1, _omitFieldNames ? '' : 'playlist',
        subBuilder: $1.PlaylistDTO.create)
    ..pPM<$1.PlaylistSongDTO>(2, _omitFieldNames ? '' : 'songs',
        subBuilder: $1.PlaylistSongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetPlaylistResponse copyWith(void Function(GetPlaylistResponse) updates) =>
      super.copyWith((message) => updates(message as GetPlaylistResponse))
          as GetPlaylistResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetPlaylistResponse create() => GetPlaylistResponse._();
  @$core.override
  GetPlaylistResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetPlaylistResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetPlaylistResponse>(create);
  static GetPlaylistResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $1.PlaylistDTO get playlist => $_getN(0);
  @$pb.TagNumber(1)
  set playlist($1.PlaylistDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasPlaylist() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlaylist() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.PlaylistDTO ensurePlaylist() => $_ensure(0);

  @$pb.TagNumber(2)
  $pb.PbList<$1.PlaylistSongDTO> get songs => $_getList(1);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
