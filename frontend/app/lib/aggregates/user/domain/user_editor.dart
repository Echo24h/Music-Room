import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:fixnum/fixnum.dart';
import 'package:chihuahua/chihuahua.dart';

import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/user/friend_request.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/models/user/relationship.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/core/models/user/user_summary.dart';
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $user_pb;

/// Chihuahua reactive editor for User profile and social relationships.
///
/// Encapsulates user profile state mutations, LWW semantics, and social interactions
/// via Chihuahua's unified command context and reactive event streams.
class UserEditor {
  final ChihuahuaClient client;
  final String userPublicId;
  final String clientId;

  UserProfile? _profile;
  final StreamController<UserProfile> _stateController =
      StreamController<UserProfile>.broadcast();

  UserEditor({
    required this.client,
    required this.userPublicId,
    this.clientId = 'flutter-client',
  });

  UserProfile? get currentProfile => _profile;
  Stream<UserProfile> get stateStream => _stateController.stream;

  // ---------------------------------------------------------------------------
  // Profile Queries & Mutations
  // ---------------------------------------------------------------------------

  Future<UserProfile> loadProfile() async {
    final req = $user_pb.GetUserRequest(
      publicId: userPublicId,
      viewerPublicId: userPublicId,
    );
    final (response, _) = await client.commandContext.call<$user_pb.GetUserRequest, $user_pb.GetUserResponse>(
      event: 'UserService.GetUser',
      request: req,
    );

    _profile = response.user.toDomain();
    _notify();
    return _profile!;
  }

  Future<UserProfile> getProfile([String? targetId]) async {
    final id = targetId ?? userPublicId;
    final req = $user_pb.GetUserRequest(
      publicId: id,
      viewerPublicId: userPublicId,
    );
    final (response, _) = await client.commandContext.call<$user_pb.GetUserRequest, $user_pb.GetUserResponse>(
      event: 'UserService.GetUser',
      request: req,
    );
    final profile = response.user.toDomain();
    if (id == userPublicId) {
      _profile = profile;
      _notify();
    }
    return profile;
  }

  Future<UserProfile> updateProfile(ProfileUpdate update) async {
    final req = update.toRequest(userPublicId);

    // Optimistically update local profile
    if (_profile != null) {
      _profile = UserProfile(
        publicId: _profile!.publicId,
        displayName: _profile!.displayName,
        visibility: {
          ..._profile!.visibility,
          ...update.visibility,
        },
        avatarUrl: _profile!.avatarUrl,
        firstName: update.firstName ?? _profile!.firstName,
        lastName: update.lastName ?? _profile!.lastName,
        bio: update.bio ?? _profile!.bio,
        birthDate: update.birthDate ?? _profile!.birthDate,
        city: update.city ?? _profile!.city,
        countryCode: update.countryCode ?? _profile!.countryCode,
        phoneNumber: update.phoneNumber ?? _profile!.phoneNumber,
      );
      _notify();
    }

    final (response, _) =
        await client.commandContext.call<$user_pb.UpdateUserProfileRequest, $user_pb.UpdateUserProfileResponse>(
      event: 'UserService.UpdateUserProfile',
      request: req,
    );

    _profile = response.user.toDomain();
    _notify();
    return _profile!;
  }

