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
