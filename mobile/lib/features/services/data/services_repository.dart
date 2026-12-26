import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'service_models.dart';

/// Talks to the NestJS `/services` endpoints and maps failures to [ServicesException].
class ServicesRepository {
  final ApiClient _api;

  ServicesRepository(this._api);

  Future<List<SalonService>> fetchServices({ServiceQuery? query}) async {
    try {
      final queryParams = query?.toQueryParams();
      final res = await _api.get(
        '/services',
        queryParams:
            queryParams != null && queryParams.isNotEmpty ? queryParams : null,
      );
      final data = res.data;
      if (data is! List) {
        throw const ServicesException(
          ServicesFailureType.invalidResponse,
          'Unexpected response format from services API.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw const ServicesException(
            ServicesFailureType.invalidResponse,
            'Unexpected service item format from services API.',
          );
        }
        return SalonService.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<SalonService> fetchServiceById(String id) async {
    try {
      final res = await _api.get('/services/$id');
      final data = res.data;
      if (data is! Map) {
        throw const ServicesException(
          ServicesFailureType.invalidResponse,
          'Unexpected response format from services API.',
        );
      }
      return SalonService.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: create a new salon service.
  Future<SalonService> createService({
    required String stylistId,
    required ServiceCategory category,
    required String name,
    String? description,
    required double price,
    required int durationMinutes,
    int pointsReward = 0,
    bool isActive = true,
  }) async {
    try {
      final trimmedDesc = description?.trim();
      final payload = <String, dynamic>{
        'stylist_id': stylistId,
        'category': category.apiValue,
        'name': name.trim(),
        if (trimmedDesc != null && trimmedDesc.isNotEmpty)
          'description': trimmedDesc,
        'price': price,
        'duration_minutes': durationMinutes,
        'points_reward': pointsReward,
        'is_active': isActive,
      };
      final res = await _api.post('/services', data: payload);
      return _parseServiceMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: update an existing service. Only non-null fields are sent.
  Future<SalonService> updateService(
    String id, {
    String? stylistId,
    ServiceCategory? category,
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    int? pointsReward,
    bool? isActive,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (stylistId != null) payload['stylist_id'] = stylistId;
      if (category != null) payload['category'] = category.apiValue;
      if (name != null) payload['name'] = name.trim();
      if (description != null) {
        final trimmed = description.trim();
        payload['description'] = trimmed.isEmpty ? null : trimmed;
      }
      if (price != null) payload['price'] = price;
      if (durationMinutes != null) payload['duration_minutes'] = durationMinutes;
      if (pointsReward != null) payload['points_reward'] = pointsReward;
      if (isActive != null) payload['is_active'] = isActive;

      final res = await _api.patch('/services/$id', data: payload);
      return _parseServiceMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: deactivate a service (`DELETE /services/:id`).
  Future<SalonService> deactivateService(String id) async {
    try {
      final res = await _api.delete('/services/$id');
      return _parseServiceMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  SalonService _parseServiceMap(dynamic data) {
    if (data is! Map) {
      throw const ServicesException(
        ServicesFailureType.invalidResponse,
        'Unexpected response format from services API.',
      );
    }
    return SalonService.fromJson(Map<String, dynamic>.from(data));
  }

  ServicesException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const ServicesException(
        ServicesFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 404:
        return ServicesException(ServicesFailureType.notFound, message);
      case 400:
        return ServicesException(ServicesFailureType.validation, message);
      default:
        return ServicesException(ServicesFailureType.unknown, message);
    }
  }

  String _extractMessage(dynamic data) {
    if (data is Map) {
      final m = data['message'];
      if (m is String && m.isNotEmpty) return m;
      if (m is List && m.isNotEmpty) return m.join('\n');
      final err = data['error'];
      if (err is String && err.isNotEmpty) return err;
    }
    return 'Something went wrong. Please try again.';
  }
}