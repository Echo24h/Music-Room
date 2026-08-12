// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/music.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
