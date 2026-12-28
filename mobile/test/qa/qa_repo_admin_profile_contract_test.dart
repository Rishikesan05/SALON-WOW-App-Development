import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_repository.dart';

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
}

void main() {
  final settingsMap = {
    'salon_id': 'sal-1',
    'name': 'Salon WOW',
    'phone': '+94771234567',
    'address': 'Pambahinna',
    'city': 'Belihuloya',
    'opens_at': '09:00',
    'closes_at': '19:00',
  };

  group('QA Repo — AdminProfileRepository contracts', () {
    test('fetchSalonSettings unwraps raw and data-enveloped responses', () async {
      final api = _StubApi()..nextData = settingsMap;
      final repo = AdminProfileRepository(api);

      final direct = await repo.fetchSalonSettings();
      expect(api.lastPath, '/salon/settings');
      expect(direct.name, 'Salon WOW');

      api.nextData = {'data': settingsMap};
      final wrapped = await repo.fetchSalonSettings();
      expect(wrapped.salonId, 'sal-1');
    });

    test('updateSalonSettings, updateAdminProfile, and changePassword hit exact routes', () async {
      final api = _StubApi()..nextData = settingsMap;
      final repo = AdminProfileRepository(api);

      final model = SalonSettingsModel.fromJson(settingsMap);
      await repo.updateSalonSettings(model);
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/salon/settings');
      expect(api.lastData, model.toUpdateJson());

      await repo.updateAdminProfile(fullName: '  Owner Admin  ', cityLocation: '  ');
      expect(api.lastPath, '/users/profile');
      expect(api.lastData, {'full_name': 'Owner Admin'});

      await repo.changePassword(currentPassword: 'Old@1', newPassword: 'New@2');
      expect(api.lastPath, '/users/change-password');
      expect(api.lastData, {'current_password': 'Old@1', 'new_password': 'New@2'});
    });

    test('throws AdminProfileException on invalid response or DioException', () async {
      final api = _StubApi()..nextData = const [];
      final repo = AdminProfileRepository(api);

      await expectLater(
        () => repo.fetchSalonSettings(),
        throwsA(isA<AdminProfileException>()),
      );

      api.nextError = DioException(
        requestOptions: RequestOptions(path: '/salon/settings'),
        response: Response(
          requestOptions: RequestOptions(path: '/salon/settings'),
          statusCode: 500,
          data: {'message': 'Settings update failed'},
        ),
      );
      await expectLater(
        () => repo.updateSalonSettings(SalonSettingsModel.fromJson(settingsMap)),
        throwsA(isA<AdminProfileException>().having((e) => e.message, 'm', 'Settings update failed')),
      );
    });
  });
}
