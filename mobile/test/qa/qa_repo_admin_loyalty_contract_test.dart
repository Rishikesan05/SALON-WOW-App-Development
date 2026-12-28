import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_repository.dart';

class _StubApi extends ApiClient {
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;
  dynamic nextData;
  DioException? nextError;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastPath = path;
    lastQuery = queryParams;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }
}

void main() {
  final customer = {
    'user_id': 'u-1',
    'full_name': 'Kasun Silva',
    'email': 'kasun@gmail.com',
    'phone': '+94771234567',
    'loyalty_points': 650,
    'loyalty_tier': 'GOLD',
  };

  group('QA Repo — AdminLoyaltyRepository contracts', () {
    test('extracts customer lists across array, data, items, and nested data.items', () async {
      final api = _StubApi();
      final repo = AdminLoyaltyRepository(api);

      for (final shape in [
        [customer],
        {'data': [customer]},
        {'items': [customer]},
        {'data': {'items': [customer]}},
      ]) {
        api.nextData = shape;
        final list = await repo.fetchCustomers(query: const AdminLoyaltyQuery(search: 'kasun'));
        expect(api.lastPath, '/users');
        expect(api.lastQuery, {'search': 'kasun'});
        expect(list.single.userId, 'u-1');
      }
    });

    test('adjustLoyaltyPoints posts delta and optional trimmed reason, unwrapping data envelope', () async {
      final api = _StubApi()..nextData = {'data': customer};
      final repo = AdminLoyaltyRepository(api);

      final updated = await repo.adjustLoyaltyPoints(
        userId: 'u-1',
        pointsDelta: 150,
        reason: '  Birthday bonus  ',
      );
      expect(api.lastPath, '/users/u-1/loyalty');
      expect(api.lastData, {'points_delta': 150, 'reason': 'Birthday bonus'});
      expect(updated.loyaltyPoints, 650);

      await repo.adjustLoyaltyPoints(userId: 'u-1', pointsDelta: -50, reason: '  ');
      expect((api.lastData as Map).containsKey('reason'), isFalse);
    });

    test('throws AdminLoyaltyException on unexpected map shape or DioException', () async {
      final api = _StubApi()..nextData = 'bad-response';
      final repo = AdminLoyaltyRepository(api);

      await expectLater(
        () => repo.adjustLoyaltyPoints(userId: 'u-1', pointsDelta: 10),
        throwsA(isA<AdminLoyaltyException>()),
      );

      api.nextError = DioException(
        requestOptions: RequestOptions(path: '/users'),
        response: Response(
          requestOptions: RequestOptions(path: '/users'),
          statusCode: 403,
          data: {'message': ['Admin role required']},
        ),
      );
      await expectLater(
        () => repo.fetchCustomers(query: const AdminLoyaltyQuery()),
        throwsA(isA<AdminLoyaltyException>().having((e) => e.message, 'm', 'Admin role required')),
      );
    });
  });
}
