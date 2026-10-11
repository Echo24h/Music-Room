import 'dart:typed_data';
import 'package:fixnum/fixnum.dart';

import 'package:app/core/mapping/user.mapping.dart';
import 'package:app/core/models/user/friend_request.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/core/models/user/relationship.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/core/models/user/user_summary.dart';
import 'package:app/gen/chihuahua/v1/chihuahua.event.dart' as app_events;
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $user_pb;
import 'package:app/gen/music_room/v1/services/user/user.dart';
import 'package:app/gen/music_room/v1/services/user/user_repository.dart';

export 'package:app/gen/music_room/v1/services/user/user.dart';
export 'package:app/gen/music_room/v1/services/user/user_repository.dart';

/// Concrete domain Aggregate Root for [User], extending Chihuahua generated [UserBase].
class User extends UserBase {
  User({
    required super.aggregateId,
    required super.clockManager,
    super.capabilities,
    super.firstName,
    super.lastName,
    super.bio,
    super.birthDate,
    super.city,
    super.countryCode,
    super.phoneNumber,
    super.firstNameVisibility,
    super.lastNameVisibility,
    super.bioVisibility,
    super.birthDateVisibility,
    super.locationVisibility,
    super.phoneVisibility,
    super.preferencesVisibility,
    super.preferences,
  });

  User.fromPersistence({
    required super.snapshot,
    required super.clockManager,
  }) : super.fromPersistence();
}

/// Domain extensions on the generated [UserEditor] providing profile and social operations.
extension UserEditorActions on UserEditor {
  String get userPublicId => aggregate.aggregateId;

  UserProfile? get currentProfile {
    final state = aggregate.toSnapshot();
    return UserProfile(
      publicId: state.aggregateId,
      displayName: state.firstName ?? state.aggregateId,
      firstName: state.firstName,
      lastName: state.lastName,
      bio: state.bio,
      birthDate: state.birthDate != null && state.birthDate!.isNotEmpty
          ? DateTime.tryParse(state.birthDate!)
          : null,
      city: state.city,
      countryCode: state.countryCode,
      phoneNumber: state.phoneNumber,
      visibility: {
        ProfileField.firstName: ProfileVisibility.fromWire(state.firstNameVisibility) ?? ProfileField.firstName.defaultVisibility,
        ProfileField.lastName: ProfileVisibility.fromWire(state.lastNameVisibility) ?? ProfileField.lastName.defaultVisibility,
        ProfileField.bio: ProfileVisibility.fromWire(state.bioVisibility) ?? ProfileField.bio.defaultVisibility,
        ProfileField.birthDate: ProfileVisibility.fromWire(state.birthDateVisibility) ?? ProfileField.birthDate.defaultVisibility,
        ProfileField.location: ProfileVisibility.fromWire(state.locationVisibility) ?? ProfileField.location.defaultVisibility,
        ProfileField.phone: ProfileVisibility.fromWire(state.phoneVisibility) ?? ProfileField.phone.defaultVisibility,
        ProfileField.preferences: ProfileVisibility.fromWire(state.preferencesVisibility) ?? ProfileField.preferences.defaultVisibility,
      },
    );
  }

