// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/event_service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

import '../dto/event.pb.dart' as $1;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $1.MusicEventDTO? event,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOM<$1.MusicEventDTO>(1, _omitFieldNames ? '' : 'event',
        subBuilder: $1.MusicEventDTO.create)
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
  $1.MusicEventDTO get event => $_getN(0);
  @$pb.TagNumber(1)
  set event($1.MusicEventDTO value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasEvent() => $_has(0);
  @$pb.TagNumber(1)
  void clearEvent() => $_clearField(1);
  @$pb.TagNumber(1)
  $1.MusicEventDTO ensureEvent() => $_ensure(0);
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $core.Iterable<$1.MusicEventDTO>? events,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..pPM<$1.MusicEventDTO>(1, _omitFieldNames ? '' : 'events',
        subBuilder: $1.MusicEventDTO.create)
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
  $pb.PbList<$1.MusicEventDTO> get events => $_getList(0);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
