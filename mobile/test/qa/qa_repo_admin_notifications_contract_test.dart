import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_models.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_repository.dart';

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
    return Response(requestOptions: RequestOptions(path: path), statusCode: 201, data: {'ok': true});
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    lastMethod = 'PATCH';
    lastPath = path;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: {'ok': true});
  }
}

void main() {
  final row = {
    'notification_id': 'n-1',
    'user_id': 'u-1',
    'title': 'Broadcast',
    'message': 'Salon closed tomorrow',
    'type': 'OFFER',
    'is_read': false,
    'created_at': '2026-12-28T10:00:00Z',
  };

  group('QA Repo — AdminNotificationsRepository contracts', () {
    test('fetchNotifications extracts all envelope shapes and forwards is_read filter', () async {
      final api = _StubApi();
      final repo = AdminNotificationsRepository(api);

      for (final shape in [
        [row],
        {'data': [row]},
        {'items': [row]},
        {'data': {'items': [row]}},
      ]) {
        api.nextData = shape;
        final items = await repo.fetchNotifications(isRead: false);
        expect(api.lastPath, '/notifications');
        expect(api.lastQuery, {'is_read': 'false'});
        expect(items.single.notificationId, 'n-1');
      }
    });

    test('markAsRead, markAllAsRead, and broadcast send expected routes & payloads', () async {
      final api = _StubApi();
      final repo = AdminNotificationsRepository(api);

      await repo.markAsRead('n-5');
      expect(api.lastMethod, 'PATCH');
      expect(api.lastPath, '/notifications/n-5/read');

      await repo.markAllAsRead();
      expect(api.lastPath, '/notifications/read-all');

      await repo.broadcast(
        title: '  Holiday Notice  ',
        message: '  Closed Friday  ',
        type: AdminNotificationType.offer,
        userId: '  ',
      );
      expect(api.lastMethod, 'POST');
      expect(api.lastPath, '/notifications/broadcast');
      expect(api.lastData, {
        'title': 'Holiday Notice',
        'message': 'Closed Friday',
        'type': 'OFFER',
      });

      await repo.broadcast(
        title: 'VIP Bonus',
        message: '+100 pts',
        type: AdminNotificationType.points,
        userId: ' u-9 ',
      );
      expect(api.lastData['user_id'], 'u-9');
    });

    test('wraps DioException errors into AdminNotificationsException', () async {
      final api = _StubApi()
        ..nextError = DioException(requestOptions: RequestOptions(path: '/notifications/broadcast'));
      final repo = AdminNotificationsRepository(api);

      await expectLater(
        () => repo.broadcast(title: 'T', message: 'M', type: AdminNotificationType.booking),
        throwsA(
          isA<AdminNotificationsException>().having(
            (e) => e.message,
            'm',
            'Unable to send broadcast notification.',
          ),
        ),
      );
    });
  });
}
