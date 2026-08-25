// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/song.proto.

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

@$core.Deprecated('Use songDTODescriptor instead')
const SongDTO$json = {
  '1': 'SongDTO',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 3, '10': 'id'},
    {'1': 'deezer_song_id', '3': 2, '4': 1, '5': 3, '10': 'deezerSongId'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'duration_seconds', '3': 4, '4': 1, '5': 3, '10': 'durationSeconds'},
    {'1': 'artist_name', '3': 5, '4': 1, '5': 9, '10': 'artistName'},
    {'1': 'deezer_artist_id', '3': 6, '4': 1, '5': 3, '10': 'deezerArtistId'},
    {'1': 'album_title', '3': 7, '4': 1, '5': 9, '10': 'albumTitle'},
    {'1': 'deezer_album_id', '3': 8, '4': 1, '5': 3, '10': 'deezerAlbumId'},
    {'1': 'cover_url', '3': 9, '4': 1, '5': 9, '10': 'coverUrl'},
    {'1': 'preview_url', '3': 10, '4': 1, '5': 9, '10': 'previewUrl'},
    {'1': 'deezer_link', '3': 11, '4': 1, '5': 9, '10': 'deezerLink'},
  ],
};

/// Descriptor for `SongDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List songDTODescriptor = $convert.base64Decode(
    'CgdTb25nRFRPEg4KAmlkGAEgASgDUgJpZBIkCg5kZWV6ZXJfc29uZ19pZBgCIAEoA1IMZGVlem'
    'VyU29uZ0lkEhQKBXRpdGxlGAMgASgJUgV0aXRsZRIpChBkdXJhdGlvbl9zZWNvbmRzGAQgASgD'
    'Ug9kdXJhdGlvblNlY29uZHMSHwoLYXJ0aXN0X25hbWUYBSABKAlSCmFydGlzdE5hbWUSKAoQZG'
    'VlemVyX2FydGlzdF9pZBgGIAEoA1IOZGVlemVyQXJ0aXN0SWQSHwoLYWxidW1fdGl0bGUYByAB'
    'KAlSCmFsYnVtVGl0bGUSJgoPZGVlemVyX2FsYnVtX2lkGAggASgDUg1kZWV6ZXJBbGJ1bUlkEh'
    'sKCWNvdmVyX3VybBgJIAEoCVIIY292ZXJVcmwSHwoLcHJldmlld191cmwYCiABKAlSCnByZXZp'
    'ZXdVcmwSHwoLZGVlemVyX2xpbmsYCyABKAlSCmRlZXplckxpbms=');
