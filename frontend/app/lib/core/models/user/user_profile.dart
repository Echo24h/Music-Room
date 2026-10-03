import 'package:flutter/foundation.dart';

/// Who may see one profile field (`visibility_scope` in the DB, a string on
/// the wire). [wire] is the exact value UserService sends and accepts.
enum ProfileVisibility {
  public('public', 'Everyone'),
  friends('friends', 'Friends'),
  private('private', 'Only me');

  final String wire;
  final String label;

  const ProfileVisibility(this.wire, this.label);

  /// Null for '' and for anything this build does not know, so the caller
  /// picks the fallback instead of an unknown scope being silently widened.
  static ProfileVisibility? fromWire(String value) {
    for (final v in values) {
      if (v.wire == value) {
        return v;
      }
    }
    return null;
  }
}

/// The profile fields that carry their own visibility, one per
/// `user_profiles.*_visibility` column. [location] covers city and country
/// together, [preferences] the music preferences.
enum ProfileField {
  firstName('First name'),
  lastName('Last name'),
  bio('Bio'),
  birthDate('Birth date'),
  location('Location'),
  phone('Phone'),
  preferences('Music preferences');

  final String label;

  const ProfileField(this.label);

  /// The server's defaults for an account that never saved its profile
  /// (db/query/profiles.sql, UpsertUserProfile), used when a response leaves
  /// a scope empty.
  ProfileVisibility get defaultVisibility => switch (this) {
        ProfileField.bio || ProfileField.preferences => ProfileVisibility.public,
        ProfileField.birthDate || ProfileField.phone => ProfileVisibility.private,
        _ => ProfileVisibility.friends,
      };
}

/// A user's profile as the server returned it to the current viewer.
///
/// For someone else's profile, a field hidden from the viewer comes back
/// empty and is null here: "not filled in" and "not yours to see" look the
/// same, on purpose (UserService.GetUser).
@immutable
class UserProfile {
  final String publicId;
  final String displayName;

  /// Absolute URL of the square thumbnail, or null if there is no avatar.
  final String? avatarUrl;

  final String? firstName;
  final String? lastName;
  final String? bio;
  final DateTime? birthDate;
  final String? city;

  /// ISO 3166-1 alpha-2, upper case.
  final String? countryCode;
  final String? phoneNumber;

  /// Always holds every [ProfileField].
  final Map<ProfileField, ProfileVisibility> visibility;

  const UserProfile({
    required this.publicId,
    required this.displayName,
    required this.visibility,
    this.avatarUrl,
    this.firstName,
    this.lastName,
    this.bio,
    this.birthDate,
    this.city,
    this.countryCode,
    this.phoneNumber,
  });

  ProfileVisibility visibilityOf(ProfileField field) =>
      visibility[field] ?? field.defaultVisibility;

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.publicId == publicId &&
      other.displayName == displayName &&
      other.avatarUrl == avatarUrl &&
      other.firstName == firstName &&
      other.lastName == lastName &&
      other.bio == bio &&
      other.birthDate == birthDate &&
      other.city == city &&
      other.countryCode == countryCode &&
      other.phoneNumber == phoneNumber &&
      mapEquals(other.visibility, visibility);

  @override
  int get hashCode => Object.hash(
        publicId,
        displayName,
        avatarUrl,
        firstName,
        lastName,
        bio,
        birthDate,
        city,
        countryCode,
        phoneNumber,
        Object.hashAllUnordered(visibility.entries.map((e) => Object.hash(e.key, e.value))),
      );
}
