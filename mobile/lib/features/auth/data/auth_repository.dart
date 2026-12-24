import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'auth_models.dart';

/// Talks to the NestJS `/auth` endpoints and maps failures to [AuthException].
class AuthRepository {
  final ApiClient _api;

  AuthRepository(this._api);

  Future<AuthSession> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final res = await _api.post(
        '/auth/login',
        data: {'identifier': identifier, 'password': password},
      );
      return AuthSession.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<AuthSession> register(RegisterDraft draft) async {
    try {
      final res = await _api.post('/auth/register', data: draft.toJson());
      return AuthSession.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> resetPassword({
    required String identifier,
    required String newPassword,
  }) async {
    try {
      await _api.post(
        '/auth/reset-password',
        data: {'identifier': identifier, 'new_password': newPassword},
      );
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  AuthException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const AuthException(
        AuthFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 401:
        return AuthException(AuthFailureType.invalidCredentials, message);
      case 404:
        return AuthException(AuthFailureType.accountNotFound, message);
      case 409:
        return AuthException(AuthFailureType.conflict, message);
      case 400:
        return AuthException(AuthFailureType.validation, message);
      default:
        return AuthException(AuthFailureType.unknown, message);
    }
  }

  String _extractMessage(dynamic data) {
    if (data is Map) {
      final m = data['message'];
      if (m is String && m.isNotEmpty) return m;
      if (m is List && m.isNotEmpty) return m.join('\n');
      final err = data['error'];
      if (err is String && err.isNotEmpty) return err;
    }
    return 'Something went wrong. Please try again.';
  }
}
