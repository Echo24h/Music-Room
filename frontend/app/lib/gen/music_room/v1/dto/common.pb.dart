// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/common.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;
import 'package:protobuf/well_known_types/google/protobuf/any.pb.dart' as $0;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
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
    $0.Any? payload,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'event')
    ..aOM<$0.Any>(3, _omitFieldNames ? '' : 'payload',
        subBuilder: $0.Any.create)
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
  $0.Any get payload => $_getN(2);
  @$pb.TagNumber(3)
  set payload($0.Any value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasPayload() => $_has(2);
  @$pb.TagNumber(3)
  void clearPayload() => $_clearField(3);
  @$pb.TagNumber(3)
  $0.Any ensurePayload() => $_ensure(2);
}

class SocketResponseDTO extends $pb.GeneratedMessage {
  factory SocketResponseDTO({
    $core.String? id,
    $core.int? statusCode,
    $0.Any? data,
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
      package: const $pb.PackageName(_omitMessageNames ? '' : 'music_room.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aI(2, _omitFieldNames ? '' : 'statusCode')
    ..aOM<$0.Any>(3, _omitFieldNames ? '' : 'data', subBuilder: $0.Any.create)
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
  $0.Any get data => $_getN(2);
  @$pb.TagNumber(3)
  set data($0.Any value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasData() => $_has(2);
  @$pb.TagNumber(3)
  void clearData() => $_clearField(3);
  @$pb.TagNumber(3)
  $0.Any ensureData() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get errorMessage => $_getSZ(3);
  @$pb.TagNumber(4)
  set errorMessage($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasErrorMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearErrorMessage() => $_clearField(4);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
