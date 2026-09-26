import 'package:app/core/errors/app_error.dart';
import 'package:app/features/auth/auth_repository.dart';
import 'package:app/features/auth/data/session_repository.dart';
import 'package:app/features/auth/network/auth_interceptor.dart';
import 'package:app/core/models/auth/auth_user.dart';
import 'package:app/gen/music_room/v1/services/auth_service.pbgrpc.dart';
import 'package:fixnum/fixnum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grpc/grpc.dart';

/// A real gRPC server on a loopback port, so the interceptor and the source
/// are tested over the wire, metadata and status codes included.
class FakeAuthService extends AuthServiceBase {
  /// The `authorization` header each method received, by method name.
  final Map<String, String?> headers = {};

  /// Methods that answer UNAUTHENTICATED.
  final Set<String> rejecting = {};

  void _record(String method, ServiceCall call) {
    headers[method] = call.clientMetadata?['authorization'];
    if (rejecting.contains(method)) {
      throw const GrpcError.unauthenticated('invalid session token');
    }
  }

  @override
  Future<RegisterResponse> register(ServiceCall call, RegisterRequest request) async {
    _record('register', call);
    if (request.email == 'taken@example.test') {
      throw const GrpcError.alreadyExists('email already taken');
    }
    return RegisterResponse(userPublicId: 'u-1', email: request.email);
  }

  @override
  Future<LoginResponse> login(ServiceCall call, LoginRequest request) async {
    _record('login', call);
    if (request.password != 'password1234') {
      throw const GrpcError.unauthenticated('invalid credentials');
    }
    return LoginResponse(
      sessionToken: 'fresh-token',
      expiresAtUnix: Int64(2000000000),
      userPublicId: 'u-1',
      displayName: 'neo',
      email: request.email,
      emailVerified: false,
    );
  }

  @override
  Future<LogoutResponse> logout(ServiceCall call, LogoutRequest request) async {
    _record('logout', call);
    return LogoutResponse();
  }

  @override
  Future<RequestEmailVerificationResponse> requestEmailVerification(
    ServiceCall call,
    RequestEmailVerificationRequest request,
  ) async {
    _record('requestEmailVerification', call);
    return RequestEmailVerificationResponse();
  }

  @override
  Future<VerifyEmailResponse> verifyEmail(ServiceCall call, VerifyEmailRequest request) async {
    _record('verifyEmail', call);
    if (request.code != '123456') {
      throw const GrpcError.invalidArgument('invalid code');
    }
    return VerifyEmailResponse();
  }

  @override
  Future<OAuthLoginResponse> oAuthLogin(ServiceCall call, OAuthLoginRequest request) async {
    throw const GrpcError.unimplemented();
  }
}

/// Native gRPC implementation of [AuthApi].
class AuthGrpcSource implements AuthApi {
  @override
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

void main() {
  late Server server;
  late FakeAuthService service;
  late ClientChannel channel;
  late SessionCredentials credentials;
  late AuthServiceClient client;
  late AuthGrpcSource source;

  setUp(() async {
    service = FakeAuthService();
    server = Server.create(services: [service]);
    await server.serve(address: 'localhost', port: 0);
    channel = ClientChannel(
      'localhost',
      port: server.port!,
      options: const ChannelOptions(credentials: ChannelCredentials.insecure()),
    );
    credentials = SessionCredentials();
    client = AuthServiceClient(
      channel,
      interceptors: [AuthInterceptor(credentials)],
    );
    source = AuthGrpcSource(client);
  });

  tearDown(() async {
    await channel.shutdown();
    await server.shutdown();
  });

  group('AuthInterceptor', () {
    test('attaches the bearer token to authenticated calls', () async {
      credentials.set('abc');

      await client.requestEmailVerification(RequestEmailVerificationRequest());

      expect(service.headers['requestEmailVerification'], 'Bearer abc');
    });

    test('sends no header when signed out', () async {
      await client.requestEmailVerification(RequestEmailVerificationRequest());

      expect(service.headers['requestEmailVerification'], isNull);
    });

    test('never sends the token on the calls that create a session', () async {
      credentials.set('abc');
      await client.login(LoginRequest(email: 'neo@example.test', password: 'password1234'));
      await client.register(
        RegisterRequest(email: 'neo@example.test', password: 'password1234', displayName: 'neo'),
      );

      expect(service.headers['login'], isNull);
      expect(service.headers['register'], isNull);
    });

    test('reports an UNAUTHENTICATED answer on an authenticated call', () async {
      credentials.set('abc');
      String? rejected;
      credentials.onRejected = (token) => rejected = token;
      service.rejecting.add('logout');

      await expectLater(
        source.logout(),
        throwsA(isA<UnauthorizedError>()),
      );
      await pumpEventQueue();

      expect(rejected, 'abc');
    });

    test('does not report a wrong password as a dead session', () async {
      credentials.set('abc');
      var reported = false;
      credentials.onRejected = (_) => reported = true;

      await expectLater(
        source.login(email: 'neo@example.test', password: 'wrong'),
        throwsA(isA<UnauthorizedError>()),
      );
      await pumpEventQueue();

      expect(reported, isFalse);
    });

    test('ignores a rejection of a token that has since been replaced', () async {
      credentials.set('old');
      var reported = false;
      credentials.onRejected = (_) => reported = true;
      service.rejecting.add('logout');

      final call = source.logout();
      credentials.set('new'); // logged in again while the old call was in flight
      await expectLater(call, throwsA(isA<UnauthorizedError>()));
      await pumpEventQueue();

      expect(reported, isFalse);
    });
  });

  group('AuthGrpcSource', () {
    test('login maps the response to a session', () async {
      final session = await source.login(
        email: 'neo@example.test',
        password: 'password1234',
      );

      expect(session.token, 'fresh-token');
      expect(session.expiresAt, DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000));
      expect(session.user.displayName, 'neo');
      expect(session.user.emailVerified, isFalse);
    });

    test('maps server errors to typed AppErrors', () async {
      await expectLater(
        source.register(
          email: 'taken@example.test',
          password: 'password1234',
          displayName: 'x',
        ),
        throwsA(isA<ConflictError>()),
      );
      await expectLater(
        source.verifyEmail('000000'),
        throwsA(isA<InvalidInputError>()),
      );
    });
  });
}
