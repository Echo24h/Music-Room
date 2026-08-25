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

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class PlaylistDTO extends $pb.GeneratedMessage {
  factory PlaylistDTO({
    $fixnum.Int64? id,
    $core.String? publicId,
    $fixnum.Int64? ownerId,
    $core.String? title,
    $core.String? imageUrl,
    $core.int? trackCount,
    $core.bool? isMyPlaylist,
    $core.Iterable<$core.String>? participantAvatars,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (publicId != null) result.publicId = publicId;
    if (ownerId != null) result.ownerId = ownerId;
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
    ..aInt64(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'publicId')
    ..aInt64(3, _omitFieldNames ? '' : 'ownerId')
    ..aOS(4, _omitFieldNames ? '' : 'title')
    ..aOS(5, _omitFieldNames ? '' : 'imageUrl')
    ..aI(6, _omitFieldNames ? '' : 'trackCount')
    ..aOB(7, _omitFieldNames ? '' : 'isMyPlaylist')
    ..pPS(8, _omitFieldNames ? '' : 'participantAvatars')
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
  $core.String get title => $_getSZ(3);
  @$pb.TagNumber(4)
  set title($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasTitle() => $_has(3);
  @$pb.TagNumber(4)
  void clearTitle() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get imageUrl => $_getSZ(4);
  @$pb.TagNumber(5)
  set imageUrl($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasImageUrl() => $_has(4);
  @$pb.TagNumber(5)
  void clearImageUrl() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get trackCount => $_getIZ(5);
  @$pb.TagNumber(6)
  set trackCount($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTrackCount() => $_has(5);
  @$pb.TagNumber(6)
  void clearTrackCount() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.bool get isMyPlaylist => $_getBF(6);
  @$pb.TagNumber(7)
  set isMyPlaylist($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsMyPlaylist() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsMyPlaylist() => $_clearField(7);

  @$pb.TagNumber(8)
  $pb.PbList<$core.String> get participantAvatars => $_getList(7);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
