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

@$core.Deprecated('Use songDescriptor instead')
const Song$json = {
  '1': 'Song',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'artist', '3': 3, '4': 1, '5': 9, '10': 'artist'},
    {'1': 'duration', '3': 4, '4': 1, '5': 9, '10': 'duration'},
    {'1': 'album_art_url', '3': 5, '4': 1, '5': 9, '10': 'albumArtUrl'},
    {'1': 'is_liked', '3': 6, '4': 1, '5': 8, '10': 'isLiked'},
  ],
};

/// Descriptor for `Song`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDescriptor = $convert.base64Decode(
    'CgRTb25nEg4KAmlkGAEgASgJUgJpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSFgoGYXJ0aXN0GA'
    'MgASgJUgZhcnRpc3QSGgoIZHVyYXRpb24YBCABKAlSCGR1cmF0aW9uEiIKDWFsYnVtX2FydF91'
    'cmwYBSABKAlSC2FsYnVtQXJ0VXJsEhkKCGlzX2xpa2VkGAYgASgIUgdpc0xpa2Vk');

@$core.Deprecated('Use playlistDescriptor instead')
const Playlist$json = {
  '1': 'Playlist',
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

/// Descriptor for `Playlist`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List playlistDescriptor = $convert.base64Decode(
    'CghQbGF5bGlzdBIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEhsKCWltYW'
    'dlX3VybBgDIAEoCVIIaW1hZ2VVcmwSHwoLdHJhY2tfY291bnQYBCABKAVSCnRyYWNrQ291bnQS'
    'JAoOaXNfbXlfcGxheWxpc3QYBSABKAhSDGlzTXlQbGF5bGlzdBIvChNwYXJ0aWNpcGFudF9hdm'
    'F0YXJzGAYgAygJUhJwYXJ0aWNpcGFudEF2YXRhcnM=');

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
      '6': '.app.v1.Playlist',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `GetPlaylistsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlaylistsResponseDescriptor = $convert.base64Decode(
    'ChRHZXRQbGF5bGlzdHNSZXNwb25zZRIuCglwbGF5bGlzdHMYASADKAsyEC5hcHAudjEuUGxheW'
    'xpc3RSCXBsYXlsaXN0cw==');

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
    {'1': 'songs', '3': 1, '4': 3, '5': 11, '6': '.app.v1.Song', '10': 'songs'},
  ],
};

/// Descriptor for `GetSongsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongsResponseDescriptor = $convert.base64Decode(
    'ChBHZXRTb25nc1Jlc3BvbnNlEiIKBXNvbmdzGAEgAygLMgwuYXBwLnYxLlNvbmdSBXNvbmdz');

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
    {'1': 'song', '3': 1, '4': 1, '5': 11, '6': '.app.v1.Song', '10': 'song'},
  ],
};

/// Descriptor for `GetSongResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSongResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRTb25nUmVzcG9uc2USIAoEc29uZxgBIAEoCzIMLmFwcC52MS5Tb25nUgRzb25n');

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

@$core.Deprecated('Use watchSongsResponseDescriptor instead')
const WatchSongsResponse$json = {
  '1': 'WatchSongsResponse',
  '2': [
    {
      '1': 'song_added',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongAddedEvent',
      '9': 0,
      '10': 'songAdded'
    },
    {
      '1': 'song_deleted',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.v1.SongDeletedEvent',
      '9': 0,
      '10': 'songDeleted'
    },
    {
      '1': 'heartbeat',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.v1.ServerHeartbeat',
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
    'ChJXYXRjaFNvbmdzUmVzcG9uc2USNwoKc29uZ19hZGRlZBgBIAEoCzIWLmFwcC52MS5Tb25nQW'
    'RkZWRFdmVudEgAUglzb25nQWRkZWQSPQoMc29uZ19kZWxldGVkGAIgASgLMhguYXBwLnYxLlNv'
    'bmdEZWxldGVkRXZlbnRIAFILc29uZ0RlbGV0ZWQSNwoJaGVhcnRiZWF0GAMgASgLMhcuYXBwLn'
    'YxLlNlcnZlckhlYXJ0YmVhdEgAUgloZWFydGJlYXRCBwoFZXZlbnQ=');

@$core.Deprecated('Use songAddedEventDescriptor instead')
const SongAddedEvent$json = {
  '1': 'SongAddedEvent',
  '2': [
    {'1': 'song', '3': 1, '4': 1, '5': 11, '6': '.app.v1.Song', '10': 'song'},
  ],
};

/// Descriptor for `SongAddedEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songAddedEventDescriptor = $convert.base64Decode(
    'Cg5Tb25nQWRkZWRFdmVudBIgCgRzb25nGAEgASgLMgwuYXBwLnYxLlNvbmdSBHNvbmc=');

@$core.Deprecated('Use songDeletedEventDescriptor instead')
const SongDeletedEvent$json = {
  '1': 'SongDeletedEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `SongDeletedEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDeletedEventDescriptor =
    $convert.base64Decode('ChBTb25nRGVsZXRlZEV2ZW50Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use serverHeartbeatDescriptor instead')
const ServerHeartbeat$json = {
  '1': 'ServerHeartbeat',
  '2': [
    {'1': 'timestamp', '3': 1, '4': 1, '5': 3, '10': 'timestamp'},
  ],
};

/// Descriptor for `ServerHeartbeat`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List serverHeartbeatDescriptor = $convert.base64Decode(
    'Cg9TZXJ2ZXJIZWFydGJlYXQSHAoJdGltZXN0YW1wGAEgASgDUgl0aW1lc3RhbXA=');

@$core.Deprecated('Use userDescriptor instead')
const User$json = {
  '1': 'User',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_url', '3': 3, '4': 1, '5': 9, '10': 'avatarUrl'},
    {
      '1': 'playlists',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.app.v1.Playlist',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `User`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDescriptor = $convert.base64Decode(
    'CgRVc2VyEg4KAmlkGAEgASgJUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWUSHQoKYX'
    'ZhdGFyX3VybBgDIAEoCVIJYXZhdGFyVXJsEi4KCXBsYXlsaXN0cxgEIAMoCzIQLmFwcC52MS5Q'
    'bGF5bGlzdFIJcGxheWxpc3Rz');

@$core.Deprecated('Use friendDescriptor instead')
const Friend$json = {
  '1': 'Friend',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'username', '3': 2, '4': 1, '5': 9, '10': 'username'},
    {'1': 'avatar_url', '3': 3, '4': 1, '5': 9, '10': 'avatarUrl'},
  ],
};

