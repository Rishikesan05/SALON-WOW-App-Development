import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'customer_notification_models.dart';

class CustomerNotificationsRepository {
  final ApiClient _apiClient;
  CustomerNotificationsRepository(this._apiClient);

  Future<List<CustomerNotification>> fetchNotifications() async {
    try {
      final response = await _apiClient.get('/notifications');
      return _extractList(response.data)
          .whereType<Map>()
          .map((item) => CustomerNotification.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } on DioException catch (error) {
      throw CustomerNotificationsException(
        _message(error, 'Unable to load notifications.'),
      );
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      await _apiClient.patch('/notifications/$id/read');
    } on DioException catch (error) {
      throw CustomerNotificationsException(
        _message(error, 'Unable to mark notification as read.'),
      );
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _apiClient.patch('/notifications/read-all');
    } on DioException catch (error) {
      throw CustomerNotificationsException(
        _message(error, 'Unable to mark all notifications as read.'),
      );
    }
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map) {
      for (final key in const ['data', 'items', 'notifications']) {
        if (raw[key] is List) return raw[key] as List<dynamic>;
      }
    }
    return const [];
  }

  String _message(DioException error, String fallback) {
    final data = error.response?.data;
    if (data is Map && data['message'] != null) {
      final message = data['message'];
      return message is List && message.isNotEmpty
          ? message.first.toString()
          : message.toString();
    }
    return fallback;
  }
}
