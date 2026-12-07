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
