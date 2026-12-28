import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/services/data/services_repository.dart';

class _StubApi extends ApiClient {
  String? lastMethod;
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;
  dynamic nextData;
  DioException? nextError;

  Response _ok(String path) => Response(
        requestOptions: RequestOptions(path: path),
        statusCode: 200,
        data: nextData,
      );

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastMethod = 'GET';
    lastPath = path;
    lastQuery = queryParams;
    if (nextError != null) throw nextError!;
    return _ok(path);
  }

  @override
  Future<Response> post(String path, {dynamic data}) async {
    lastMethod = 'POST';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return _ok(path);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    lastMethod = 'PATCH';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return _ok(path);
  }

  @override
  Future<Response> delete(String path, {dynamic data}) async {
    lastMethod = 'DELETE';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return _ok(path);
  }
}

DioException _dioErr(String path, int? code, dynamic data) => DioException(
      requestOptions: RequestOptions(path: path),
      response: code == null
          ? null
          : Response(
              requestOptions: RequestOptions(path: path),
              statusCode: code,
              data: data,
            ),
    );

Map<String, dynamic> _svcJson({String id = 'svc-1'}) => {
      'service_id': id,
      'stylist_id': 'st-1',
      'category': 'MEN',
      'name': 'Classic Fade',
      'price': 2000,
      'duration_minutes': 30,
      'points_reward': 20,
      'is_active': true,
    };

void main() {
  group('QA Repo — ServicesRepository CRUD contracts', () {
    test('fetchServices sends null queryParams when empty and forwards active filters', () async {
      final api = _StubApi()..nextData = [_svcJson()];
      final repo = ServicesRepository(api);

      final all = await repo.fetchServices(query: const ServiceQuery());
      expect(api.lastMethod, 'GET');
      expect(api.lastPath, '/services');
      expect(api.lastQuery, isNull);
      expect(all.length, 1);

      await repo.fetchServices(
        query: const ServiceQuery(category: ServiceCategory.women, search: 'spa'),
      );
      expect(api.lastQuery, {'category': 'WOMEN', 'search': 'spa'});
    });

    test('fetchServiceById hits /services/:id and parses result', () async {
      final api = _StubApi()..nextData = _svcJson(id: 'svc-42');
      final repo = ServicesRepository(api);

      final svc = await repo.fetchServiceById('svc-42');
      expect(api.lastPath, '/services/svc-42');
      expect(svc.serviceId, 'svc-42');
    });

    test('createService trims name/description and omits blank description', () async {
      final api = _StubApi()..nextData = _svcJson();
      final repo = ServicesRepository(api);

      await repo.createService(
        stylistId: 'st-1',
        category: ServiceCategory.men,
        name: '  Skin Fade  ',
        description: '   ',
        price: 2500,
        durationMinutes: 45,
        pointsReward: 25,
      );
      expect(api.lastMethod, 'POST');
      expect(api.lastPath, '/services');
      expect(api.lastData['name'], 'Skin Fade');
      expect((api.lastData as Map).containsKey('description'), isFalse);

      await repo.createService(
        stylistId: 'st-1',
        category: ServiceCategory.women,
        name: 'Blow Dry',
        description: '  Silky finish  ',
        price: 3000,
        durationMinutes: 40,
      );
      expect(api.lastData['description'], 'Silky finish');
    });

    test('updateService sends only provided fields and nulls out blank description', () async {
      final api = _StubApi()..nextData = _svcJson();
      final repo = ServicesRepository(api);

      await repo.updateService('svc-1', name: '  New Name  ', description: '  ', price: 3200);
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/services/svc-1');
      expect(api.lastData, {
        'name': 'New Name',
        'description': null,
        'price': 3200,
      });
    });

    test('deactivateService calls DELETE /services/:id', () async {
      final api = _StubApi()..nextData = _svcJson();
      final repo = ServicesRepository(api);

      await repo.deactivateService('svc-9');
      expect(api.lastMethod, 'DELETE');
      expect(api.lastPath, '/services/svc-9');
    });
  });

  group('QA Repo — ServicesRepository error & validation matrix', () {
    test('rejects non-List responses and non-Map items as invalidResponse', () async {
      final api = _StubApi()..nextData = {'not': 'a-list'};
      final repo = ServicesRepository(api);

      await expectLater(
        () => repo.fetchServices(),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.invalidResponse)),
      );

      api.nextData = ['bad-item'];
      await expectLater(
        () => repo.fetchServices(),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.invalidResponse)),
      );

      api.nextData = 'bad';
      await expectLater(
        () => repo.fetchServiceById('1'),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.invalidResponse)),
      );
      await expectLater(
        () => repo.deactivateService('1'),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.invalidResponse)),
      );
    });

    test('maps offline, 400, 404, 500 DioExceptions accurately', () async {
      final api = _StubApi();
      final repo = ServicesRepository(api);

      api.nextError = _dioErr('/services', null, null);
      await expectLater(
        () => repo.fetchServices(),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.network)),
      );

      api.nextError = _dioErr('/services', 400, {'message': ['Bad price', 'Bad name']});
      await expectLater(
        () => repo.fetchServices(),
        throwsA(
          isA<ServicesException>()
              .having((e) => e.type, 't', ServicesFailureType.validation)
              .having((e) => e.message, 'm', 'Bad price\nBad name'),
        ),
      );

      api.nextError = _dioErr('/services/x', 404, {'message': 'Not found'});
      await expectLater(
        () => repo.fetchServiceById('x'),
        throwsA(isA<ServicesException>().having((e) => e.type, 't', ServicesFailureType.notFound)),
      );

      api.nextError = _dioErr('/services', 500, {'error': 'Server boom'});
      await expectLater(
        () => repo.fetchServices(),
        throwsA(
          isA<ServicesException>()
              .having((e) => e.type, 't', ServicesFailureType.unknown)
              .having((e) => e.message, 'm', 'Server boom'),
        ),
      );
    });
  });
}