  Future<UserProfile> getProfile([String? targetId]) async {
    final id = targetId ?? userPublicId;
    final req = $user_pb.GetUserRequest(
      publicId: id,
      viewerPublicId: userPublicId,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.GetUserRequest, $user_pb.GetUserResponse>(
      event: app_events.EventRegistry.userService_getUser,
      request: req,
    );
    return response.user.toDomain();
  }

  Future<UserProfile> updateProfile(ProfileUpdate update) async {
    String formatDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    await updateUserProfile(
      firstName: update.firstName ?? aggregate.firstName ?? '',
      lastName: update.lastName ?? aggregate.lastName ?? '',
      bio: update.bio ?? aggregate.bio ?? '',
      birthDate: update.birthDate != null ? formatDate(update.birthDate!) : (aggregate.birthDate ?? ''),
      city: update.city ?? aggregate.city ?? '',
      countryCode: update.countryCode ?? aggregate.countryCode ?? '',
      phoneNumber: update.phoneNumber ?? aggregate.phoneNumber ?? '',
      firstNameVisibility: update.visibility[ProfileField.firstName]?.wire ?? aggregate.firstNameVisibility,
      lastNameVisibility: update.visibility[ProfileField.lastName]?.wire ?? aggregate.lastNameVisibility,
      bioVisibility: update.visibility[ProfileField.bio]?.wire ?? aggregate.bioVisibility,
      birthDateVisibility: update.visibility[ProfileField.birthDate]?.wire ?? aggregate.birthDateVisibility,
      locationVisibility: update.visibility[ProfileField.location]?.wire ?? aggregate.locationVisibility,
      phoneVisibility: update.visibility[ProfileField.phone]?.wire ?? aggregate.phoneVisibility,
      preferencesVisibility: update.visibility[ProfileField.preferences]?.wire ?? aggregate.preferencesVisibility,
    );
    return getProfile();
  }

  Future<UserProfile> uploadAvatar(Uint8List imageBytes, String contentType) async {
    final req = $user_pb.UploadAvatarRequest(
      userPublicId: userPublicId,
      imageData: imageBytes,
      contentType: contentType,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.UploadAvatarRequest, $user_pb.UploadAvatarResponse>(
      event: app_events.EventRegistry.userService_uploadAvatar,
      request: req,
    );
    return response.user.toDomain();
  }

  Future<UserProfile> deleteAvatar() async {
    final req = $user_pb.DeleteAvatarRequest(userPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.DeleteAvatarRequest, $user_pb.DeleteAvatarResponse>(
      event: app_events.EventRegistry.userService_deleteAvatar,
      request: req,
    );
    return response.user.toDomain();
  }

  Future<Relationship> relationship(String targetPublicId) async {
    final req = $user_pb.GetUserRelationshipRequest(
      viewerPublicId: userPublicId,
      targetPublicId: targetPublicId,
    );
    final (response, _) =
        await client.commandContext.call<$user_pb.GetUserRelationshipRequest, $user_pb.GetUserRelationshipResponse>(
      event: app_events.EventRegistry.userService_getUserRelationship,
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
      event: app_events.EventRegistry.userService_sendFriendRequest,
      request: req,
    );
  }

  Future<void> acceptFriendRequest(int requestId) async {
    final req = $user_pb.AcceptFriendRequestRequest(
      addresseePublicId: userPublicId,
      requestId: Int64(requestId),
    );
    await client.commandContext.call<$user_pb.AcceptFriendRequestRequest, $user_pb.AcceptFriendRequestResponse>(
      event: app_events.EventRegistry.userService_acceptFriendRequest,
      request: req,
    );
  }

  Future<void> declineFriendRequest(int requestId) async {
    final req = $user_pb.DeclineFriendRequestRequest(
      addresseePublicId: userPublicId,
      requestId: Int64(requestId),
    );
    await client.commandContext.call<$user_pb.DeclineFriendRequestRequest, $user_pb.DeclineFriendRequestResponse>(
      event: app_events.EventRegistry.userService_declineFriendRequest,
      request: req,
    );
  }

  Future<void> removeFriend(String targetPublicId) async {
    final req = $user_pb.RemoveFriendRequest(
      userPublicId: userPublicId,
      friendPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.RemoveFriendRequest, $user_pb.RemoveFriendResponse>(
      event: app_events.EventRegistry.userService_removeFriend,
      request: req,
    );
  }

  Future<void> block(String targetPublicId) async {
    final req = $user_pb.BlockUserRequest(
      blockerPublicId: userPublicId,
      blockedPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.BlockUserRequest, $user_pb.BlockUserResponse>(
      event: app_events.EventRegistry.userService_blockUser,
      request: req,
    );
  }

  Future<void> unblock(String targetPublicId) async {
    final req = $user_pb.UnblockUserRequest(
      blockerPublicId: userPublicId,
      blockedPublicId: targetPublicId,
    );
    await client.commandContext.call<$user_pb.UnblockUserRequest, $user_pb.UnblockUserResponse>(
      event: app_events.EventRegistry.userService_unblockUser,
      request: req,
    );
  }

  Future<List<FriendSummary>> getFriends() async {
    final req = $user_pb.GetFriendsRequest(userPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.GetFriendsRequest, $user_pb.GetFriendsResponse>(
      event: app_events.EventRegistry.userService_getFriends,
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
      event: app_events.EventRegistry.userService_searchUsers,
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
      event: app_events.EventRegistry.userService_listFriendRequests,
      request: req,
    );
    return [for (final r in response.requests) r.toFriendRequest()];
  }

  Future<List<UserSummary>> getBlockedUsers() async {
    final req = $user_pb.ListBlockedUsersRequest(blockerPublicId: userPublicId);
    final (response, _) =
        await client.commandContext.call<$user_pb.ListBlockedUsersRequest, $user_pb.ListBlockedUsersResponse>(
      event: app_events.EventRegistry.userService_listBlockedUsers,
      request: req,
    );
    return [for (final u in response.blockedUsers) u.toUserSummary()];
  }
}
