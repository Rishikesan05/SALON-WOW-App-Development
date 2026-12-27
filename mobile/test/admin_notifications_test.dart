import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_notifications/application/admin_notifications_providers.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_models.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_repository.dart';
import 'package:salon_wow/features/admin_notifications/presentation/admin_notifications_screen.dart';

class _FakeAdminNotificationsRepository extends AdminNotificationsRepository {
  List<AdminNotificationItem> items;
  int markAllCalls = 0;
  int broadcastCalls = 0;

  _FakeAdminNotificationsRepository()
      : items = [
          AdminNotificationItem(
            notificationId: 'n-1',
            userId: 'u-1',
            title: 'New Booking Request',
            message: 'Nimal Perera booked Men Haircut at 10:00 AM.',
            type: AdminNotificationType.booking,
            isRead: false,
            createdAt: DateTime(2026, 12, 20, 9, 30),
          ),
        ],
        super(ApiClient());

  @override
  Future<List<AdminNotificationItem>> fetchNotifications({bool? isRead}) async {
    return List<AdminNotificationItem>.from(items);
  }

  @override
  Future<void> markAsRead(String id) async {
    items = [
      for (final i in items) i.notificationId == id ? i.copyWith(isRead: true) : i,
    ];
  }

  @override
  Future<void> markAllAsRead() async {
    markAllCalls++;
    items = [for (final i in items) i.copyWith(isRead: true)];
  }

  @override
  Future<void> broadcast({
    required String title,
    required String message,
    required AdminNotificationType type,
    String? userId,
  }) async {
    broadcastCalls++;
    items = [
      AdminNotificationItem(
        notificationId: 'n-${items.length + 1}',
        userId: userId ?? 'all',
        title: title,
        message: message,
        type: type,
        isRead: false,
        createdAt: DateTime.now(),
      ),
      ...items,
    ];
  }
}

void main() {
  test('AdminNotificationItem parses API payload accurately', () {
    final item = AdminNotificationItem.fromJson({
      'notification_id': 'n-10',
      'user_id': 'u-5',
      'title': 'WOW Points Credited',
      'message': 'You earned 50 WOW Points!',
      'type': 'POINTS',
      'is_read': false,
      'created_at': '2026-12-20T09:00:00.000Z',
    });
    expect(item.type, AdminNotificationType.points);
    expect(item.isRead, isFalse);
  });

  testWidgets('AdminNotificationsScreen marks read and sends broadcast',
      (tester) async {
    final fakeRepo = _FakeAdminNotificationsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminNotificationsRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const MaterialApp(home: AdminNotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Booking Request'), findsOneWidget);

    await tester.tap(find.byKey(const Key('admin_notifications_mark_all_button')));
    await tester.pumpAndSettle();
    expect(fakeRepo.markAllCalls, 1);

    await tester.tap(find.byKey(const Key('admin_notifications_broadcast_fab')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('broadcast_title_input')),
      'New Year Promo',
    );
    await tester.enterText(
      find.byKey(const Key('broadcast_message_input')),
      'Enjoy 20% off hair styling this week at Salon WOW.',
    );
    await tester.tap(find.byKey(const Key('send_broadcast_button')));
    await tester.pumpAndSettle();

    expect(fakeRepo.broadcastCalls, 1);
    expect(find.text('New Year Promo'), findsOneWidget);
  });
}
