// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/music.proto.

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

@$core.Deprecated('Use songAddedDTODescriptor instead')
const SongAddedDTO$json = {
  '1': 'SongAddedDTO',
  '2': [
    {
      '1': 'song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `SongAddedDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songAddedDTODescriptor = $convert.base64Decode(
    'CgxTb25nQWRkZWREVE8SKgoEc29uZxgBIAEoCzIWLm11c2ljX3Jvb20udjEuU29uZ0RUT1IEc2'
    '9uZw==');

@$core.Deprecated('Use songDeletedDTODescriptor instead')
const SongDeletedDTO$json = {
  '1': 'SongDeletedDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `SongDeletedDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDeletedDTODescriptor =
    $convert.base64Decode('Cg5Tb25nRGVsZXRlZERUTxIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use playbackStateDTODescriptor instead')
const PlaybackStateDTO$json = {
  '1': 'PlaybackStateDTO',
  '2': [
    {'1': 'playing', '3': 1, '4': 1, '5': 8, '10': 'playing'},
    {
      '1': 'current_position_ms',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'currentPositionMs'
    },
    {
      '1': 'updated_at_timestamp',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'updatedAtTimestamp'
    },
  ],
};

/// Descriptor for `PlaybackStateDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playbackStateDTODescriptor = $convert.base64Decode(
    'ChBQbGF5YmFja1N0YXRlRFRPEhgKB3BsYXlpbmcYASABKAhSB3BsYXlpbmcSLgoTY3VycmVudF'
    '9wb3NpdGlvbl9tcxgCIAEoA1IRY3VycmVudFBvc2l0aW9uTXMSMAoUdXBkYXRlZF9hdF90aW1l'
    'c3RhbXAYAyABKANSEnVwZGF0ZWRBdFRpbWVzdGFtcA==');

@$core.Deprecated('Use playSongActionDTODescriptor instead')
const PlaySongActionDTO$json = {
  '1': 'PlaySongActionDTO',
  '2': [
    {
      '1': 'start_position_ms',
      '3': 1,
      '4': 1,
      '5': 3,
      '9': 0,
      '10': 'startPositionMs',
      '17': true
    },
  ],
  '8': [
    {'1': '_start_position_ms'},
  ],
};

/// Descriptor for `PlaySongActionDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playSongActionDTODescriptor = $convert.base64Decode(
    'ChFQbGF5U29uZ0FjdGlvbkRUTxIvChFzdGFydF9wb3NpdGlvbl9tcxgBIAEoA0gAUg9zdGFydF'
    'Bvc2l0aW9uTXOIAQFCFAoSX3N0YXJ0X3Bvc2l0aW9uX21z');

@$core.Deprecated('Use songDTODescriptor instead')
const SongDTO$json = {
  '1': 'SongDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'artist', '3': 3, '4': 1, '5': 9, '10': 'artist'},
    {'1': 'duration', '3': 4, '4': 1, '5': 9, '10': 'duration'},
    {'1': 'album_art_url', '3': 5, '4': 1, '5': 9, '10': 'albumArtUrl'},
    {'1': 'is_liked', '3': 6, '4': 1, '5': 8, '10': 'isLiked'},
  ],
};

/// Descriptor for `SongDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDTODescriptor = $convert.base64Decode(
    'CgdTb25nRFRPEg4KAmlkGAEgASgJUgJpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSFgoGYXJ0aX'
    'N0GAMgASgJUgZhcnRpc3QSGgoIZHVyYXRpb24YBCABKAlSCGR1cmF0aW9uEiIKDWFsYnVtX2Fy'
    'dF91cmwYBSABKAlSC2FsYnVtQXJ0VXJsEhkKCGlzX2xpa2VkGAYgASgIUgdpc0xpa2Vk');

@$core.Deprecated('Use songDetailDTODescriptor instead')
const SongDetailDTO$json = {
  '1': 'SongDetailDTO',
  '2': [
    {
      '1': 'song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDTO',
      '10': 'song'
    },
    {
      '1': 'playback_state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaybackStateDTO',
      '10': 'playbackState'
    },
  ],
};

/// Descriptor for `SongDetailDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDetailDTODescriptor = $convert.base64Decode(
    'Cg1Tb25nRGV0YWlsRFRPEioKBHNvbmcYASABKAsyFi5tdXNpY19yb29tLnYxLlNvbmdEVE9SBH'
    'NvbmcSRgoOcGxheWJhY2tfc3RhdGUYAiABKAsyHy5tdXNpY19yb29tLnYxLlBsYXliYWNrU3Rh'
    'dGVEVE9SDXBsYXliYWNrU3RhdGU=');

@$core.Deprecated('Use playlistDTODescriptor instead')
const PlaylistDTO$json = {
  '1': 'PlaylistDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'image_url', '3': 3, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'track_count', '3': 4, '4': 1, '5': 5, '10': 'trackCount'},
    {'1': 'is_my_playlist', '3': 5, '4': 1, '5': 8, '10': 'isMyPlaylist'},
    {
      '1': 'participant_avatars',
      '3': 6,
      '4': 3,
      '5': 9,
      '10': 'participantAvatars'
    },
  ],
};

/// Descriptor for `PlaylistDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playlistDTODescriptor = $convert.base64Decode(
    'CgtQbGF5bGlzdERUTxIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEhsKCW'
    'ltYWdlX3VybBgDIAEoCVIIaW1hZ2VVcmwSHwoLdHJhY2tfY291bnQYBCABKAVSCnRyYWNrQ291'
    'bnQSJAoOaXNfbXlfcGxheWxpc3QYBSABKAhSDGlzTXlQbGF5bGlzdBIvChNwYXJ0aWNpcGFudF'
    '9hdmF0YXJzGAYgAygJUhJwYXJ0aWNpcGFudEF2YXRhcnM=');
