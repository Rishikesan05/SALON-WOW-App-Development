import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_models.dart';

void main() {
  group('QA — AdminNotificationType & AdminNotificationItem', () {
    test('maps API types and exposes user-friendly labels', () {
      expect(AdminNotificationType.fromApi('POINTS'), AdminNotificationType.points);
      expect(AdminNotificationType.points.label, 'WOW Points');
      expect(AdminNotificationType.fromApi('offer'), AdminNotificationType.offer);
      expect(AdminNotificationType.fromApi(null), AdminNotificationType.booking);
    });

    test('AdminNotificationItem supports alias keys and immutable copyWith', () {
      final item = AdminNotificationItem.fromJson({
        'id': 'an-1',
        'userId': 'u-1',
        'title': 'Broadcast',
        'message': 'Holiday notice',
        'type': 'OFFER',
        'isRead': false,
        'createdAt': '2026-12-28T10:00:00Z',
      });
      final read = item.copyWith(isRead: true);
      expect(item.isRead, isFalse);
      expect(read.isRead, isTrue);
      expect(read.notificationId, 'an-1');
    });

    test('AdminNotificationsException preserves message', () {
      const ex = AdminNotificationsException('Broadcast rejected');
      expect(ex.toString(), 'Broadcast rejected');
    });
  });
}
