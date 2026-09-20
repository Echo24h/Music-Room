
import 'package:app/core/mapping/auth.mapping.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/core/network/app_network.dart';
import 'package:app/core/sources/grpc_source.dart';
import 'package:app/features/auth/data/commands/auth_grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';

/// What the auth feature needs from the server. An interface so the store and
/// repository can be tested without a channel.
abstract interface class AuthApi {
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  });
  Future<AuthSession> login({required String email, required String password});
  Future<void> logout();
  Future<void> requestEmailVerification();
  Future<void> verifyEmail(String code);
}

/// Native gRPC implementation of [AuthApi].
///
/// Native only: AuthService has no REST mapping on the gateway, so there is
/// no web half to swap in by conditional import yet.
///
/// The session token is not passed here. The client is built with the
/// network's interceptors, which attach whatever token [SessionCredentials]
/// holds (core/network/auth/auth_interceptor.dart).
class AuthGrpcSource extends GrpcSource<AuthSession, AuthServiceClient> implements AuthApi {
  @override
  final AuthServiceClient client;

  AuthGrpcSource(super.channel, super.interceptors)
      : client = AuthServiceClient(channel, interceptors: interceptors);

  static AuthGrpcSource from(AppNetwork appNetwork) =>
      GrpcSource.create(appNetwork, AuthGrpcSource.new);

  @override
  Future<void> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await RegisterCommand(
      RegisterRequest(email: email, password: password, displayName: displayName),
    )(client);
  }

  @override
  Future<AuthSession> login({required String email, required String password}) async {
    final response = await LoginCommand(LoginRequest(email: email, password: password))(client);
    return response.toDomain();
  }

  @override
  Future<void> logout() async {
    await LogoutCommand(LogoutRequest())(client);
  }

  @override
  Future<void> requestEmailVerification() async {
    await RequestEmailVerificationCommand(RequestEmailVerificationRequest())(client);
  }

  @override
  Future<void> verifyEmail(String code) async {
    await VerifyEmailCommand(VerifyEmailRequest(code: code))(client);
  }
}
