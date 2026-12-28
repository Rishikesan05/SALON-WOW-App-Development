import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';

void main() {
  group('CustomerNotification', () {
    test('fromJson parses full snake_case payload', () {
      final item = CustomerNotification.fromJson({
        'id': 'n-1',
        'title': 'Booking confirmed',
        'message': 'Your appointment is confirmed.',
        'type': 'OFFER',
        'is_read': false,
        'created_at': '2026-12-27T10:30:00.000Z',
      });

      expect(item.id, 'n-1');
      expect(item.title, 'Booking confirmed');
      expect(item.message, 'Your appointment is confirmed.');
      expect(item.type, CustomerNotificationType.offer);
      expect(item.isRead, isFalse);
      expect(item.createdAt.year, 2026);
    });

    test('fromJson parses booking notification', () {
      final item = CustomerNotification.fromJson({
        'id': 'n-2',
        'title': 'Booking confirmed',
        'message': 'Your appointment is confirmed.',
        'type': 'BOOKING',
        'is_read': true,
      });

      expect(item.type, CustomerNotificationType.booking);
      expect(item.isRead, isTrue);
    });

    test('copyWith toggles read state and preserves other fields', () {
      final base = CustomerNotification(
        id: 'n-3',
        title: 'Points earned',
        message: 'You earned 150 points.',
        type: CustomerNotificationType.booking,
        isRead: false,
        createdAt: DateTime(2026, 12, 27),
      );

      final read = base.copyWith(isRead: true);

      expect(read.isRead, isTrue);
      expect(read.id, base.id);
      expect(read.title, base.title);
      expect(read.message, base.message);
      expect(read.type, base.type);
      expect(read.createdAt, base.createdAt);
    });

    test('copyWith without arguments returns equivalent object', () {
      final base = CustomerNotification(
        id: 'n-4',
        title: 'Offer available',
        message: 'New seasonal offer.',
        type: CustomerNotificationType.offer,
        isRead: false,
        createdAt: DateTime(2026, 12, 27),
      );

      final copy = base.copyWith();
      expect(copy.id, base.id);
      expect(copy.isRead, base.isRead);
      expect(copy.title, base.title);
    });
  });
}