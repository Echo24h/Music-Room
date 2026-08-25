// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/playlist.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'song.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class PlaylistDTO extends $pb.GeneratedMessage {
  factory PlaylistDTO({
    $fixnum.Int64? id,
    $core.String? publicId,
    $fixnum.Int64? ownerId,
    $core.String? name,
    $core.String? coverImageId,
    $core.String? visibility,
    $core.int? songCount,
    $core.int? totalDurationSeconds,
    $fixnum.Int64? deletedAt,
    $fixnum.Int64? createdAt,
    $fixnum.Int64? updatedAt,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (publicId != null) result.publicId = publicId;
    if (ownerId != null) result.ownerId = ownerId;
    if (name != null) result.name = name;
    if (coverImageId != null) result.coverImageId = coverImageId;
    if (visibility != null) result.visibility = visibility;
    if (songCount != null) result.songCount = songCount;
    if (totalDurationSeconds != null)
      result.totalDurationSeconds = totalDurationSeconds;
    if (deletedAt != null) result.deletedAt = deletedAt;
    if (createdAt != null) result.createdAt = createdAt;
    if (updatedAt != null) result.updatedAt = updatedAt;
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'publicId')
    ..aInt64(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'name')
    ..aOS(5, _omitFieldNames ? '' : 'coverImageId')
    ..aOS(6, _omitFieldNames ? '' : 'visibility')
    ..aI(7, _omitFieldNames ? '' : 'songCount')
    ..aI(8, _omitFieldNames ? '' : 'totalDurationSeconds')
    ..aInt64(9, _omitFieldNames ? '' : 'deletedAt')
    ..aInt64(10, _omitFieldNames ? '' : 'createdAt')
    ..aInt64(11, _omitFieldNames ? '' : 'updatedAt')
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
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get publicId => $_getSZ(1);
  @$pb.TagNumber(2)
  set publicId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPublicId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPublicId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get ownerId => $_getI64(2);
  @$pb.TagNumber(3)
  set ownerId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasOwnerId() => $_has(2);
  @$pb.TagNumber(3)
  void clearOwnerId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get name => $_getSZ(3);
  @$pb.TagNumber(4)
  set name($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasName() => $_has(3);
  @$pb.TagNumber(4)
  void clearName() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get coverImageId => $_getSZ(4);
  @$pb.TagNumber(5)
  set coverImageId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCoverImageId() => $_has(4);
  @$pb.TagNumber(5)
  void clearCoverImageId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get visibility => $_getSZ(5);
  @$pb.TagNumber(6)
  set visibility($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasVisibility() => $_has(5);
  @$pb.TagNumber(6)
  void clearVisibility() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get songCount => $_getIZ(6);
  @$pb.TagNumber(7)
  set songCount($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasSongCount() => $_has(6);
  @$pb.TagNumber(7)
  void clearSongCount() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get totalDurationSeconds => $_getIZ(7);
  @$pb.TagNumber(8)
  set totalDurationSeconds($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasTotalDurationSeconds() => $_has(7);
  @$pb.TagNumber(8)
  void clearTotalDurationSeconds() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get deletedAt => $_getI64(8);
  @$pb.TagNumber(9)
  set deletedAt($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasDeletedAt() => $_has(8);
  @$pb.TagNumber(9)
  void clearDeletedAt() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get createdAt => $_getI64(9);
  @$pb.TagNumber(10)
  set createdAt($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasCreatedAt() => $_has(9);
  @$pb.TagNumber(10)
  void clearCreatedAt() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get updatedAt => $_getI64(10);
  @$pb.TagNumber(11)
  set updatedAt($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasUpdatedAt() => $_has(10);
  @$pb.TagNumber(11)
  void clearUpdatedAt() => $_clearField(11);
}

class PlaylistSongDTO extends $pb.GeneratedMessage {
  factory PlaylistSongDTO({
    $fixnum.Int64? id,
    $fixnum.Int64? playlistId,
    $fixnum.Int64? songId,
    $core.int? position,
    $fixnum.Int64? addedById,
    $fixnum.Int64? createdAt,
    $0.SongDTO? song,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (playlistId != null) result.playlistId = playlistId;
    if (songId != null) result.songId = songId;
    if (position != null) result.position = position;
    if (addedById != null) result.addedById = addedById;
    if (createdAt != null) result.createdAt = createdAt;
    if (song != null) result.song = song;
    return result;
  }

  PlaylistSongDTO._();

  factory PlaylistSongDTO.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlaylistSongDTO.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlaylistSongDTO',
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'playlistId')
    ..aInt64(3, _omitFieldNames ? '' : 'songId')
    ..aI(4, _omitFieldNames ? '' : 'position')
    ..aInt64(5, _omitFieldNames ? '' : 'addedById')
    ..aInt64(6, _omitFieldNames ? '' : 'createdAt')
    ..aOM<$0.SongDTO>(7, _omitFieldNames ? '' : 'song',
        subBuilder: $0.SongDTO.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaylistSongDTO clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlaylistSongDTO copyWith(void Function(PlaylistSongDTO) updates) =>
      super.copyWith((message) => updates(message as PlaylistSongDTO))
          as PlaylistSongDTO;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlaylistSongDTO create() => PlaylistSongDTO._();
  @$core.override
  PlaylistSongDTO createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlaylistSongDTO getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlaylistSongDTO>(create);
  static PlaylistSongDTO? _defaultInstance;

  @$pb.TagNumber(1)
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get playlistId => $_getI64(1);
  @$pb.TagNumber(2)
  set playlistId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlaylistId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlaylistId() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get songId => $_getI64(2);
  @$pb.TagNumber(3)
  set songId($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSongId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSongId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get position => $_getIZ(3);
  @$pb.TagNumber(4)
  set position($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasPosition() => $_has(3);
  @$pb.TagNumber(4)
  void clearPosition() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get addedById => $_getI64(4);
  @$pb.TagNumber(5)
  set addedById($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasAddedById() => $_has(4);
  @$pb.TagNumber(5)
  void clearAddedById() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get createdAt => $_getI64(5);
  @$pb.TagNumber(6)
  set createdAt($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCreatedAt() => $_has(5);
  @$pb.TagNumber(6)
  void clearCreatedAt() => $_clearField(6);

  @$pb.TagNumber(7)
  $0.SongDTO get song => $_getN(6);
  @$pb.TagNumber(7)
  set song($0.SongDTO value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasSong() => $_has(6);
  @$pb.TagNumber(7)
  void clearSong() => $_clearField(7);
  @$pb.TagNumber(7)
  $0.SongDTO ensureSong() => $_ensure(6);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
