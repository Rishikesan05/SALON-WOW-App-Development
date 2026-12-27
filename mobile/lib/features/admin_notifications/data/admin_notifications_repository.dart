import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'admin_notifications_models.dart';

/// Repository for Admin notification listing, read markers, and broadcasts.
class AdminNotificationsRepository {
  final ApiClient _apiClient;

  AdminNotificationsRepository(this._apiClient);

  Future<List<AdminNotificationItem>> fetchNotifications({
    bool? isRead,
  }) async {
    try {
      final response = await _apiClient.get(
        '/notifications',
        queryParams: {
          if (isRead != null) 'is_read': isRead.toString(),
        },
      );
      final items = _extractList(response.data);
      return items
          .whereType<Map<String, dynamic>>()
          .map(AdminNotificationItem.fromJson)
          .toList();
    } on DioException catch (e) {
      throw AdminNotificationsException(
        _errorMessage(e, 'Unable to load notifications.'),
      );
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _apiClient.patch('/notifications/$id/read');
    } on DioException catch (e) {
      throw AdminNotificationsException(
        _errorMessage(e, 'Unable to mark notification as read.'),
      );
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.patch('/notifications/read-all');
    } on DioException catch (e) {
      throw AdminNotificationsException(
        _errorMessage(e, 'Unable to mark all notifications as read.'),
      );
    }
  }

  Future<void> broadcast({
    required String title,
    required String message,
    required AdminNotificationType type,
    String? userId,
  }) async {
    try {
      await _apiClient.post(
        '/notifications/broadcast',
        data: {
          'title': title.trim(),
          'message': message.trim(),
          'type': type.apiValue,
          if (userId != null && userId.trim().isNotEmpty)
            'user_id': userId.trim(),
        },
      );
    } on DioException catch (e) {
      throw AdminNotificationsException(
        _errorMessage(e, 'Unable to send broadcast notification.'),
      );
    }
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is List) return raw['data'] as List<dynamic>;
      if (raw['items'] is List) return raw['items'] as List<dynamic>;
      if (raw['data'] is Map && (raw['data'] as Map)['items'] is List) {
        return (raw['data'] as Map)['items'] as List<dynamic>;
      }
    }
    return const [];
  }

  String _errorMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] != null) {
      final msg = data['message'];
      if (msg is List && msg.isNotEmpty) return msg.first.toString();
      return msg.toString();
    }
    return fallback;
  }
}
