import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_repository.dart';

class _StubApi extends ApiClient {
  String? lastMethod;
  String? lastPath;
  dynamic lastData;
  dynamic nextData;
  DioException? nextError;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastMethod = 'GET';
    lastPath = path;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    lastMethod = 'PATCH';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> delete(String path, {dynamic data}) async {
    lastMethod = 'DELETE';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: {'deleted': true});
  }
}

void main() {
  group('QA Repo — CustomerProfileRepository contracts', () {
    test('fetchProfile parses Map and returns default profile on non-Map response', () async {
      final api = _StubApi()..nextData = {'full_name': 'Dilani', 'wow_points': 750};
      final repo = CustomerProfileRepository(api);

      final loaded = await repo.fetchProfile();
      expect(api.lastPath, '/users/profile');
      expect(loaded.name, 'Dilani');
      expect(loaded.tier, 'Gold Member');

      api.nextData = null;
      final fallback = await repo.fetchProfile();
      expect(fallback.location, 'Pambahinna, Belihuloya');
    });

    test('updateProfile aligns payload with UpdateProfileDto and strips invalid gender', () async {
      final api = _StubApi()..nextData = {'full_name': 'Dilani Perera', 'gender': 'FEMALE'};
      final repo = CustomerProfileRepository(api);

      await repo.updateProfile(
        name: '  Dilani Perera  ',
        phone: '+94771234567',
        email: 'dilani@gmail.com',
        location: '  Ratnapura  ',
        gender: ' female ',
      );
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/users/profile');
      expect(api.lastData, {
        'full_name': 'Dilani Perera',
        'city_location': 'Ratnapura',
        'gender': 'FEMALE',
      });

      api.nextData = null;
      final fallback = await repo.updateProfile(
        name: 'Kasun',
        phone: '+94770001111',
        email: 'kasun@gmail.com',
        gender: 'OTHER',
      );
      expect((api.lastData as Map).containsKey('gender'), isFalse);
      expect(fallback.name, 'Kasun');
    });

    test('deleteAccount and changePassword send expected paths and bodies', () async {
      final api = _StubApi();
      final repo = CustomerProfileRepository(api);

      await repo.deleteAccount(password: 'Wow@12345');
      expect(api.lastMethod, 'DELETE');
      expect(api.lastPath, '/users/profile');
      expect(api.lastData, {'password': 'Wow@12345'});

      await repo.changePassword(currentPassword: 'Old@1234', newPassword: 'New@5678');
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/users/change-password');
      expect(api.lastData, {
        'current_password': 'Old@1234',
        'new_password': 'New@5678',
      });
    });

    test('wraps DioException messages into CustomerProfileException', () async {
      final api = _StubApi()
        ..nextError = DioException(
          requestOptions: RequestOptions(path: '/users/profile'),
          response: Response(
            requestOptions: RequestOptions(path: '/users/profile'),
            statusCode: 401,
            data: {'message': 'Wrong password'},
          ),
        );
      final repo = CustomerProfileRepository(api);

      await expectLater(
        () => repo.deleteAccount(password: 'wrong'),
        throwsA(isA<CustomerProfileException>().having((e) => e.message, 'm', 'Wrong password')),
      );
    });
  });
}
