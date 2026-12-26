import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'stylist_models.dart';

/// Talks to the NestJS `/stylists` endpoints and maps failures to [StylistsException].
class StylistsRepository {
  final ApiClient _api;

  StylistsRepository(this._api);

  Future<List<StylistProfile>> fetchStylists({StylistsQuery? query}) async {
    try {
      final queryParams = query?.toQueryParams();
      final res = await _api.get(
        '/stylists',
        queryParams:
            queryParams != null && queryParams.isNotEmpty ? queryParams : null,
      );
      final data = res.data;
      if (data is! List) {
        throw const StylistsException(
          StylistsFailureType.invalidResponse,
          'Unexpected response format from stylists API.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw const StylistsException(
            StylistsFailureType.invalidResponse,
            'Unexpected stylist item format from stylists API.',
          );
        }
        return StylistProfile.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<StylistProfile> fetchStylistById(String id) async {
    try {
      final res = await _api.get('/stylists/$id');
      final data = res.data;
      if (data is! Map) {
        throw const StylistsException(
          StylistsFailureType.invalidResponse,
          'Unexpected response format from stylists API.',
        );
      }
      return StylistProfile.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: create a new stylist.
  Future<StylistProfile> createStylist({
    required String name,
    required StylistGender gender,
    required String title,
    required String specialization,
    required int experienceYears,
    StylistStatus status = StylistStatus.active,
  }) async {
    try {
      final payload = <String, dynamic>{
        'name': name.trim(),
        'gender': gender.apiValue,
        'title': title.trim(),
        'specialization': specialization.trim(),
        'experience_years': experienceYears,
        'status': status.apiValue,
      };
      final res = await _api.post('/stylists', data: payload);
      return _parseStylistMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: update an existing stylist. Only non-null fields are sent.
  Future<StylistProfile> updateStylist(
    String id, {
    String? name,
    StylistGender? gender,
    String? title,
    String? specialization,
    int? experienceYears,
    StylistStatus? status,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (name != null) payload['name'] = name.trim();
      if (gender != null) payload['gender'] = gender.apiValue;
      if (title != null) payload['title'] = title.trim();
      if (specialization != null) {
        payload['specialization'] = specialization.trim();
      }
      if (experienceYears != null) {
        payload['experience_years'] = experienceYears;
      }
      if (status != null) payload['status'] = status.apiValue;

      final res = await _api.patch('/stylists/$id', data: payload);
      return _parseStylistMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  StylistProfile _parseStylistMap(dynamic data) {
    if (data is! Map) {
      throw const StylistsException(
        StylistsFailureType.invalidResponse,
        'Unexpected response format from stylists API.',
      );
    }
    return StylistProfile.fromJson(Map<String, dynamic>.from(data));
  }

  StylistsException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const StylistsException(
        StylistsFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 404:
        return StylistsException(StylistsFailureType.notFound, message);
      case 400:
        return StylistsException(StylistsFailureType.validation, message);
      default:
        return StylistsException(StylistsFailureType.unknown, message);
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