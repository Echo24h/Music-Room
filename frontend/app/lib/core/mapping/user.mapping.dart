import 'package:app/core/models/user/user_profile.dart';
import 'package:app/core/models/user/user_summary.dart';
import 'package:app/core/models/user/friend_summary.dart';
import 'package:app/core/models/user/friend_request.dart';
import 'package:app/core/models/user/relationship.dart';
import 'package:app/core/models/user/profile_update.dart';
import 'package:app/gen/music_room/v1/dto/user.pb.dart' as $user_pb;
import 'package:app/gen/music_room/v1/services/user_service.pb.dart' as $svc_pb;

extension ProfileUpdateMapper on ProfileUpdate {
  $svc_pb.UpdateUserProfileRequest toRequest(String userPublicId) {
    String formatDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    return $svc_pb.UpdateUserProfileRequest(
      userPublicId: userPublicId,
      firstName: firstName ?? (clearsBlanks ? '' : null),
      lastName: lastName ?? (clearsBlanks ? '' : null),
      bio: bio ?? (clearsBlanks ? '' : null),
      birthDate: birthDate != null ? formatDate(birthDate!) : (clearsBlanks ? '' : null),
      city: city ?? (clearsBlanks ? '' : null),
      countryCode: countryCode ?? (clearsBlanks ? '' : null),
      phoneNumber: phoneNumber ?? (clearsBlanks ? '' : null),
      firstNameVisibility: visibility[ProfileField.firstName]?.wire,
      lastNameVisibility: visibility[ProfileField.lastName]?.wire,
      bioVisibility: visibility[ProfileField.bio]?.wire,
      birthDateVisibility: visibility[ProfileField.birthDate]?.wire,
      locationVisibility: visibility[ProfileField.location]?.wire,
      phoneVisibility: visibility[ProfileField.phone]?.wire,
      preferencesVisibility: visibility[ProfileField.preferences]?.wire,
    );
  }
}

extension UserDTOMapper on $user_pb.UserDTO {
  UserProfile toUserProfile({String? avatarBaseUrl}) {
    final vis = <ProfileField, ProfileVisibility>{
      ProfileField.firstName: ProfileVisibility.fromWire(firstNameVisibility) ?? ProfileField.firstName.defaultVisibility,
      ProfileField.lastName: ProfileVisibility.fromWire(lastNameVisibility) ?? ProfileField.lastName.defaultVisibility,
      ProfileField.bio: ProfileVisibility.fromWire(bioVisibility) ?? ProfileField.bio.defaultVisibility,
      ProfileField.birthDate: ProfileVisibility.fromWire(birthDateVisibility) ?? ProfileField.birthDate.defaultVisibility,
      ProfileField.location: ProfileVisibility.fromWire(locationVisibility) ?? ProfileField.location.defaultVisibility,
      ProfileField.phone: ProfileVisibility.fromWire(phoneVisibility) ?? ProfileField.phone.defaultVisibility,
      ProfileField.preferences: ProfileVisibility.fromWire(preferencesVisibility) ?? ProfileField.preferences.defaultVisibility,
    };
    return UserProfile(
      publicId: publicId,
      displayName: displayName,
      avatarUrl: avatarStorageKey.isNotEmpty ? avatarStorageKey : null,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      bio: bio.isNotEmpty ? bio : null,
      birthDate: birthDate.isNotEmpty ? DateTime.tryParse(birthDate) : null,
      city: city.isNotEmpty ? city : null,
      countryCode: countryCode.isNotEmpty ? countryCode : null,
      phoneNumber: phoneNumber.isNotEmpty ? phoneNumber : null,
      visibility: vis,
    );
  }

  UserProfile toDomain() => toUserProfile();
}

extension GetUserResponseMapper on $svc_pb.GetUserResponse {
  UserProfile toUserProfile() => user.toUserProfile();
  UserProfile toDomain() => user.toUserProfile();
}

extension UserSummaryDTOMapper on $user_pb.UserSummaryDTO {
  UserSummary toUserSummary() => UserSummary(
    publicId: publicId,
    displayName: displayName,
    avatarUrl: avatarStorageKey.isNotEmpty ? avatarStorageKey : null,
  );
}

extension FriendDTOMapper on $user_pb.FriendDTO {
  FriendSummary toFriendSummary() => FriendSummary(
    publicId: publicId,
    displayName: displayName,
    avatarUrl: avatarStorageKey.isNotEmpty ? avatarStorageKey : null,
  );
}

extension FriendRequestDTOMapper on $user_pb.FriendRequestDTO {
  FriendRequest toFriendRequest({bool incoming = true}) => FriendRequest(
    id: id.toInt(),
    user: hasOtherUser()
        ? otherUser.toUserSummary()
        : const UserSummary(publicId: '', displayName: ''),
    incoming: incoming,
  );
}

extension BlockedUserDTOMapper on $user_pb.BlockedUserDTO {
  UserSummary toUserSummary() => UserSummary(
    publicId: publicId,
    displayName: displayName,
    avatarUrl: null,
  );
}

extension GetUserRelationshipResponseMapper on $svc_pb.GetUserRelationshipResponse {
  Relationship toRelationship() {
    final st = switch (status.toLowerCase()) {
      'self' => FriendStatus.self,
      'friends' => FriendStatus.friends,
      'request_sent' => FriendStatus.requestSent,
      'request_received' => FriendStatus.requestReceived,
      _ => FriendStatus.none,
    };
    return Relationship(
      status: st,
      incomingRequestId: incomingRequestId > 0 ? incomingRequestId.toInt() : null,
      blockedByMe: blocked,
      displayName: displayName.isNotEmpty ? displayName : null,
    );
  }
}
