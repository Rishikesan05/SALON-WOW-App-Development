import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';

void main() {
  group('QA — CustomerNotification.fromJson & copyWith', () {
    test('supports alias keys (id/notification_id, body/message, isRead/is_read)', () {
      final n1 = CustomerNotification.fromJson({
        'notification_id': 'n-1',
        'title': 'Booking Confirmed',
        'message': 'See you tomorrow!',
        'type': 'BOOKING',
        'is_read': true,
        'created_at': '2026-12-28T08:00:00Z',
      });
      final n2 = CustomerNotification.fromJson({
        'id': 'n-2',
        'title': 'Points Earned',
        'body': '+25 WOW Points',
        'type': 'POINTS',
        'isRead': true,
        'createdAt': '2026-12-28T09:00:00Z',
      });

      expect(n1.id, 'n-1');
      expect(n1.isRead, isTrue);
      expect(n2.id, 'n-2');
      expect(n2.message, '+25 WOW Points');
      expect(n2.type, CustomerNotificationType.points);
      expect(n2.isRead, isTrue);
    });

    test('copyWith toggles isRead without mutating original instance', () {
      final unread = CustomerNotification.fromJson({
        'id': 'n-3',
        'title': 'Offer',
        'message': '15% off',
        'is_read': false,
      });
      final read = unread.copyWith(isRead: true);
      expect(unread.isRead, isFalse);
      expect(read.isRead, isTrue);
      expect(read.id, unread.id);
    });

    test('CustomerNotificationsException preserves message', () {
      const ex = CustomerNotificationsException('Failed to load feed');
      expect(ex.toString(), 'Failed to load feed');
    });
  });
}
