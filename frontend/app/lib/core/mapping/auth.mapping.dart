import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pb.dart';

// AuthService is gRPC-only (no REST mapping on the gateway), so unlike the
// other models there is no OpenAPI/JSON mapper to keep in step with this one.

extension LoginResponseMapping on LoginResponse {
  AuthSession toDomain() => AuthSession(
        token: sessionToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtUnix.toInt() * 1000),
        user: AuthUser(
          publicId: userPublicId,
          displayName: displayName,
          email: email,
          emailVerified: emailVerified,
        ),
      );
}

extension OAuthLoginResponseMapping on OAuthLoginResponse {
  AuthSession toDomain() => AuthSession(
        token: sessionToken,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtUnix.toInt() * 1000),
        user: AuthUser(
          publicId: userPublicId,
          displayName: displayName,
          email: email,
          emailVerified: emailVerified,
        ),
      );
}
