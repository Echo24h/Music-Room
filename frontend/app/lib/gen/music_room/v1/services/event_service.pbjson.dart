// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/event_service.proto.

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

@$core.Deprecated('Use getMusicEventRequestDescriptor instead')
const GetMusicEventRequest$json = {
  '1': 'GetMusicEventRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetMusicEventRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventRequestDescriptor = $convert
    .base64Decode('ChRHZXRNdXNpY0V2ZW50UmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use getMusicEventResponseDescriptor instead')
const GetMusicEventResponse$json = {
  '1': 'GetMusicEventResponse',
  '2': [
    {
      '1': 'event',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.MusicEventDTO',
      '10': 'event'
    },
  ],
};

/// Descriptor for `GetMusicEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventResponseDescriptor = $convert.base64Decode(
    'ChVHZXRNdXNpY0V2ZW50UmVzcG9uc2USMgoFZXZlbnQYASABKAsyHC5tdXNpY19yb29tLnYxLk'
    '11c2ljRXZlbnREVE9SBWV2ZW50');

@$core.Deprecated('Use getMusicEventsRequestDescriptor instead')
const GetMusicEventsRequest$json = {
  '1': 'GetMusicEventsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetMusicEventsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventsRequestDescriptor =
    $convert.base64Decode(
        'ChVHZXRNdXNpY0V2ZW50c1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use getMusicEventsResponseDescriptor instead')
const GetMusicEventsResponse$json = {
  '1': 'GetMusicEventsResponse',
  '2': [
    {
      '1': 'events',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.music_room.v1.MusicEventDTO',
      '10': 'events'
    },
  ],
};

/// Descriptor for `GetMusicEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventsResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRNdXNpY0V2ZW50c1Jlc3BvbnNlEjQKBmV2ZW50cxgBIAMoCzIcLm11c2ljX3Jvb20udj'
        'EuTXVzaWNFdmVudERUT1IGZXZlbnRz');
