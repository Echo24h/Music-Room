// This is a generated file - do not edit.
//
// Generated from app/v1/contracts.proto.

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
      '6': '.app.v1.SongDTO',
      '10': 'song'
    },
    {
      '1': 'playback_state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.PlaybackStateDTO',
      '10': 'playbackState'
    },
  ],
};

/// Descriptor for `SongDetailDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDetailDTODescriptor = $convert.base64Decode(
    'Cg1Tb25nRGV0YWlsRFRPEiMKBHNvbmcYASABKAsyDy5hcHAudjEuU29uZ0RUT1IEc29uZxI/Cg'
    '5wbGF5YmFja19zdGF0ZRgCIAEoCzIYLmFwcC52MS5QbGF5YmFja1N0YXRlRFRPUg1wbGF5YmFj'
    'a1N0YXRl');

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

@$core.Deprecated('Use getPlaylistsRequestDescriptor instead')
const GetPlaylistsRequest$json = {
  '1': 'GetPlaylistsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetPlaylistsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistsRequestDescriptor =
    $convert.base64Decode(
        'ChNHZXRQbGF5bGlzdHNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use getPlaylistsResponseDescriptor instead')
const GetPlaylistsResponse$json = {
  '1': 'GetPlaylistsResponse',
  '2': [
    {
      '1': 'playlists',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.v1.PlaylistDTO',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `GetPlaylistsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistsResponseDescriptor = $convert.base64Decode(
    'ChRHZXRQbGF5bGlzdHNSZXNwb25zZRIxCglwbGF5bGlzdHMYASADKAsyEy5hcHAudjEuUGxheW'
    'xpc3REVE9SCXBsYXlsaXN0cw==');

@$core.Deprecated('Use getPlaylistRequestDescriptor instead')
const GetPlaylistRequest$json = {
  '1': 'GetPlaylistRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetPlaylistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistRequestDescriptor =
    $convert.base64Decode('ChJHZXRQbGF5bGlzdFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use getSongsRequestDescriptor instead')
const GetSongsRequest$json = {
  '1': 'GetSongsRequest',
  '2': [
    {'1': 'playlist_id', '3': 1, '4': 1, '5': 9, '10': 'playlistId'},
  ],
};

/// Descriptor for `GetSongsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongsRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRTb25nc1JlcXVlc3QSHwoLcGxheWxpc3RfaWQYASABKAlSCnBsYXlsaXN0SWQ=');

@$core.Deprecated('Use getSongsResponseDescriptor instead')
const GetSongsResponse$json = {
  '1': 'GetSongsResponse',
  '2': [
    {
      '1': 'songs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.v1.SongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `GetSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongsResponseDescriptor = $convert.base64Decode(
    'ChBHZXRTb25nc1Jlc3BvbnNlEiUKBXNvbmdzGAEgAygLMg8uYXBwLnYxLlNvbmdEVE9SBXNvbm'
    'dz');

@$core.Deprecated('Use getSongRequestDescriptor instead')
const GetSongRequest$json = {
  '1': 'GetSongRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetSongRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongRequestDescriptor =
    $convert.base64Decode('Cg5HZXRTb25nUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use getSongResponseDescriptor instead')
const GetSongResponse$json = {
  '1': 'GetSongResponse',
  '2': [
    {
      '1': 'song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `GetSongResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRTb25nUmVzcG9uc2USIwoEc29uZxgBIAEoCzIPLmFwcC52MS5Tb25nRFRPUgRzb25n');

@$core.Deprecated('Use searchSongsRequestDescriptor instead')
const SearchSongsRequest$json = {
  '1': 'SearchSongsRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `SearchSongsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchSongsRequestDescriptor = $convert
    .base64Decode('ChJTZWFyY2hTb25nc1JlcXVlc3QSFAoFcXVlcnkYASABKAlSBXF1ZXJ5');

@$core.Deprecated('Use searchSongsResponseDescriptor instead')
const SearchSongsResponse$json = {
  '1': 'SearchSongsResponse',
  '2': [
    {
      '1': 'songs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.v1.SongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `SearchSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchSongsResponseDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hTb25nc1Jlc3BvbnNlEiUKBXNvbmdzGAEgAygLMg8uYXBwLnYxLlNvbmdEVE9SBX'
    'Nvbmdz');

@$core.Deprecated('Use watchSongsRequestDescriptor instead')
const WatchSongsRequest$json = {
  '1': 'WatchSongsRequest',
  '2': [
    {'1': 'filter', '3': 1, '4': 1, '5': 9, '10': 'filter'},
  ],
};

/// Descriptor for `WatchSongsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchSongsRequestDescriptor = $convert.base64Decode(
    'ChFXYXRjaFNvbmdzUmVxdWVzdBIWCgZmaWx0ZXIYASABKAlSBmZpbHRlcg==');

@$core.Deprecated('Use syncSongsRequestDescriptor instead')
const SyncSongsRequest$json = {
  '1': 'SyncSongsRequest',
  '2': [
    {'1': 'filter', '3': 1, '4': 1, '5': 9, '10': 'filter'},
  ],
};

/// Descriptor for `SyncSongsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncSongsRequestDescriptor = $convert
    .base64Decode('ChBTeW5jU29uZ3NSZXF1ZXN0EhYKBmZpbHRlchgBIAEoCVIGZmlsdGVy');

@$core.Deprecated('Use syncSongsResponseDescriptor instead')
const SyncSongsResponse$json = {
  '1': 'SyncSongsResponse',
  '2': [
    {
      '1': 'song_added',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongAddedDTO',
      '9': 0,
      '10': 'songAdded'
    },
    {
      '1': 'song_deleted',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDeletedDTO',
      '9': 0,
      '10': 'songDeleted'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.v1.ServerHeartbeatDTO',
      '9': 0,
      '10': 'heartbeat'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `SyncSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncSongsResponseDescriptor = $convert.base64Decode(
    'ChFTeW5jU29uZ3NSZXNwb25zZRI1Cgpzb25nX2FkZGVkGAEgASgLMhQuYXBwLnYxLlNvbmdBZG'
    'RlZERUT0gAUglzb25nQWRkZWQSOwoMc29uZ19kZWxldGVkGAIgASgLMhYuYXBwLnYxLlNvbmdE'
    'ZWxldGVkRFRPSABSC3NvbmdEZWxldGVkEjoKCWhlYXJ0YmVhdBgDIAEoCzIaLmFwcC52MS5TZX'
    'J2ZXJIZWFydGJlYXREVE9IAFIJaGVhcnRiZWF0QgcKBWV2ZW50');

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

@$core.Deprecated('Use syncSongDetailRequestDescriptor instead')
const SyncSongDetailRequest$json = {
  '1': 'SyncSongDetailRequest',
  '2': [
    {
      '1': 'play_song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.PlaySongActionDTO',
      '9': 0,
      '10': 'playSong'
    },
    {
      '1': 'update_progress',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.UpdateProgressDTO',
      '9': 0,
      '10': 'updateProgress'
    },
  ],
  '8': [
    {'1': 'action'},
  ],
};

/// Descriptor for `SyncSongDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncSongDetailRequestDescriptor = $convert.base64Decode(
    'ChVTeW5jU29uZ0RldGFpbFJlcXVlc3QSOAoJcGxheV9zb25nGAEgASgLMhkuYXBwLnYxLlBsYX'
    'lTb25nQWN0aW9uRFRPSABSCHBsYXlTb25nEkQKD3VwZGF0ZV9wcm9ncmVzcxgCIAEoCzIZLmFw'
    'cC52MS5VcGRhdGVQcm9ncmVzc0RUT0gAUg51cGRhdGVQcm9ncmVzc0IICgZhY3Rpb24=');

@$core.Deprecated('Use syncSongDetailResponseDescriptor instead')
const SyncSongDetailResponse$json = {
  '1': 'SyncSongDetailResponse',
  '2': [
    {
      '1': 'play_song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.PlaySongActionDTO',
      '9': 0,
      '10': 'playSong'
    },
    {
      '1': 'update_progress',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.UpdateProgressDTO',
      '9': 0,
      '10': 'updateProgress'
    },
  ],
  '8': [
    {'1': 'action'},
  ],
};

/// Descriptor for `SyncSongDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List syncSongDetailResponseDescriptor = $convert.base64Decode(
    'ChZTeW5jU29uZ0RldGFpbFJlc3BvbnNlEjgKCXBsYXlfc29uZxgBIAEoCzIZLmFwcC52MS5QbG'
    'F5U29uZ0FjdGlvbkRUT0gAUghwbGF5U29uZxJECg91cGRhdGVfcHJvZ3Jlc3MYAiABKAsyGS5h'
    'cHAudjEuVXBkYXRlUHJvZ3Jlc3NEVE9IAFIOdXBkYXRlUHJvZ3Jlc3NCCAoGYWN0aW9u');

@$core.Deprecated('Use getSongDetailRequestDescriptor instead')
const GetSongDetailRequest$json = {
  '1': 'GetSongDetailRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetSongDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongDetailRequestDescriptor = $convert
    .base64Decode('ChRHZXRTb25nRGV0YWlsUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use getSongDetailResponseDescriptor instead')
const GetSongDetailResponse$json = {
  '1': 'GetSongDetailResponse',
  '2': [
    {
      '1': 'song_detail',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDetailDTO',
      '10': 'songDetail'
    },
  ],
};

/// Descriptor for `GetSongDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongDetailResponseDescriptor = $convert.base64Decode(
    'ChVHZXRTb25nRGV0YWlsUmVzcG9uc2USNgoLc29uZ19kZXRhaWwYASABKAsyFS5hcHAudjEuU2'
    '9uZ0RldGFpbERUT1IKc29uZ0RldGFpbA==');

@$core.Deprecated('Use watchSongDetailRequestDescriptor instead')
const WatchSongDetailRequest$json = {
  '1': 'WatchSongDetailRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `WatchSongDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchSongDetailRequestDescriptor = $convert
    .base64Decode('ChZXYXRjaFNvbmdEZXRhaWxSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use watchSongDetailResponseDescriptor instead')
const WatchSongDetailResponse$json = {
  '1': 'WatchSongDetailResponse',
  '2': [
    {
      '1': 'song_detail',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDetailDTO',
      '9': 0,
      '10': 'songDetail'
    },
    {
      '1': 'playback_state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.PlaybackStateDTO',
      '9': 0,
      '10': 'playbackState'
    },
  ],
  '8': [
    {'1': 'update'},
  ],
};

/// Descriptor for `WatchSongDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchSongDetailResponseDescriptor = $convert.base64Decode(
    'ChdXYXRjaFNvbmdEZXRhaWxSZXNwb25zZRI4Cgtzb25nX2RldGFpbBgBIAEoCzIVLmFwcC52MS'
    '5Tb25nRGV0YWlsRFRPSABSCnNvbmdEZXRhaWwSQQoOcGxheWJhY2tfc3RhdGUYAiABKAsyGC5h'
    'cHAudjEuUGxheWJhY2tTdGF0ZURUT0gAUg1wbGF5YmFja1N0YXRlQggKBnVwZGF0ZQ==');

@$core.Deprecated('Use watchSongsResponseDescriptor instead')
const WatchSongsResponse$json = {
  '1': 'WatchSongsResponse',
  '2': [
    {
      '1': 'song_added',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongAddedDTO',
      '9': 0,
      '10': 'songAdded'
    },
    {
      '1': 'song_deleted',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDeletedDTO',
      '9': 0,
      '10': 'songDeleted'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.v1.ServerHeartbeatDTO',
      '9': 0,
      '10': 'heartbeat'
    },
  ],
  '8': [
    {'1': 'event'},
  ],
};

/// Descriptor for `WatchSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List watchSongsResponseDescriptor = $convert.base64Decode(
    'ChJXYXRjaFNvbmdzUmVzcG9uc2USNQoKc29uZ19hZGRlZBgBIAEoCzIULmFwcC52MS5Tb25nQW'
    'RkZWREVE9IAFIJc29uZ0FkZGVkEjsKDHNvbmdfZGVsZXRlZBgCIAEoCzIWLmFwcC52MS5Tb25n'
    'RGVsZXRlZERUT0gAUgtzb25nRGVsZXRlZBI6CgloZWFydGJlYXQYAyABKAsyGi5hcHAudjEuU2'
    'VydmVySGVhcnRiZWF0RFRPSABSCWhlYXJ0YmVhdEIHCgVldmVudA==');

@$core.Deprecated('Use songAddedDTODescriptor instead')
const SongAddedDTO$json = {
  '1': 'SongAddedDTO',
  '2': [
    {
      '1': 'song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `SongAddedDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songAddedDTODescriptor = $convert.base64Decode(
    'CgxTb25nQWRkZWREVE8SIwoEc29uZxgBIAEoCzIPLmFwcC52MS5Tb25nRFRPUgRzb25n');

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

@$core.Deprecated('Use userDTODescriptor instead')
const UserDTO$json = {
  '1': 'UserDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_url', '3': 3, '4': 1, '5': 9, '10': 'avatarUrl'},
    {
      '1': 'playlists',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.app.v1.PlaylistDTO',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `UserDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDTODescriptor = $convert.base64Decode(
    'CgdVc2VyRFRPEg4KAmlkGAEgASgJUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWUSHQ'
    'oKYXZhdGFyX3VybBgDIAEoCVIJYXZhdGFyVXJsEjEKCXBsYXlsaXN0cxgEIAMoCzITLmFwcC52'
    'MS5QbGF5bGlzdERUT1IJcGxheWxpc3Rz');

@$core.Deprecated('Use friendDTODescriptor instead')
const FriendDTO$json = {
  '1': 'FriendDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_url', '3': 3, '4': 1, '5': 9, '10': 'avatarUrl'},
  ],
};

/// Descriptor for `FriendDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendDTODescriptor = $convert.base64Decode(
    'CglGcmllbmREVE8SDgoCaWQYASABKAlSAmlkEhoKCHVzZXJuYW1lGAIgASgJUgh1c2VybmFtZR'
    'IdCgphdmF0YXJfdXJsGAMgASgJUglhdmF0YXJVcmw=');

@$core.Deprecated('Use getUserRequestDescriptor instead')
const GetUserRequest$json = {
  '1': 'GetUserRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetUserRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserRequestDescriptor =
    $convert.base64Decode('Cg5HZXRVc2VyUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use getUserResponseDescriptor instead')
const GetUserResponse$json = {
  '1': 'GetUserResponse',
  '2': [
    {
      '1': 'user',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.UserDTO',
      '10': 'user'
    },
  ],
};

/// Descriptor for `GetUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRVc2VyUmVzcG9uc2USIwoEdXNlchgBIAEoCzIPLmFwcC52MS5Vc2VyRFRPUgR1c2Vy');

@$core.Deprecated('Use getFriendsRequestDescriptor instead')
const GetFriendsRequest$json = {
  '1': 'GetFriendsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetFriendsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendsRequestDescriptor = $convert.base64Decode(
    'ChFHZXRGcmllbmRzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use getFriendsResponseDescriptor instead')
const GetFriendsResponse$json = {
  '1': 'GetFriendsResponse',
  '2': [
    {
      '1': 'friends',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.v1.FriendDTO',
      '10': 'friends'
    },
  ],
};

/// Descriptor for `GetFriendsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendsResponseDescriptor = $convert.base64Decode(
    'ChJHZXRGcmllbmRzUmVzcG9uc2USKwoHZnJpZW5kcxgBIAMoCzIRLmFwcC52MS5GcmllbmREVE'
    '9SB2ZyaWVuZHM=');

@$core.Deprecated('Use getFriendRequestDescriptor instead')
const GetFriendRequest$json = {
  '1': 'GetFriendRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `GetFriendRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendRequestDescriptor =
    $convert.base64Decode('ChBHZXRGcmllbmRSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use getFriendResponseDescriptor instead')
const GetFriendResponse$json = {
  '1': 'GetFriendResponse',
  '2': [
    {
      '1': 'friend',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.FriendDTO',
      '10': 'friend'
    },
  ],
};

/// Descriptor for `GetFriendResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendResponseDescriptor = $convert.base64Decode(
    'ChFHZXRGcmllbmRSZXNwb25zZRIpCgZmcmllbmQYASABKAsyES5hcHAudjEuRnJpZW5kRFRPUg'
    'ZmcmllbmQ=');

@$core.Deprecated('Use musicEventDTODescriptor instead')
const MusicEventDTO$json = {
  '1': 'MusicEventDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'image_url', '3': 4, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'date', '3': 5, '4': 1, '5': 9, '10': 'date'},
  ],
};

/// Descriptor for `MusicEventDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List musicEventDTODescriptor = $convert.base64Decode(
    'Cg1NdXNpY0V2ZW50RFRPEg4KAmlkGAEgASgJUgJpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSIA'
    'oLZGVzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEhsKCWltYWdlX3VybBgEIAEoCVIIaW1h'
    'Z2VVcmwSEgoEZGF0ZRgFIAEoCVIEZGF0ZQ==');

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
      '6': '.app.v1.MusicEventDTO',
      '10': 'events'
    },
  ],
};

/// Descriptor for `GetMusicEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventsResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRNdXNpY0V2ZW50c1Jlc3BvbnNlEi0KBmV2ZW50cxgBIAMoCzIVLmFwcC52MS5NdXNpY0'
        'V2ZW50RFRPUgZldmVudHM=');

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
      '6': '.app.v1.MusicEventDTO',
      '10': 'event'
    },
  ],
};

/// Descriptor for `GetMusicEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventResponseDescriptor = $convert.base64Decode(
    'ChVHZXRNdXNpY0V2ZW50UmVzcG9uc2USKwoFZXZlbnQYASABKAsyFS5hcHAudjEuTXVzaWNFdm'
    'VudERUT1IFZXZlbnQ=');
