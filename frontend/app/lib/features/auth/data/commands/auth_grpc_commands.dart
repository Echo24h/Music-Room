import 'package:app/core/commands/categories/grpc_commands.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';

// One command per AuthService RPC. RpcCallCommand.call maps GrpcError to
// AppError, so nothing above the source sees a raw gRPC error.

class RegisterCommand extends RpcCallCommand<RegisterRequest, RegisterResponse, AuthServiceClient> {
  const RegisterCommand(super.request);

  @override
  Future<RegisterResponse> execute(AuthServiceClient client, RegisterRequest request) =>
      client.register(request);
}

class LoginCommand extends RpcCallCommand<LoginRequest, LoginResponse, AuthServiceClient> {
  const LoginCommand(super.request);

  @override
  Future<LoginResponse> execute(AuthServiceClient client, LoginRequest request) =>
      client.login(request);
}

class LogoutCommand extends RpcCallCommand<LogoutRequest, LogoutResponse, AuthServiceClient> {
  const LogoutCommand(super.request);

  @override
  Future<LogoutResponse> execute(AuthServiceClient client, LogoutRequest request) =>
      client.logout(request);
}

class RequestEmailVerificationCommand extends RpcCallCommand<RequestEmailVerificationRequest,
    RequestEmailVerificationResponse, AuthServiceClient> {
  const RequestEmailVerificationCommand(super.request);

  @override
  Future<RequestEmailVerificationResponse> execute(
    AuthServiceClient client,
    RequestEmailVerificationRequest request,
  ) =>
      client.requestEmailVerification(request);
}

class VerifyEmailCommand
    extends RpcCallCommand<VerifyEmailRequest, VerifyEmailResponse, AuthServiceClient> {
  const VerifyEmailCommand(super.request);

  @override
  Future<VerifyEmailResponse> execute(AuthServiceClient client, VerifyEmailRequest request) =>
      client.verifyEmail(request);
}
