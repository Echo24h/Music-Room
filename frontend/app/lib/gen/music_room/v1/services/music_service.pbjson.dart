// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/music_service.proto.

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

@$core.Deprecated('Use syncSongDetailRequestDescriptor instead')
const SyncSongDetailRequest$json = {
  '1': 'SyncSongDetailRequest',
  '2': [
    {
      '1': 'play_song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaySongActionDTO',
      '9': 0,
      '10': 'playSong'
    },
    {
      '1': 'update_progress',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.UpdateProgressDTO',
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
    'ChVTeW5jU29uZ0RldGFpbFJlcXVlc3QSPwoJcGxheV9zb25nGAEgASgLMiAubXVzaWNfcm9vbS'
    '52MS5QbGF5U29uZ0FjdGlvbkRUT0gAUghwbGF5U29uZxJLCg91cGRhdGVfcHJvZ3Jlc3MYAiAB'
    'KAsyIC5tdXNpY19yb29tLnYxLlVwZGF0ZVByb2dyZXNzRFRPSABSDnVwZGF0ZVByb2dyZXNzQg'
    'gKBmFjdGlvbg==');

@$core.Deprecated('Use syncSongDetailResponseDescriptor instead')
const SyncSongDetailResponse$json = {
  '1': 'SyncSongDetailResponse',
  '2': [
    {
      '1': 'play_song',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaySongActionDTO',
      '9': 0,
      '10': 'playSong'
    },
    {
      '1': 'update_progress',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.UpdateProgressDTO',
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
    'ChZTeW5jU29uZ0RldGFpbFJlc3BvbnNlEj8KCXBsYXlfc29uZxgBIAEoCzIgLm11c2ljX3Jvb2'
    '0udjEuUGxheVNvbmdBY3Rpb25EVE9IAFIIcGxheVNvbmcSSwoPdXBkYXRlX3Byb2dyZXNzGAIg'
    'ASgLMiAubXVzaWNfcm9vbS52MS5VcGRhdGVQcm9ncmVzc0RUT0gAUg51cGRhdGVQcm9ncmVzc0'
    'IICgZhY3Rpb24=');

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
      '6': '.music_room.v1.SongDetailDTO',
      '10': 'songDetail'
    },
  ],
};

/// Descriptor for `GetSongDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongDetailResponseDescriptor = $convert.base64Decode(
    'ChVHZXRTb25nRGV0YWlsUmVzcG9uc2USPQoLc29uZ19kZXRhaWwYASABKAsyHC5tdXNpY19yb2'
    '9tLnYxLlNvbmdEZXRhaWxEVE9SCnNvbmdEZXRhaWw=');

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
      '6': '.music_room.v1.SongDetailDTO',
      '9': 0,
      '10': 'songDetail'
    },
    {
      '1': 'playback_state',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.PlaybackStateDTO',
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
    'ChdXYXRjaFNvbmdEZXRhaWxSZXNwb25zZRI/Cgtzb25nX2RldGFpbBgBIAEoCzIcLm11c2ljX3'
    'Jvb20udjEuU29uZ0RldGFpbERUT0gAUgpzb25nRGV0YWlsEkgKDnBsYXliYWNrX3N0YXRlGAIg'
    'ASgLMh8ubXVzaWNfcm9vbS52MS5QbGF5YmFja1N0YXRlRFRPSABSDXBsYXliYWNrU3RhdGVCCA'
    'oGdXBkYXRl');

@$core.Deprecated('Use watchSongsResponseDescriptor instead')
const WatchSongsResponse$json = {
  '1': 'WatchSongsResponse',
  '2': [
    {
      '1': 'song_added',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongAddedDTO',
      '9': 0,
      '10': 'songAdded'
    },
    {
      '1': 'song_deleted',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDeletedDTO',
      '9': 0,
      '10': 'songDeleted'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.ServerHeartbeatDTO',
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
    'ChJXYXRjaFNvbmdzUmVzcG9uc2USPAoKc29uZ19hZGRlZBgBIAEoCzIbLm11c2ljX3Jvb20udj'
    'EuU29uZ0FkZGVkRFRPSABSCXNvbmdBZGRlZBJCCgxzb25nX2RlbGV0ZWQYAiABKAsyHS5tdXNp'
    'Y19yb29tLnYxLlNvbmdEZWxldGVkRFRPSABSC3NvbmdEZWxldGVkEkEKCWhlYXJ0YmVhdBgDIA'
    'EoCzIhLm11c2ljX3Jvb20udjEuU2VydmVySGVhcnRiZWF0RFRPSABSCWhlYXJ0YmVhdEIHCgVl'
    'dmVudA==');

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
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `GetPlaylistsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistsResponseDescriptor = $convert.base64Decode(
    'ChRHZXRQbGF5bGlzdHNSZXNwb25zZRI4CglwbGF5bGlzdHMYASADKAsyGi5tdXNpY19yb29tLn'
    'YxLlBsYXlsaXN0RFRPUglwbGF5bGlzdHM=');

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
      '6': '.music_room.v1.SongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `GetSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongsResponseDescriptor = $convert.base64Decode(
    'ChBHZXRTb25nc1Jlc3BvbnNlEiwKBXNvbmdzGAEgAygLMhYubXVzaWNfcm9vbS52MS5Tb25nRF'
    'RPUgVzb25ncw==');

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
      '6': '.music_room.v1.SongDTO',
      '10': 'song'
    },
  ],
};

/// Descriptor for `GetSongResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRTb25nUmVzcG9uc2USKgoEc29uZxgBIAEoCzIWLm11c2ljX3Jvb20udjEuU29uZ0RUT1'
    'IEc29uZw==');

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
      '6': '.music_room.v1.SongDTO',
      '10': 'songs'
    },
  ],
};

/// Descriptor for `SearchSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchSongsResponseDescriptor = $convert.base64Decode(
    'ChNTZWFyY2hTb25nc1Jlc3BvbnNlEiwKBXNvbmdzGAEgAygLMhYubXVzaWNfcm9vbS52MS5Tb2'
    '5nRFRPUgVzb25ncw==');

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
      '6': '.music_room.v1.SongAddedDTO',
      '9': 0,
      '10': 'songAdded'
    },
    {
      '1': 'song_deleted',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.SongDeletedDTO',
      '9': 0,
      '10': 'songDeleted'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.music_room.v1.ServerHeartbeatDTO',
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
    'ChFTeW5jU29uZ3NSZXNwb25zZRI8Cgpzb25nX2FkZGVkGAEgASgLMhsubXVzaWNfcm9vbS52MS'
    '5Tb25nQWRkZWREVE9IAFIJc29uZ0FkZGVkEkIKDHNvbmdfZGVsZXRlZBgCIAEoCzIdLm11c2lj'
    'X3Jvb20udjEuU29uZ0RlbGV0ZWREVE9IAFILc29uZ0RlbGV0ZWQSQQoJaGVhcnRiZWF0GAMgAS'
    'gLMiEubXVzaWNfcm9vbS52MS5TZXJ2ZXJIZWFydGJlYXREVE9IAFIJaGVhcnRiZWF0QgcKBWV2'
    'ZW50');
