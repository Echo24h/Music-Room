import 'package:flutter/foundation.dart';

/// The optional profile fields a user can fill in (sign-up today, a settings
/// page later). Null means "not provided".
///
/// Visibility is not here: the server's defaults (docs/data-model.md, the
/// user_profiles table) are the right starting point for a new account.
@immutable
class ProfileUpdate {
  final String? firstName;
  final String? lastName;
  final DateTime? birthDate;
  final String? city;

  /// ISO 3166-1 alpha-2, upper case.
  final String? countryCode;
  final String? phoneNumber;
  final String? bio;

  const ProfileUpdate({
    this.firstName,
    this.lastName,
    this.birthDate,
    this.city,
    this.countryCode,
    this.phoneNumber,
    this.bio,
  });

  /// Builds an update from raw form text: trims, and treats blank as absent.
  factory ProfileUpdate.fromForm({
    String firstName = '',
    String lastName = '',
    DateTime? birthDate,
    String city = '',
    String countryCode = '',
    String phoneNumber = '',
    String bio = '',
  }) {
    String? clean(String s) => s.trim().isEmpty ? null : s.trim();
    return ProfileUpdate(
      firstName: clean(firstName),
      lastName: clean(lastName),
      birthDate: birthDate,
      city: clean(city),
      countryCode: clean(countryCode)?.toUpperCase(),
      phoneNumber: clean(phoneNumber),
      bio: clean(bio),
    );
  }

  bool get isEmpty =>
      firstName == null &&
      lastName == null &&
      birthDate == null &&
      city == null &&
      countryCode == null &&
      phoneNumber == null &&
      bio == null;

  @override
  bool operator ==(Object other) =>
      other is ProfileUpdate &&
      other.firstName == firstName &&
      other.lastName == lastName &&
      other.birthDate == birthDate &&
      other.city == city &&
      other.countryCode == countryCode &&
      other.phoneNumber == phoneNumber &&
      other.bio == bio;

  @override
  int get hashCode =>
      Object.hash(firstName, lastName, birthDate, city, countryCode, phoneNumber, bio);
}
