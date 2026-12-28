enum CustomerNotificationType {
  booking,
  offer,
  points,
  system;

  static CustomerNotificationType fromApi(String? raw) {
    switch ((raw ?? '').trim().toUpperCase()) {
      case 'OFFER':
        return CustomerNotificationType.offer;
      case 'POINTS':
        return CustomerNotificationType.points;
      case 'SYSTEM':
        return CustomerNotificationType.system;
      default:
        return CustomerNotificationType.booking;
    }
  }
}

class CustomerNotification {
  final String id;
  final String title;
  final String message;
  final CustomerNotificationType type;
  final bool isRead;
  final DateTime createdAt;

  const CustomerNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory CustomerNotification.fromJson(Map<String, dynamic> json) {
    return CustomerNotification(
      id: (json['notification_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? json['body'] ?? '').toString(),
      type: CustomerNotificationType.fromApi(json['type']?.toString()),
      isRead: json['is_read'] == true || json['isRead'] == true,
      createdAt: DateTime.tryParse(
            (json['created_at'] ?? json['createdAt'] ?? '').toString(),
          ) ??
          DateTime.now(),
    );
  }

  CustomerNotification copyWith({bool? isRead}) {
    return CustomerNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}

class CustomerNotificationsException implements Exception {
  final String message;
  const CustomerNotificationsException(this.message);

  @override
  String toString() => message;
}

/// Active filter tab on the Customer Notifications screen.
enum CustomerNotificationFilter {
  all('All'),
  unread('Unread');

  final String label;

  const CustomerNotificationFilter(this.label);
}

/// Formats a notification timestamp as a short relative label.
String formatNotificationRelativeTime(DateTime createdAt, {DateTime? now}) {
  final current = (now ?? DateTime.now()).toLocal();
  final created = createdAt.toLocal();
  final diff = current.difference(created);

  if (diff.isNegative) return 'Just now';
  if (diff.inSeconds < 60) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays} days ago';

  final mm = created.month.toString().padLeft(2, '0');
  final dd = created.day.toString().padLeft(2, '0');
  return '${created.year}-$mm-$dd';
}