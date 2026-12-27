import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'admin_appointment_models.dart';

/// Talks to admin `/appointments` endpoints and maps failures to
/// [AdminAppointmentsException].
class AdminAppointmentsRepository {
  final ApiClient _api;

  AdminAppointmentsRepository(this._api);

  Future<AdminDashboardSummary> fetchDashboardSummary() async {
    try {
      final res = await _api.get('/appointments/dashboard');
      final data = res.data;
      if (data is! Map) {
        throw const AdminAppointmentsException(
          AdminAppointmentsFailureType.invalidResponse,
          'Unexpected response format from dashboard API.',
        );
      }
      return AdminDashboardSummary.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<AdminAppointmentsPage> fetchAppointments({
    AdminAppointmentsQuery? query,
  }) async {
    try {
      final params = (query ?? const AdminAppointmentsQuery()).toQueryParams();
      final res = await _api.get(
        '/appointments',
        queryParams: params,
      );
      final data = res.data;
      if (data is! Map) {
        throw const AdminAppointmentsException(
          AdminAppointmentsFailureType.invalidResponse,
          'Unexpected response format from appointments API.',
        );
      }
      return AdminAppointmentsPage.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<AdminAppointment> fetchAppointmentById(String id) async {
    try {
      final res = await _api.get('/appointments/$id');
      final data = res.data;
      if (data is! Map) {
        throw const AdminAppointmentsException(
          AdminAppointmentsFailureType.invalidResponse,
          'Unexpected response format from appointment API.',
        );
      }
      return AdminAppointment.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: confirm a PENDING appointment.
  Future<AdminAppointment> confirmAppointment(String id) async {
    try {
      final res = await _api.patch('/appointments/$id/confirm');
      return _parseAppointmentMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: reject a PENDING appointment with an optional reason.
  Future<AdminAppointment> rejectAppointment(
    String id, {
    String? reason,
  }) async {
    try {
      final trimmed = reason?.trim();
      final res = await _api.patch(
        '/appointments/$id/reject',
        data: {
          if (trimmed != null && trimmed.isNotEmpty) 'reason': trimmed,
        },
      );
      return _parseAppointmentMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: mark a CONFIRMED appointment as COMPLETED.
  Future<AdminAppointment> completeAppointment(String id) async {
    try {
      final res = await _api.patch('/appointments/$id/complete');
      return _parseAppointmentMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  AdminAppointment _parseAppointmentMap(dynamic data) {
    if (data is! Map) {
      throw const AdminAppointmentsException(
        AdminAppointmentsFailureType.invalidResponse,
        'Unexpected response format from appointment API.',
      );
    }
    return AdminAppointment.fromJson(Map<String, dynamic>.from(data));
  }

  AdminAppointmentsException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const AdminAppointmentsException(
        AdminAppointmentsFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 404:
        return AdminAppointmentsException(
          AdminAppointmentsFailureType.notFound,
          message,
        );
      case 400:
      case 403:
        return AdminAppointmentsException(
          AdminAppointmentsFailureType.validation,
          message,
        );
      case 409:
        return AdminAppointmentsException(
          AdminAppointmentsFailureType.conflict,
          message,
        );
      default:
        return AdminAppointmentsException(
          AdminAppointmentsFailureType.unknown,
          message,
        );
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