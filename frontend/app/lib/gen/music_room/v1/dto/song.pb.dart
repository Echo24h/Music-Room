// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/song.proto.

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

class SongDTO extends $pb.GeneratedMessage {
  factory SongDTO({
    $fixnum.Int64? id,
    $fixnum.Int64? deezerSongId,
    $core.String? title,
    $fixnum.Int64? durationSeconds,
    $core.String? artistName,
    $fixnum.Int64? deezerArtistId,
    $core.String? albumTitle,
    $fixnum.Int64? deezerAlbumId,
    $core.String? coverUrl,
    $core.String? previewUrl,
    $core.String? deezerLink,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (deezerSongId != null) result.deezerSongId = deezerSongId;
    if (title != null) result.title = title;
    if (durationSeconds != null) result.durationSeconds = durationSeconds;
    if (artistName != null) result.artistName = artistName;
    if (deezerArtistId != null) result.deezerArtistId = deezerArtistId;
    if (albumTitle != null) result.albumTitle = albumTitle;
    if (deezerAlbumId != null) result.deezerAlbumId = deezerAlbumId;
    if (coverUrl != null) result.coverUrl = coverUrl;
    if (previewUrl != null) result.previewUrl = previewUrl;
    if (deezerLink != null) result.deezerLink = deezerLink;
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
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'deezerSongId')
    ..aOS(3, _omitFieldNames ? '' : 'title')
    ..aInt64(4, _omitFieldNames ? '' : 'durationSeconds')
    ..aOS(5, _omitFieldNames ? '' : 'artistName')
    ..aInt64(6, _omitFieldNames ? '' : 'deezerArtistId')
    ..aOS(7, _omitFieldNames ? '' : 'albumTitle')
    ..aInt64(8, _omitFieldNames ? '' : 'deezerAlbumId')
    ..aOS(9, _omitFieldNames ? '' : 'coverUrl')
    ..aOS(10, _omitFieldNames ? '' : 'previewUrl')
    ..aOS(11, _omitFieldNames ? '' : 'deezerLink')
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
  $fixnum.Int64 get id => $_getI64(0);
  @$pb.TagNumber(1)
  set id($fixnum.Int64 value) => $_setInt64(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get deezerSongId => $_getI64(1);
  @$pb.TagNumber(2)
  set deezerSongId($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeezerSongId() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeezerSongId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get title => $_getSZ(2);
  @$pb.TagNumber(3)
  set title($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTitle() => $_has(2);
  @$pb.TagNumber(3)
  void clearTitle() => $_clearField(3);

  @$pb.TagNumber(4)
  $fixnum.Int64 get durationSeconds => $_getI64(3);
  @$pb.TagNumber(4)
  set durationSeconds($fixnum.Int64 value) => $_setInt64(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDurationSeconds() => $_has(3);
  @$pb.TagNumber(4)
  void clearDurationSeconds() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get artistName => $_getSZ(4);
  @$pb.TagNumber(5)
  set artistName($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasArtistName() => $_has(4);
  @$pb.TagNumber(5)
  void clearArtistName() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get deezerArtistId => $_getI64(5);
  @$pb.TagNumber(6)
  set deezerArtistId($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasDeezerArtistId() => $_has(5);
  @$pb.TagNumber(6)
  void clearDeezerArtistId() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get albumTitle => $_getSZ(6);
  @$pb.TagNumber(7)
  set albumTitle($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasAlbumTitle() => $_has(6);
  @$pb.TagNumber(7)
  void clearAlbumTitle() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get deezerAlbumId => $_getI64(7);
  @$pb.TagNumber(8)
  set deezerAlbumId($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDeezerAlbumId() => $_has(7);
  @$pb.TagNumber(8)
  void clearDeezerAlbumId() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get coverUrl => $_getSZ(8);
  @$pb.TagNumber(9)
  set coverUrl($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasCoverUrl() => $_has(8);
  @$pb.TagNumber(9)
  void clearCoverUrl() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get previewUrl => $_getSZ(9);
  @$pb.TagNumber(10)
  set previewUrl($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPreviewUrl() => $_has(9);
  @$pb.TagNumber(10)
  void clearPreviewUrl() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get deezerLink => $_getSZ(10);
  @$pb.TagNumber(11)
  set deezerLink($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasDeezerLink() => $_has(10);
  @$pb.TagNumber(11)
  void clearDeezerLink() => $_clearField(11);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
