// This is a generated file - do not edit.
//
// Generated from music_room/v1/services/user_service.proto.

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
      '6': '.music_room.v1.UserDTO',
      '10': 'user'
    },
  ],
};

/// Descriptor for `GetUserResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserResponseDescriptor = $convert.base64Decode(
    'Cg9HZXRVc2VyUmVzcG9uc2USKgoEdXNlchgBIAEoCzIWLm11c2ljX3Jvb20udjEuVXNlckRUT1'
    'IEdXNlcg==');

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
      '6': '.music_room.v1.FriendDTO',
      '10': 'friends'
    },
  ],
};

/// Descriptor for `GetFriendsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendsResponseDescriptor = $convert.base64Decode(
    'ChJHZXRGcmllbmRzUmVzcG9uc2USMgoHZnJpZW5kcxgBIAMoCzIYLm11c2ljX3Jvb20udjEuRn'
    'JpZW5kRFRPUgdmcmllbmRz');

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
      '6': '.music_room.v1.FriendDTO',
      '10': 'friend'
    },
  ],
};

/// Descriptor for `GetFriendResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFriendResponseDescriptor = $convert.base64Decode(
    'ChFHZXRGcmllbmRSZXNwb25zZRIwCgZmcmllbmQYASABKAsyGC5tdXNpY19yb29tLnYxLkZyaW'
    'VuZERUT1IGZnJpZW5k');
