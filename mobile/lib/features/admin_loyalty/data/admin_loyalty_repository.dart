import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'admin_loyalty_models.dart';

/// Repository for Admin customer listing and WOW Points loyalty adjustments.
class AdminLoyaltyRepository {
  final ApiClient _apiClient;

  AdminLoyaltyRepository(this._apiClient);

  Future<List<AdminCustomerSummary>> fetchCustomers({
    AdminLoyaltyQuery query = const AdminLoyaltyQuery(),
  }) async {
    try {
      final response = await _apiClient.get(
        '/users',
        queryParams: query.toQueryParams(),
      );
      final items = _extractList(response.data);
      return items
          .whereType<Map<String, dynamic>>()
          .map(AdminCustomerSummary.fromJson)
          .toList();
    } on DioException catch (e) {
      throw AdminLoyaltyException(
        _errorMessage(e, 'Unable to load customer directory.'),
      );
    }
  }

  Future<AdminCustomerSummary> adjustLoyaltyPoints({
    required String userId,
    required int pointsDelta,
    String? reason,
  }) async {
    try {
      final response = await _apiClient.patch(
        '/users/$userId/loyalty',
        data: {
          'points_delta': pointsDelta,
          if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
        },
      );
      final map = _extractMap(response.data);
      return AdminCustomerSummary.fromJson(map);
    } on DioException catch (e) {
      throw AdminLoyaltyException(
        _errorMessage(e, 'Unable to adjust WOW Points balance.'),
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

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is Map<String, dynamic>) {
        return raw['data'] as Map<String, dynamic>;
      }
      return raw;
    }
    throw const AdminLoyaltyException('Unexpected server response format.');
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
