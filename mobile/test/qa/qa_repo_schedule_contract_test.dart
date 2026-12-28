import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/schedule/data/salon_schedule_repository.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';

class _StubApi extends ApiClient {
  String? lastMethod;
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;
  dynamic nextData;
  DioException? nextError;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastMethod = 'GET';
    lastPath = path;
    lastQuery = queryParams;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> post(String path, {dynamic data}) async {
    lastMethod = 'POST';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 201, data: nextData);
  }

  @override
  Future<Response> delete(String path, {dynamic data}) async {
    lastMethod = 'DELETE';
    lastPath = path;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: {'ok': true});
  }
}

void main() {
  final sampleBlock = {
    'block_id': 'blk-1',
    'salon_id': 'sal-1',
    'title': 'Holiday',
    'reason': '[Holiday] Poya',
    'start_time': '2026-12-28T00:00:00.000Z',
    'end_time': '2026-12-28T23:59:59.000Z',
    'is_full_day': true,
  };

  group('QA Repo — SalonScheduleRepository contracts', () {
    test('fetchScheduleBlocks trims optional filters and omits empty ones', () async {
      final api = _StubApi()..nextData = [sampleBlock];
      final repo = SalonScheduleRepository(api);

      await repo.fetchScheduleBlocks(from: '  ', to: '', stylistId: '  ');
      expect(api.lastPath, '/salon/schedule-blocks');
      expect(api.lastQuery, isNull);

      final result = await repo.fetchScheduleBlocks(
        from: ' 2026-12-01 ',
        to: ' 2026-12-31 ',
        stylistId: ' st-1 ',
      );
      expect(api.lastQuery, {
        'from': '2026-12-01',
        'to': '2026-12-31',
        'stylist_id': 'st-1',
      });
      expect(result.single.blockId, 'blk-1');
    });

    test('createScheduleBlock serializes UTC ISO timestamps and omits empty stylist/reason', () async {
      final api = _StubApi()..nextData = sampleBlock;
      final repo = SalonScheduleRepository(api);

      final start = DateTime(2026, 12, 29, 9, 0);
      final end = DateTime(2026, 12, 29, 17, 0);
      await repo.createScheduleBlock(
        stylistId: '  ',
        title: '  Salon Upgrade  ',
        reason: '   ',
        startTime: start,
        endTime: end,
        isFullDay: true,
      );
      expect(api.lastMethod, 'POST');
      expect(api.lastData['title'], 'Salon Upgrade');
      expect((api.lastData as Map).containsKey('stylist_id'), isFalse);
      expect((api.lastData as Map).containsKey('reason'), isFalse);
      expect(api.lastData['start_time'], start.toUtc().toIso8601String());
      expect(api.lastData['end_time'], end.toUtc().toIso8601String());
      expect(api.lastData['is_full_day'], isTrue);
    });

    test('removeScheduleBlock sends DELETE /salon/schedule-blocks/:id', () async {
      final api = _StubApi();
      final repo = SalonScheduleRepository(api);

      await repo.removeScheduleBlock('blk-77');
      expect(api.lastMethod, 'DELETE');
      expect(api.lastPath, '/salon/schedule-blocks/blk-77');
    });

    test('handles invalid responses and HTTP status codes cleanly', () async {
      final api = _StubApi()..nextData = 'not-a-list';
      final repo = SalonScheduleRepository(api);

      await expectLater(
        () => repo.fetchScheduleBlocks(),
        throwsA(isA<ScheduleException>().having((e) => e.type, 't', ScheduleFailureType.invalidResponse)),
      );

      api.nextData = [null];
      await expectLater(
        () => repo.fetchScheduleBlocks(),
        throwsA(isA<ScheduleException>().having((e) => e.type, 't', ScheduleFailureType.invalidResponse)),
      );

      api.nextError = DioException(
        requestOptions: RequestOptions(path: '/salon/schedule-blocks/x'),
        response: Response(
          requestOptions: RequestOptions(path: '/salon/schedule-blocks/x'),
          statusCode: 404,
          data: {'message': 'Block not found'},
        ),
      );
      await expectLater(
        () => repo.removeScheduleBlock('x'),
        throwsA(isA<ScheduleException>().having((e) => e.type, 't', ScheduleFailureType.notFound)),
      );
    });
  });
}
