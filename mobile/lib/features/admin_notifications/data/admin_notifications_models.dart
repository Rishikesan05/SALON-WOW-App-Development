/// Models for Admin Notifications Feed & Customer Broadcast Composer.
/// Mirrors NestJS `NotificationsController` (`/notifications` & `/notifications/broadcast`).
enum AdminNotificationType {
  booking,
  points,
  offer;

  String get apiValue => name.toUpperCase();

  String get label {
    switch (this) {
      case AdminNotificationType.booking:
        return 'Booking';
      case AdminNotificationType.points:
        return 'WOW Points';
      case AdminNotificationType.offer:
        return 'Offer';
    }
  }

  static AdminNotificationType fromApi(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'POINTS':
        return AdminNotificationType.points;
      case 'OFFER':
        return AdminNotificationType.offer;
      default:
        return AdminNotificationType.booking;
    }
  }
}

class AdminNotificationItem {
  final String notificationId;
  final String userId;
  final String title;
  final String message;
  final AdminNotificationType type;
  final bool isRead;
  final DateTime createdAt;

  const AdminNotificationItem({
    required this.notificationId,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory AdminNotificationItem.fromJson(Map<String, dynamic> json) {
    return AdminNotificationItem(
      notificationId:
          (json['notification_id'] ?? json['id'] ?? '').toString(),
      userId: (json['user_id'] ?? json['userId'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      type: AdminNotificationType.fromApi(json['type']?.toString()),
      isRead: json['is_read'] == true || json['isRead'] == true,
      createdAt: DateTime.tryParse(
            (json['created_at'] ?? json['createdAt'] ?? '').toString(),
          ) ??
          DateTime.now(),
    );
  }

  AdminNotificationItem copyWith({bool? isRead}) {
    return AdminNotificationItem(
      notificationId: notificationId,
      userId: userId,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

class AdminNotificationsException implements Exception {
  final String message;
  const AdminNotificationsException(this.message);

  @override
  String toString() => message;
}
