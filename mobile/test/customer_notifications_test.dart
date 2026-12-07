import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_notifications/application/customer_notifications_providers.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notifications_repository.dart';
import 'package:salon_wow/features/customer_notifications/presentation/customer_notifications_screen.dart';

class _FakeNotificationsRepository extends CustomerNotificationsRepository {
  int markAllCalls = 0;
  List<CustomerNotification> items = [
    CustomerNotification(
      id: 'n-1',
      title: 'Booking confirmed',
      message: 'Your appointment is confirmed.',
      type: CustomerNotificationType.booking,
      isRead: false,
      createdAt: DateTime(2026, 12, 27),
    ),
  ];

  _FakeNotificationsRepository() : super(ApiClient());

  @override
  Future<List<CustomerNotification>> fetchNotifications() async => items;

  @override
  Future<void> markAsRead(String id) async {
    items = [
      for (final item in items)
        item.id == id ? item.copyWith(isRead: true) : item,
    ];
  }

  @override
  Future<void> markAllAsRead() async {
    markAllCalls++;
    items = [for (final item in items) item.copyWith(isRead: true)];
  }
}

void main() {
  test('CustomerNotification parses API payload', () {
    final item = CustomerNotification.fromJson({
      'id': 'n-7',
      'title': '20% offer',
      'message': 'New promotion available.',
      'type': 'OFFER',
      'is_read': false,
    });
    expect(item.type, CustomerNotificationType.offer);
    expect(item.isRead, isFalse);
  });

  testWidgets('CustomerNotificationsScreen marks all read', (tester) async {
    final fake = _FakeNotificationsRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerNotificationsRepositoryProvider.overrideWithValue(fake),
        ],
        child: const MaterialApp(home: CustomerNotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('customer_notifications_mark_all')),
    );
    await tester.pumpAndSettle();
    expect(fake.markAllCalls, 1);
  });
}
