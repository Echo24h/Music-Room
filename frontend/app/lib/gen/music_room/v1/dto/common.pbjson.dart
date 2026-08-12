// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/common.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use serverHeartbeatDTODescriptor instead')
const ServerHeartbeatDTO$json = {
  '1': 'ServerHeartbeatDTO',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 3, '10': 'timestamp'},
  ],
};

/// Descriptor for `ServerHeartbeatDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverHeartbeatDTODescriptor =
    $convert.base64Decode(
        'ChJTZXJ2ZXJIZWFydGJlYXREVE8SHAoJdGltZXN0YW1wGAEgASgDUgl0aW1lc3RhbXA=');

@$core.Deprecated('Use updateProgressDTODescriptor instead')
const UpdateProgressDTO$json = {
  '1': 'UpdateProgressDTO',
  '2': [
    {'1': 'position_ms', '3': 1, '4': 1, '5': 3, '10': 'positionMs'},
  ],
};

/// Descriptor for `UpdateProgressDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateProgressDTODescriptor = $convert.base64Decode(
    'ChFVcGRhdGVQcm9ncmVzc0RUTxIfCgtwb3NpdGlvbl9tcxgBIAEoA1IKcG9zaXRpb25Ncw==');

@$core.Deprecated('Use closeStreamActionDTODescriptor instead')
const CloseStreamActionDTO$json = {
  '1': 'CloseStreamActionDTO',
};

/// Descriptor for `CloseStreamActionDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List closeStreamActionDTODescriptor =
    $convert.base64Decode('ChRDbG9zZVN0cmVhbUFjdGlvbkRUTw==');

@$core.Deprecated('Use rawPayloadDTODescriptor instead')
const RawPayloadDTO$json = {
  '1': 'RawPayloadDTO',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
  ],
};

/// Descriptor for `RawPayloadDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List rawPayloadDTODescriptor =
    $convert.base64Decode('Cg1SYXdQYXlsb2FkRFRPEhIKBGRhdGEYASABKAxSBGRhdGE=');

@$core.Deprecated('Use socketRequestDTODescriptor instead')
const SocketRequestDTO$json = {
  '1': 'SocketRequestDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'event', '3': 2, '4': 1, '5': 9, '10': 'event'},
    {
      '1': 'payload',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Any',
      '10': 'payload'
    },
  ],
};

/// Descriptor for `SocketRequestDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List socketRequestDTODescriptor = $convert.base64Decode(
    'ChBTb2NrZXRSZXF1ZXN0RFRPEg4KAmlkGAEgASgJUgJpZBIUCgVldmVudBgCIAEoCVIFZXZlbn'
    'QSLgoHcGF5bG9hZBgDIAEoCzIULmdvb2dsZS5wcm90b2J1Zi5BbnlSB3BheWxvYWQ=');

@$core.Deprecated('Use socketResponseDTODescriptor instead')
const SocketResponseDTO$json = {
  '1': 'SocketResponseDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'status_code', '3': 2, '4': 1, '5': 5, '10': 'statusCode'},
    {
      '1': 'data',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Any',
      '10': 'data'
    },
    {'1': 'error_message', '3': 4, '4': 1, '5': 9, '10': 'errorMessage'},
  ],
};

/// Descriptor for `SocketResponseDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List socketResponseDTODescriptor = $convert.base64Decode(
    'ChFTb2NrZXRSZXNwb25zZURUTxIOCgJpZBgBIAEoCVICaWQSHwoLc3RhdHVzX2NvZGUYAiABKA'
    'VSCnN0YXR1c0NvZGUSKAoEZGF0YRgDIAEoCzIULmdvb2dsZS5wcm90b2J1Zi5BbnlSBGRhdGES'
    'IwoNZXJyb3JfbWVzc2FnZRgEIAEoCVIMZXJyb3JNZXNzYWdl');
