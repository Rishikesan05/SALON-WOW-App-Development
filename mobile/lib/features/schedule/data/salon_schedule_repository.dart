import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'schedule_block_models.dart';

/// Talks to the NestJS `/salon/schedule-blocks` endpoints and maps failures
/// to [ScheduleException].
class SalonScheduleRepository {
  final ApiClient _api;

  SalonScheduleRepository(this._api);

  Future<List<ScheduleBlock>> fetchScheduleBlocks({
    String? from,
    String? to,
    String? stylistId,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (from != null && from.trim().isNotEmpty) params['from'] = from.trim();
      if (to != null && to.trim().isNotEmpty) params['to'] = to.trim();
      if (stylistId != null && stylistId.trim().isNotEmpty) {
        params['stylist_id'] = stylistId.trim();
      }

      final res = await _api.get(
        '/salon/schedule-blocks',
        queryParams: params.isEmpty ? null : params,
      );
      final data = res.data;
      if (data is! List) {
        throw const ScheduleException(
          ScheduleFailureType.invalidResponse,
          'Unexpected response format from schedule blocks API.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw const ScheduleException(
            ScheduleFailureType.invalidResponse,
            'Unexpected schedule block item format from API.',
          );
        }
        return ScheduleBlock.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<ScheduleBlock> createScheduleBlock({
    String? stylistId,
    required String title,
    String? reason,
    required DateTime startTime,
    required DateTime endTime,
    bool isFullDay = false,
  }) async {
    try {
      final trimmedStylist = stylistId?.trim();
      final trimmedReason = reason?.trim();
      final payload = <String, dynamic>{
        if (trimmedStylist != null && trimmedStylist.isNotEmpty)
          'stylist_id': trimmedStylist,
        'title': title.trim(),
        if (trimmedReason != null && trimmedReason.isNotEmpty)
          'reason': trimmedReason,
        'start_time': startTime.toUtc().toIso8601String(),
        'end_time': endTime.toUtc().toIso8601String(),
        'is_full_day': isFullDay,
      };

      final res = await _api.post('/salon/schedule-blocks', data: payload);
      final data = res.data;
      if (data is! Map) {
        throw const ScheduleException(
          ScheduleFailureType.invalidResponse,
          'Unexpected response format from schedule blocks API.',
        );
      }
      return ScheduleBlock.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<void> removeScheduleBlock(String blockId) async {
    try {
      await _api.delete('/salon/schedule-blocks/$blockId');
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  ScheduleException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const ScheduleException(
        ScheduleFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 404:
        return ScheduleException(ScheduleFailureType.notFound, message);
      case 400:
        return ScheduleException(ScheduleFailureType.validation, message);
      default:
        return ScheduleException(ScheduleFailureType.unknown, message);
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