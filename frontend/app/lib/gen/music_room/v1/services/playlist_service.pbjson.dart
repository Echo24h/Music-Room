// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/playlist_service.proto.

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

@$core.Deprecated('Use createPlaylistRequestDescriptor instead')
const CreatePlaylistRequest$json = {
  '1': 'CreatePlaylistRequest',
  '2': [
    {'1': 'owner_id', '3': 1, '4': 1, '5': 3, '10': 'ownerId'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'visibility', '3': 3, '4': 1, '5': 9, '10': 'visibility'},
  ],
};

/// Descriptor for `CreatePlaylistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPlaylistRequestDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVQbGF5bGlzdFJlcXVlc3QSGQoIb3duZXJfaWQYASABKANSB293bmVySWQSEgoEbm'
    'FtZRgCIAEoCVIEbmFtZRIeCgp2aXNpYmlsaXR5GAMgASgJUgp2aXNpYmlsaXR5');

@$core.Deprecated('Use createPlaylistResponseDescriptor instead')
const CreatePlaylistResponse$json = {
  '1': 'CreatePlaylistResponse',
  '2': [
    {
      '1': 'playlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlist'
    },
  ],
};

/// Descriptor for `CreatePlaylistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPlaylistResponseDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVQbGF5bGlzdFJlc3BvbnNlEjYKCHBsYXlsaXN0GAEgASgLMhoubXVzaWNfcm9vbS'
        '52MS5QbGF5bGlzdERUT1IIcGxheWxpc3Q=');

@$core.Deprecated('Use setPlaylistVisibilityRequestDescriptor instead')
const SetPlaylistVisibilityRequest$json = {
  '1': 'SetPlaylistVisibilityRequest',
  '2': [
    {'1': 'playlist_id', '3': 1, '4': 1, '5': 3, '10': 'playlistId'},
    {'1': 'visibility', '3': 2, '4': 1, '5': 9, '10': 'visibility'},
  ],
};

/// Descriptor for `SetPlaylistVisibilityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPlaylistVisibilityRequestDescriptor =
    $convert.base64Decode(
        'ChxTZXRQbGF5bGlzdFZpc2liaWxpdHlSZXF1ZXN0Eh8KC3BsYXlsaXN0X2lkGAEgASgDUgpwbG'
        'F5bGlzdElkEh4KCnZpc2liaWxpdHkYAiABKAlSCnZpc2liaWxpdHk=');

@$core.Deprecated('Use setPlaylistVisibilityResponseDescriptor instead')
const SetPlaylistVisibilityResponse$json = {
  '1': 'SetPlaylistVisibilityResponse',
  '2': [
    {
      '1': 'playlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlist'
    },
  ],
};

/// Descriptor for `SetPlaylistVisibilityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setPlaylistVisibilityResponseDescriptor =
    $convert.base64Decode(
        'Ch1TZXRQbGF5bGlzdFZpc2liaWxpdHlSZXNwb25zZRI2CghwbGF5bGlzdBgBIAEoCzIaLm11c2'
        'ljX3Jvb20udjEuUGxheWxpc3REVE9SCHBsYXlsaXN0');

@$core.Deprecated('Use addSongToPlaylistRequestDescriptor instead')
const AddSongToPlaylistRequest$json = {
  '1': 'AddSongToPlaylistRequest',
  '2': [
    {'1': 'playlist_id', '3': 1, '4': 1, '5': 3, '10': 'playlistId'},
    {'1': 'deezer_song_id', '3': 2, '4': 1, '5': 3, '10': 'deezerSongId'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 3, '10': 'userId'},
  ],
};

/// Descriptor for `AddSongToPlaylistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addSongToPlaylistRequestDescriptor = $convert.base64Decode(
    'ChhBZGRTb25nVG9QbGF5bGlzdFJlcXVlc3QSHwoLcGxheWxpc3RfaWQYASABKANSCnBsYXlsaX'
    'N0SWQSJAoOZGVlemVyX3NvbmdfaWQYAiABKANSDGRlZXplclNvbmdJZBIXCgd1c2VyX2lkGAMg'
    'ASgDUgZ1c2VySWQ=');

