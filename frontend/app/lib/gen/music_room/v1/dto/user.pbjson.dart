// This is a generated file - do not edit.
//
// Generated from music_room/v1/dto/user.proto.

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
      '6': '.music_room.v1.PlaylistDTO',
      '10': 'playlists'
    },
  ],
};

/// Descriptor for `UserDTO`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userDTODescriptor = $convert.base64Decode(
    'CgdVc2VyRFRPEg4KAmlkGAEgASgJUgJpZBIaCgh1c2VybmFtZRgCIAEoCVIIdXNlcm5hbWUSHQ'
    'oKYXZhdGFyX3VybBgDIAEoCVIJYXZhdGFyVXJsEjgKCXBsYXlsaXN0cxgEIAMoCzIaLm11c2lj'
    'X3Jvb20udjEuUGxheWxpc3REVE9SCXBsYXlsaXN0cw==');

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
