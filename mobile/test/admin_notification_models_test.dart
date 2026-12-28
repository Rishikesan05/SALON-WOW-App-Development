import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_models.dart';

void main() {
  group('AdminNotificationType', () {
    test('apiValue and label mapping', () {
      expect(AdminNotificationType.booking.apiValue, 'BOOKING');
      expect(AdminNotificationType.points.apiValue, 'POINTS');
      expect(AdminNotificationType.offer.apiValue, 'OFFER');
      expect(AdminNotificationType.booking.label, 'Booking');
      expect(AdminNotificationType.points.label, 'WOW Points');
      expect(AdminNotificationType.offer.label, 'Offer');
    });

    test('fromApi maps known values and defaults to booking', () {
      expect(
        AdminNotificationType.fromApi('POINTS'),
        AdminNotificationType.points,
      );
      expect(
        AdminNotificationType.fromApi('offer'),
        AdminNotificationType.offer,
      );
      expect(
        AdminNotificationType.fromApi('UNKNOWN'),
        AdminNotificationType.booking,
      );
      expect(
        AdminNotificationType.fromApi(null),
        AdminNotificationType.booking,
      );
    });
  });

  group('AdminNotificationItem', () {
    test('fromJson parses snake_case payload', () {
      final item = AdminNotificationItem.fromJson({
        'notification_id': 'n-1',
        'user_id': 'u-1',
        'title': 'Booking Confirmed',
        'message': 'Your booking is confirmed.',
        'type': 'BOOKING',
        'is_read': true,
        'created_at': '2026-12-27T10:30:00.000Z',
      });

      expect(item.notificationId, 'n-1');
      expect(item.userId, 'u-1');
      expect(item.title, 'Booking Confirmed');
      expect(item.type, AdminNotificationType.booking);
      expect(item.isRead, isTrue);
      expect(item.createdAt.isUtc, isTrue);
    });

    test('fromJson accepts alternate keys and safe defaults', () {
      final item = AdminNotificationItem.fromJson({
        'id': 'n-2',
        'userId': 'u-2',
        'type': 'OFFER',
        'isRead': true,
      });

      expect(item.notificationId, 'n-2');
      expect(item.userId, 'u-2');
      expect(item.type, AdminNotificationType.offer);
      expect(item.isRead, isTrue);
      expect(item.title, isEmpty);
      expect(item.message, isEmpty);
    });

    test('copyWith toggles read state while preserving fields', () {
      final base = AdminNotificationItem(
        notificationId: 'n-3',
        userId: 'u-3',
        title: 'Points earned',
        message: '+100 points',
        type: AdminNotificationType.points,
        isRead: false,
        createdAt: DateTime.utc(2026, 12, 27),
      );

      final read = base.copyWith(isRead: true);
      expect(read.isRead, isTrue);
      expect(read.notificationId, base.notificationId);
      expect(read.type, AdminNotificationType.points);
    });
  });
}