@$core.Deprecated('Use addSongToPlaylistResponseDescriptor instead')
const AddSongToPlaylistResponse$json = {
  '1': 'AddSongToPlaylistResponse',
  '2': [
    {
      '1': 'playlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlist'
    },
    {
      '1': 'songs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.music_room.v1.PlaylistSongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `AddSongToPlaylistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addSongToPlaylistResponseDescriptor = $convert.base64Decode(
    'ChlBZGRTb25nVG9QbGF5bGlzdFJlc3BvbnNlEjYKCHBsYXlsaXN0GAEgASgLMhoubXVzaWNfcm'
    '9vbS52MS5QbGF5bGlzdERUT1IIcGxheWxpc3QSNAoFc29uZ3MYAiADKAsyHi5tdXNpY19yb29t'
    'LnYxLlBsYXlsaXN0U29uZ0RUT1IFc29uZ3M=');

@$core.Deprecated('Use removeSongFromPlaylistRequestDescriptor instead')
const RemoveSongFromPlaylistRequest$json = {
  '1': 'RemoveSongFromPlaylistRequest',
  '2': [
    {'1': 'playlist_id', '3': 1, '4': 1, '5': 3, '10': 'playlistId'},
    {'1': 'playlist_song_id', '3': 2, '4': 1, '5': 3, '10': 'playlistSongId'},
  ],
};

/// Descriptor for `RemoveSongFromPlaylistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeSongFromPlaylistRequestDescriptor =
    $convert.base64Decode(
        'Ch1SZW1vdmVTb25nRnJvbVBsYXlsaXN0UmVxdWVzdBIfCgtwbGF5bGlzdF9pZBgBIAEoA1IKcG'
        'xheWxpc3RJZBIoChBwbGF5bGlzdF9zb25nX2lkGAIgASgDUg5wbGF5bGlzdFNvbmdJZA==');

@$core.Deprecated('Use removeSongFromPlaylistResponseDescriptor instead')
const RemoveSongFromPlaylistResponse$json = {
  '1': 'RemoveSongFromPlaylistResponse',
  '2': [
    {
      '1': 'playlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlist'
    },
    {
      '1': 'songs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.music_room.v1.PlaylistSongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `RemoveSongFromPlaylistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeSongFromPlaylistResponseDescriptor =
    $convert.base64Decode(
        'Ch5SZW1vdmVTb25nRnJvbVBsYXlsaXN0UmVzcG9uc2USNgoIcGxheWxpc3QYASABKAsyGi5tdX'
        'NpY19yb29tLnYxLlBsYXlsaXN0RFRPUghwbGF5bGlzdBI0CgVzb25ncxgCIAMoCzIeLm11c2lj'
        'X3Jvb20udjEuUGxheWxpc3RTb25nRFRPUgVzb25ncw==');

@$core.Deprecated('Use getPlaylistRequestDescriptor instead')
const GetPlaylistRequest$json = {
  '1': 'GetPlaylistRequest',
  '2': [
    {'1': 'playlist_id', '3': 1, '4': 1, '5': 3, '10': 'playlistId'},
  ],
};

/// Descriptor for `GetPlaylistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistRequestDescriptor = $convert.base64Decode(
    'ChJHZXRQbGF5bGlzdFJlcXVlc3QSHwoLcGxheWxpc3RfaWQYASABKANSCnBsYXlsaXN0SWQ=');

@$core.Deprecated('Use getPlaylistResponseDescriptor instead')
const GetPlaylistResponse$json = {
  '1': 'GetPlaylistResponse',
  '2': [
    {
      '1': 'playlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlist'
    },
    {
      '1': 'songs',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.music_room.v1.PlaylistSongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `GetPlaylistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistResponseDescriptor = $convert.base64Decode(
    'ChNHZXRQbGF5bGlzdFJlc3BvbnNlEjYKCHBsYXlsaXN0GAEgASgLMhoubXVzaWNfcm9vbS52MS'
    '5QbGF5bGlzdERUT1IIcGxheWxpc3QSNAoFc29uZ3MYAiADKAsyHi5tdXNpY19yb29tLnYxLlBs'
    'YXlsaXN0U29uZ0RUT1IFc29uZ3M=');
