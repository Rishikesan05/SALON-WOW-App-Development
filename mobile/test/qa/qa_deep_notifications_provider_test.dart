import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_notifications/application/customer_notifications_providers.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notifications_repository.dart';

class _StubNotificationsApiClient extends ApiClient {
  dynamic nextGetData;
  DioException? nextError;
  final List<String> patchPaths = [];

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    if (nextError != null) throw nextError!;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: nextGetData,
    );
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    patchPaths.add(path);
    if (nextError != null) throw nextError!;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: {'ok': true},
    );
  }
}

class _FakeNotificationsRepository extends CustomerNotificationsRepository {
  List<CustomerNotification> seed;
  Object? nextFailure;
  final List<String> markedIds = [];
  int markedAllCount = 0;

  _FakeNotificationsRepository(this.seed) : super(ApiClient());

  @override
  Future<List<CustomerNotification>> fetchNotifications() async {
    if (nextFailure != null) throw nextFailure!;
    return seed;
  }

  @override
  Future<void> markAsRead(String id) async {
    if (nextFailure != null) throw nextFailure!;
    markedIds.add(id);
  }

  @override
  Future<void> markAllAsRead() async {
    if (nextFailure != null) throw nextFailure!;
    markedAllCount++;
  }
}

void main() {
  List<CustomerNotification> buildSeed() => [
        CustomerNotification(
          id: 'n1',
          title: 'Booking Confirmed',
          message: 'Tomorrow at 10:30 AM',
          type: CustomerNotificationType.booking,
          isRead: false,
          createdAt: DateTime(2026, 12, 28, 9, 0),
        ),
        CustomerNotification(
          id: 'n2',
          title: 'Midweek Offer',
          message: '15% off styling',
          type: CustomerNotificationType.offer,
          isRead: false,
          createdAt: DateTime(2026, 12, 28, 8, 0),
        ),
        CustomerNotification(
          id: 'n3',
          title: 'Points Awarded',
          message: '+50 WOW points',
          type: CustomerNotificationType.points,
          isRead: true,
          createdAt: DateTime(2026, 12, 27, 15, 0),
        ),
      ];

  group('QA Deep — CustomerNotificationsRepository contracts', () {
    test('extracts lists from array, data, items, and notifications wrappers', () async {
      final api = _StubNotificationsApiClient();
      final repo = CustomerNotificationsRepository(api);
      final row = {'id': 'r1', 'title': 'Hi', 'message': 'Msg'};

      for (final payload in [
        [row],
        {'data': [row]},
        {'items': [row]},
        {'notifications': [row]},
      ]) {
        api.nextGetData = payload;
        final items = await repo.fetchNotifications();
        expect(items.length, 1);
        expect(items.first.id, 'r1');
      }
    });

    test('calls expected PATCH routes for markAsRead and markAllAsRead', () async {
      final api = _StubNotificationsApiClient();
      final repo = CustomerNotificationsRepository(api);
      await repo.markAsRead('n-99');
      await repo.markAllAsRead();
      expect(api.patchPaths, ['/notifications/n-99/read', '/notifications/read-all']);
    });

    test('maps DioException responses with fallback error messages', () async {
      final api = _StubNotificationsApiClient()
        ..nextError = DioException(
          requestOptions: RequestOptions(path: '/notifications'),
          response: Response(
            requestOptions: RequestOptions(path: '/notifications'),
            statusCode: 500,
            data: {'message': ['Feed unavailable']},
          ),
        );
      final repo = CustomerNotificationsRepository(api);
      expect(
        () => repo.fetchNotifications(),
        throwsA(
          isA<CustomerNotificationsException>()
              .having((e) => e.message, 'msg', 'Feed unavailable'),
        ),
      );

      api.nextError = DioException(requestOptions: RequestOptions(path: '/notifications/read-all'));
      expect(
        () => repo.markAllAsRead(),
        throwsA(
          isA<CustomerNotificationsException>().having(
            (e) => e.message,
            'msg',
            'Unable to mark all notifications as read.',
          ),
        ),
      );
    });
  });

  group('QA Deep — CustomerNotificationsNotifier & filter providers', () {
    test('loads feed, computes unread count, marks single & all read, and filters tabs', () async {
      final repo = _FakeNotificationsRepository(buildSeed());
      final container = ProviderContainer(
        overrides: [customerNotificationsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      // Initially loading -> count safely returns 0
      expect(container.read(unreadNotificationCountProvider), 0);

      final items = await container.read(customerNotificationsProvider.future);
      expect(items.length, 3);
      expect(container.read(unreadNotificationCountProvider), 2);

      // Unread filter
      container.read(customerNotificationFilterProvider.notifier).state =
          CustomerNotificationFilter.unread;
      expect(
        container.read(filteredCustomerNotificationsProvider).value?.map((e) => e.id),
        ['n1', 'n2'],
      );

      // Mark one read
      await container.read(customerNotificationsProvider.notifier).markRead('n1');
      expect(repo.markedIds, ['n1']);
      expect(container.read(unreadNotificationCountProvider), 1);
      expect(
        container.read(filteredCustomerNotificationsProvider).value?.map((e) => e.id),
        ['n2'],
      );

      // Mark all read
      await container.read(customerNotificationsProvider.notifier).markAllRead();
      expect(repo.markedAllCount, 1);
      expect(container.read(unreadNotificationCountProvider), 0);
      expect(container.read(filteredCustomerNotificationsProvider).value, isEmpty);

      // Switch back to All tab
      container.read(customerNotificationFilterProvider.notifier).state =
          CustomerNotificationFilter.all;
      expect(container.read(filteredCustomerNotificationsProvider).value?.length, 3);
    });

    test('refresh transitions cleanly to updated data and catches failures as AsyncError', () async {
      final repo = _FakeNotificationsRepository(buildSeed());
      final container = ProviderContainer(
        overrides: [customerNotificationsRepositoryProvider.overrideWithValue(repo)],
      );
      addTearDown(container.dispose);

      await container.read(customerNotificationsProvider.future);
      repo.seed = [buildSeed().first];
      await container.read(customerNotificationsProvider.notifier).refresh();
      expect(container.read(customerNotificationsProvider).value?.length, 1);
      expect(container.read(unreadNotificationCountProvider), 1);

      repo.nextFailure = const CustomerNotificationsException('Server down');
      await container.read(customerNotificationsProvider.notifier).refresh();
      expect(container.read(customerNotificationsProvider).hasError, isTrue);
      expect(container.read(unreadNotificationCountProvider), 0);
    });
  });
}
