import 'package:app/core/errors/app_error.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';
import 'package:grpc/grpc.dart';

/// Native gRPC implementation of [AuthApi].
class AuthGrpcSource implements AuthApi {
  final AuthServiceClient client;

  AuthGrpcSource(this.client);

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on GrpcError catch (e) {
      switch (e.code) {
        case StatusCode.alreadyExists:
          throw ConflictError(e.message ?? 'Conflict');
        case StatusCode.invalidArgument:
          throw InvalidInputError(e.message ?? 'Invalid argument');
        case StatusCode.unauthenticated:
          throw UnauthorizedError(e.message ?? 'Unauthorized');
        default:
          throw UnknownError(e.message ?? 'Unknown error');
      }
    }
  }

  @override
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await _guard(
      () => client.register(
        RegisterRequest(
          email: email,
          password: password,
          displayName: displayName,
        ),
      ),
    );
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () => client.login(
        LoginRequest(
          email: email,
          password: password,
        ),
      ),
    );
    return response.toDomain();
  }

  @override
  Future<void> logout() async {
    await _guard(() => client.logout(LogoutRequest()));
  }

  @override
  Future<void> requestEmailVerification() async {
    await _guard(
      () => client.requestEmailVerification(RequestEmailVerificationRequest()),
    );
  }

  @override
  Future<void> verifyEmail(String code) async {
    await _guard(
      () => client.verifyEmail(VerifyEmailRequest(code: code)),
    );
  }
}
