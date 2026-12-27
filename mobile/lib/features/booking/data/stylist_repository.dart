import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import 'stylist_model.dart';
import 'time_slot_model.dart';

/// Repository responsible for fetching active stylists from the NestJS API.
class StylistRepository {
  final ApiClient _apiClient;

  StylistRepository(this._apiClient);

  /// Fetches all active stylists from `GET /stylists?status=ACTIVE`.
  Future<List<Stylist>> fetchActiveStylists({String? gender}) async {
    try {
      final params = <String, dynamic>{'status': 'ACTIVE'};
      if (gender != null && gender.trim().isNotEmpty) {
        params['gender'] = gender.trim().toUpperCase();
      }
      final response = await _apiClient.get(
        ApiConstants.stylists,
        queryParams: params,
      );
      final data = response.data;
      if (data is! List) {
        throw const FormatException('Unexpected response from stylists API.');
      }
      return data
          .whereType<Map>()
          .map((item) => Stylist.fromJson(Map<String, dynamic>.from(item)))
          .where((stylist) => stylist.isActive)
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  /// Fetches real-time 30-minute time slots for a stylist on a given date.
  Future<List<TimeSlot>> fetchAvailabilityByDate({
    required String stylistId,
    required DateTime date,
    int durationMinutes = 30,
  }) async {
    try {
      final dateYmd = '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      final response = await _apiClient.get(
        ApiConstants.stylistAvailability(stylistId),
        queryParams: <String, dynamic>{
          'date': dateYmd,
          'duration_minutes': durationMinutes,
        },
      );
      final data = response.data;
      final rawSlots = data is Map ? data['slots'] : null;
      if (rawSlots is! List) {
        return const <TimeSlot>[];
      }
      return rawSlots
          .whereType<Map>()
          .map((item) => TimeSlot.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  String _mapError(DioException e) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    if (e.response?.statusCode == null) {
      return "Can't reach the server. Check your connection and try again.";
    }
    return 'Unable to load stylists. Please try again.';
  }
}
