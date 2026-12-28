import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/auth/data/auth_repository.dart';

class _StubAuthApiClient extends ApiClient {
  String? lastPath;
  dynamic lastData;
  dynamic nextResponse;
  DioException? nextError;

  @override
  Future<Response> post(String path, {dynamic data}) async {
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: nextResponse,
    );
  }
}

DioException _httpError(String path, int? statusCode, dynamic body) {
  return DioException(
    requestOptions: RequestOptions(path: path),
    response: statusCode == null
        ? null
        : Response(
            requestOptions: RequestOptions(path: path),
            statusCode: statusCode,
            data: body,
          ),
  );
}

void main() {
  final sampleSessionJson = {
    'access_token': 'jwt.access',
    'refresh_token': 'jwt.refresh',
    'user': {
      'user_id': 'u-42',
      'full_name': 'Rishikesan Kumar',
      'phone': '+94771234567',
      'email': 'rishikesan.wow@gmail.com',
      'role': 'CUSTOMER',
      'ai_credits': 2,
      'loyalty_points': 1250,
      'loyalty_tier': 'GOLD',
    },
  };

  group('QA Deep — AuthRepository request contracts', () {
    test('login posts identifier and password to /auth/login and parses AuthSession', () async {
      final api = _StubAuthApiClient()..nextResponse = sampleSessionJson;
      final repo = AuthRepository(api);

      final session = await repo.login(
        identifier: 'rishikesan.wow@gmail.com',
        password: 'Wow@12345',
      );
      expect(api.lastPath, '/auth/login');
      expect(api.lastData, {
        'identifier': 'rishikesan.wow@gmail.com',
        'password': 'Wow@12345',
      });
      expect(session.accessToken, 'jwt.access');
      expect(session.user.userId, 'u-42');
      expect(session.user.loyaltyTier, 'GOLD');
    });

    test('register posts RegisterDraft JSON to /auth/register', () async {
      final api = _StubAuthApiClient()..nextResponse = sampleSessionJson;
      final repo = AuthRepository(api);

      const draft = RegisterDraft(
        fullName: 'Dilani Perera',
        phone: '+94771112222',
        email: 'dilani@gmail.com',
        gender: Gender.female,
        city: 'Belihuloya',
        password: 'Wow@12345',
      );
      final session = await repo.register(draft);
      expect(api.lastPath, '/auth/register');
      expect(api.lastData, draft.toJson());
      expect(session.refreshToken, 'jwt.refresh');
    });

    test('resetPassword posts identifier and new_password to /auth/reset-password', () async {
      final api = _StubAuthApiClient()..nextResponse = {'success': true};
      final repo = AuthRepository(api);

      await repo.resetPassword(
        identifier: '+94771234567',
        newPassword: 'NewPassword1!',
      );
      expect(api.lastPath, '/auth/reset-password');
      expect(api.lastData, {
        'identifier': '+94771234567',
        'new_password': 'NewPassword1!',
      });
    });
  });

  group('QA Deep — AuthRepository HTTP error mapping matrix', () {
    final cases = <({int? code, AuthFailureType expected, dynamic body, String contains})>[
      (
        code: null,
        expected: AuthFailureType.network,
        body: null,
        contains: "Can't reach the server",
      ),
      (
        code: 400,
        expected: AuthFailureType.validation,
        body: {'message': ['Phone invalid', 'Email must be gmail']},
        contains: 'Phone invalid\nEmail must be gmail',
      ),
      (
        code: 401,
        expected: AuthFailureType.invalidCredentials,
        body: {'message': 'Invalid credentials'},
        contains: 'Invalid credentials',
      ),
      (
        code: 404,
        expected: AuthFailureType.accountNotFound,
        body: {'message': 'Account not found'},
        contains: 'Account not found',
      ),
      (
        code: 409,
        expected: AuthFailureType.conflict,
        body: {'message': 'Email already exists'},
        contains: 'Email already exists',
      ),
      (
        code: 500,
        expected: AuthFailureType.unknown,
        body: {'error': 'Internal Server Error'},
        contains: 'Internal Server Error',
      ),
      (
        code: 503,
        expected: AuthFailureType.unknown,
        body: 'plain-text-error',
        contains: 'Something went wrong',
      ),
    ];

    for (final c in cases) {
      test('maps HTTP ${c.code ?? "offline"} to ${c.expected.name}', () async {
        final api = _StubAuthApiClient()
          ..nextError = _httpError('/auth/login', c.code, c.body);
        final repo = AuthRepository(api);

        await expectLater(
          () => repo.login(identifier: 'a@gmail.com', password: 'Password1!'),
          throwsA(
            isA<AuthException>()
                .having((e) => e.type, 'type', c.expected)
                .having((e) => e.message, 'message', contains(c.contains)),
          ),
        );
      });
    }
  });
}