  Future<UserProfile> uploadAvatar(Uint8List imageBytes, String contentType) async {
    final req = $user_pb.UploadAvatarRequest(
      userPublicId: userPublicId,
      imageData: imageBytes,
      contentType: contentType,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.UploadAvatarRequest, $user_pb.UploadAvatarResponse>(
      event: 'UserService.UploadAvatar',
      request: req,
    );
    _profile = response.user.toDomain();
    _notify();
    return _profile!;
  }

  Future<UserProfile> deleteAvatar() async {
    final req = $user_pb.DeleteAvatarRequest(userPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.DeleteAvatarRequest, $user_pb.DeleteAvatarResponse>(
      event: 'UserService.DeleteAvatar',
      request: req,
    );
    _profile = response.user.toDomain();
    _notify();
    return _profile!;
  }

  // ---------------------------------------------------------------------------
  // Social Relationships & Friends
  // ---------------------------------------------------------------------------

  Future<Relationship> relationship(String targetPublicId) async {
    final req = $user_pb.GetUserRelationshipRequest(
      viewerPublicId: userPublicId,
      targetPublicId: targetPublicId,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.GetUserRelationshipRequest, $user_pb.GetUserRelationshipResponse>(
      event: 'UserService.GetUserRelationship',
      request: req,
    );
    return response.toRelationship();
  }

  Future<void> sendFriendRequest(String targetPublicId) async {
    final req = $user_pb.SendFriendRequestRequest(
      requesterPublicId: userPublicId,
      addresseePublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.SendFriendRequestRequest, $user_pb.SendFriendRequestResponse>(
      event: 'UserService.SendFriendRequest',
      request: req,
    );
  }

  Future<void> acceptFriendRequest(int requestId) async {
    final req = $user_pb.AcceptFriendRequestRequest(
      addresseePublicId: userPublicId,
      requestId: Int64(requestId),
    );
    await client.commandContext.call<$user_pb.AcceptFriendRequestRequest, $user_pb.AcceptFriendRequestResponse>(
      event: 'UserService.AcceptFriendRequest',
      request: req,
    );
  }

  Future<void> declineFriendRequest(int requestId) async {
    final req = $user_pb.DeclineFriendRequestRequest(
      addresseePublicId: userPublicId,
      requestId: Int64(requestId),
    );
    await client.commandContext.call<$user_pb.DeclineFriendRequestRequest, $user_pb.DeclineFriendRequestResponse>(
      event: 'UserService.DeclineFriendRequest',
      request: req,
    );
  }

  Future<void> removeFriend(String targetPublicId) async {
    final req = $user_pb.RemoveFriendRequest(
      userPublicId: userPublicId,
      friendPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.RemoveFriendRequest, $user_pb.RemoveFriendResponse>(
      event: 'UserService.RemoveFriend',
      request: req,
    );
  }

  Future<void> block(String targetPublicId) async {
    final req = $user_pb.BlockUserRequest(
      blockerPublicId: userPublicId,
      blockedPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.BlockUserRequest, $user_pb.BlockUserResponse>(
      event: 'UserService.BlockUser',
      request: req,
    );
  }

  Future<void> unblock(String targetPublicId) async {
    final req = $user_pb.UnblockUserRequest(
      blockerPublicId: userPublicId,
      blockedPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.UnblockUserRequest, $user_pb.UnblockUserResponse>(
      event: 'UserService.UnblockUser',
      request: req,
    );
  }

  Future<List<FriendSummary>> getFriends() async {
    final req = $user_pb.GetFriendsRequest(userPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.GetFriendsRequest, $user_pb.GetFriendsResponse>(
      event: 'UserService.GetFriends',
      request: req,
    );
    return [for (final f in response.friends) f.toFriendSummary()];
  }

  Future<List<UserSummary>> searchUsers(String query, {int limit = 20}) async {
    final req = $user_pb.SearchUsersRequest(
      viewerPublicId: userPublicId,
      query: query,
      limit: limit,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.SearchUsersRequest, $user_pb.SearchUsersResponse>(
      event: 'UserService.SearchUsers',
      request: req,
    );
    return [for (final u in response.users) u.toUserSummary()];
  }

  Future<List<FriendRequest>> getFriendRequests({required bool incoming}) async {
    final req = $user_pb.ListFriendRequestsRequest(
      userPublicId: userPublicId,
      direction: incoming ? 'incoming' : 'outgoing',
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.ListFriendRequestsRequest, $user_pb.ListFriendRequestsResponse>(
      event: 'UserService.ListFriendRequests',
      request: req,
    );
    return [for (final r in response.requests) r.toFriendRequest(incoming: incoming)];
  }

  Future<List<UserSummary>> getBlockedUsers() async {
    final req = $user_pb.ListBlockedUsersRequest(blockerPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.ListBlockedUsersRequest, $user_pb.ListBlockedUsersResponse>(
      event: 'UserService.ListBlockedUsers',
      request: req,
    );
    return [for (final u in response.blockedUsers) u.toUserSummary()];
  }

  void _notify() {
    if (_profile != null && !_stateController.isClosed) {
      _stateController.add(_profile!);
    }
  }

  void dispose() {
    _stateController.close();
  }
}
