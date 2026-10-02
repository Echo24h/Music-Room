import 'package:app/core/models/user/profile_update.dart';
import 'package:app/gen/music_room/v1/services/user_service.pb.dart';

// Domain -> request, the opposite direction from the other mapping files.
// gRPC only for now: the OpenAPI client is not used for writes yet.

extension ProfileUpdateMapping on ProfileUpdate {
  /// UpdateUserProfile is a partial update where '' means "leave unchanged",
  /// so an absent field maps to ''. `user_id` is left unset: the interceptor
  /// resolves [userPublicId] and stamps it.
  UpdateUserProfileRequest toRequest(String userPublicId) => UpdateUserProfileRequest(
        userPublicId: userPublicId,
        firstName: firstName ?? '',
        lastName: lastName ?? '',
        birthDate: birthDate == null ? '' : _isoDate(birthDate!),
        city: city ?? '',
        countryCode: countryCode ?? '',
        phoneNumber: phoneNumber ?? '',
        bio: bio ?? '',
      );
}

/// YYYY-MM-DD, as the server parses birth_date. Not DateTime.toIso8601String:
/// that adds a time part.
String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