/// Descriptor for `Friend`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List friendDescriptor = $convert.base64Decode(
    'CgZGcmllbmQSDgoCaWQYASABKAlSAmlkEhoKCHVzZXJuYW1lGAIgASgJUgh1c2VybmFtZRIdCg'
    'phdmF0YXJfdXJsGAMgASgJUglhdmF0YXJVcmw=');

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
    {'1': 'user', '3': 1, '4': 1, '5': 11, '6': '.app.v1.User', '10': 'user'},
  ],
};

/// Descriptor for `GetUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRVc2VyUmVzcG9uc2USIAoEdXNlchgBIAEoCzIMLmFwcC52MS5Vc2VyUgR1c2Vy');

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
      '6': '.app.v1.Friend',
      '10': 'friends'
    },
  ],
};

/// Descriptor for `GetFriendsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendsResponseDescriptor = $convert.base64Decode(
    'ChJHZXRGcmllbmRzUmVzcG9uc2USKAoHZnJpZW5kcxgBIAMoCzIOLmFwcC52MS5GcmllbmRSB2'
    'ZyaWVuZHM=');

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
      '6': '.app.v1.Friend',
      '10': 'friend'
    },
  ],
};

/// Descriptor for `GetFriendResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendResponseDescriptor = $convert.base64Decode(
    'ChFHZXRGcmllbmRSZXNwb25zZRImCgZmcmllbmQYASABKAsyDi5hcHAudjEuRnJpZW5kUgZmcm'
    'llbmQ=');

@$core.Deprecated('Use musicEventDescriptor instead')
const MusicEvent$json = {
  '1': 'MusicEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'image_url', '3': 4, '4': 1, '5': 9, '10': 'imageUrl'},
    {'1': 'date', '3': 5, '4': 1, '5': 9, '10': 'date'},
  ],
};

/// Descriptor for `MusicEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List musicEventDescriptor = $convert.base64Decode(
    'CgpNdXNpY0V2ZW50Eg4KAmlkGAEgASgJUgJpZBIUCgV0aXRsZRgCIAEoCVIFdGl0bGUSIAoLZG'
    'VzY3JpcHRpb24YAyABKAlSC2Rlc2NyaXB0aW9uEhsKCWltYWdlX3VybBgEIAEoCVIIaW1hZ2VV'
    'cmwSEgoEZGF0ZRgFIAEoCVIEZGF0ZQ==');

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
      '6': '.app.v1.MusicEvent',
      '10': 'events'
    },
  ],
};

/// Descriptor for `GetMusicEventsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventsResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRNdXNpY0V2ZW50c1Jlc3BvbnNlEioKBmV2ZW50cxgBIAMoCzISLmFwcC52MS5NdXNpY0'
        'V2ZW50UgZldmVudHM=');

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
      '6': '.app.v1.MusicEvent',
      '10': 'event'
    },
  ],
};

/// Descriptor for `GetMusicEventResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMusicEventResponseDescriptor = $convert.base64Decode(
    'ChVHZXRNdXNpY0V2ZW50UmVzcG9uc2USKAoFZXZlbnQYASABKAsyEi5hcHAudjEuTXVzaWNFdm'
    'VudFIFZXZlbnQ=');
