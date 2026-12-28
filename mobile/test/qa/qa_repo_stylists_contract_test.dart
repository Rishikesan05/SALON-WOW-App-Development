import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';
import 'package:salon_wow/features/stylists/data/stylists_repository.dart';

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
}

Map<String, dynamic> _stylistJson({String id = 'st-1'}) => {
      'stylist_id': id,
      'name': 'Mr. Pubudu',
      'gender': 'MALE',
      'title': 'Master Stylist',
      'specialization': 'Haircuts',
      'experience_years': 8,
      'status': 'ACTIVE',
    };

void main() {
  group('QA Repo — StylistsRepository CRUD & error matrix', () {
    test('fetchStylists forwards gender/status query params when provided', () async {
      final api = _StubApi()..nextData = [_stylistJson()];
      final repo = StylistsRepository(api);

      await repo.fetchStylists();
      expect(api.lastQuery, isNull);

      final filtered = await repo.fetchStylists(
        query: const StylistsQuery(
          gender: StylistGender.male,
          status: StylistStatus.active,
        ),
      );
      expect(api.lastQuery, {'gender': 'MALE', 'status': 'ACTIVE'});
      expect(filtered.first.name, 'Mr. Pubudu');
    });

    test('createStylist and updateStylist trim strings and send sparse PATCH payload', () async {
      final api = _StubApi()..nextData = _stylistJson();
      final repo = StylistsRepository(api);

      await repo.createStylist(
        name: '  Mrs. Pubudu  ',
        gender: StylistGender.female,
        title: '  Lead  ',
        specialization: '  Bridal  ',
        experienceYears: 10,
      );
      expect(api.lastMethod, 'POST');
      expect(api.lastPath, '/stylists');
      expect(api.lastData, {
        'name': 'Mrs. Pubudu',
        'gender': 'FEMALE',
        'title': 'Lead',
        'specialization': 'Bridal',
        'experience_years': 10,
        'status': 'ACTIVE',
      });

      await repo.updateStylist('st-2', title: ' Director ', status: StylistStatus.inactive);
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/stylists/st-2');
      expect(api.lastData, {'title': 'Director', 'status': 'INACTIVE'});
    });

    test('rejects invalid response shapes cleanly', () async {
      final api = _StubApi()..nextData = {};
      final repo = StylistsRepository(api);

      await expectLater(
        () => repo.fetchStylists(),
        throwsA(isA<StylistsException>().having((e) => e.type, 't', StylistsFailureType.invalidResponse)),
      );

      api.nextData = [123];
      await expectLater(
        () => repo.fetchStylists(),
        throwsA(isA<StylistsException>().having((e) => e.type, 't', StylistsFailureType.invalidResponse)),
      );

      api.nextData = 'bad';
      await expectLater(
        () => repo.fetchStylistById('st-1'),
        throwsA(isA<StylistsException>().having((e) => e.type, 't', StylistsFailureType.invalidResponse)),
      );
    });

    test('maps offline, 400, 404, 502 DioExceptions accurately', () async {
      final api = _StubApi();
      final repo = StylistsRepository(api);

      for (final entry in [
        (code: null, type: StylistsFailureType.network, body: null),
        (code: 400, type: StylistsFailureType.validation, body: {'message': 'Invalid'}),
        (code: 404, type: StylistsFailureType.notFound, body: {'message': 'Missing'}),
        (code: 502, type: StylistsFailureType.unknown, body: {'error': 'Bad gateway'}),
      ]) {
        api.nextError = DioException(
          requestOptions: RequestOptions(path: '/stylists'),
          response: entry.code == null
              ? null
              : Response(
                  requestOptions: RequestOptions(path: '/stylists'),
                  statusCode: entry.code,
                  data: entry.body,
                ),
        );
        await expectLater(
          () => repo.fetchStylists(),
          throwsA(isA<StylistsException>().having((e) => e.type, 't', entry.type)),
        );
      }
    });
  });
}
