import 'package:app/core/errors/app_error.dart';
import 'package:app/core/models/user/relationship.dart';
import 'package:app/core/models/user/user_profile.dart';
import 'package:app/features/user/data/user_source.dart';

/// [SocialApi] as a small state machine that behaves like the server: each
/// action moves [current] the way the real one would, and a block refuses the
/// profile.
class FakeSocialApi implements SocialApi {
  UserProfile profile = person();
  Relationship current = const Relationship(status: FriendStatus.none);

  /// Thrown by [viewProfile] when no block explains it (deleted account, or
  /// blocked by them).
  AppError? profileFailure;

  /// Thrown by the next action instead of doing it.
  AppError? actionFailure;

  /// The actions called, in order.
  final calls = <String>[];

  @override
  Future<UserProfile> viewProfile(String viewerPublicId, String targetPublicId) async {
    if (current.blockedByMe) {
      throw const NotFoundError('user not found');
    }
    if (profileFailure case final failure?) {
      throw failure;
    }
    return profile;
  }

  @override
  Future<Relationship> relationship(String viewerPublicId, String targetPublicId) async => current;

  Future<void> _act(String name, Relationship next) async {
    calls.add(name);
    if (actionFailure case final failure?) {
      actionFailure = null;
      throw failure;
    }
    current = next;
  }

  @override
  Future<void> sendFriendRequest(String viewerPublicId, String targetPublicId) =>
      _act('send', const Relationship(status: FriendStatus.requestSent));

  @override
  Future<void> acceptFriendRequest(String viewerPublicId, int requestId) =>
      _act('accept $requestId', const Relationship(status: FriendStatus.friends));

  @override
  Future<void> declineFriendRequest(String viewerPublicId, int requestId) =>
      _act('decline $requestId', const Relationship(status: FriendStatus.none));

  @override
  Future<void> removeFriend(String viewerPublicId, String targetPublicId) =>
      _act('remove', const Relationship(status: FriendStatus.none));

  @override
  Future<void> block(String viewerPublicId, String targetPublicId) => _act(
        'block',
        Relationship(
          status: FriendStatus.none,
          blockedByMe: true,
          displayName: profile.displayName,
        ),
      );

  @override
  Future<void> unblock(String viewerPublicId, String targetPublicId) =>
      _act('unblock', const Relationship(status: FriendStatus.none));
}

UserProfile person({
  String publicId = 'u-2',
  String displayName = 'Trinity',
  String? bio,
  String? city,
  Map<ProfileField, ProfileVisibility> visibility = const {},
}) =>
    UserProfile(
      publicId: publicId,
      displayName: displayName,
      bio: bio,
      city: city,
      visibility: {
        for (final field in ProfileField.values)
          field: visibility[field] ?? field.defaultVisibility,
      },
    );
