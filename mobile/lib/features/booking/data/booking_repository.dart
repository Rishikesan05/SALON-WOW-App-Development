import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'booking_models.dart';

/// Repository talking to `/stylists` availability and `/appointments` endpoints.
class BookingRepository {
  final ApiClient _apiClient;

  BookingRepository(this._apiClient);

  /// Fetches real-time 30m time slots for a stylist (or gender-matched floor
  /// stylist) on `YYYY-MM-DD`.
  Future<StylistDayAvailability> fetchAvailability(
    AvailabilityRequest request,
  ) async {
    try {
      final hasUuid = _looksLikeUuid(request.stylistId);
      final Response response;
      if (hasUuid) {
        response = await _apiClient.get(
          '/stylists/${request.stylistId}/availability',
          queryParams: <String, dynamic>{
            'date': request.dateYmd,
            'duration_minutes': request.durationMinutes,
          },
        );
      } else {
        response = await _apiClient.get(
          '/stylists/slots/check',
          queryParams: <String, dynamic>{
            'date': request.dateYmd,
            'duration_minutes': request.durationMinutes,
            'gender': request.fallbackGender.apiValue,
          },
        );
      }

      final payload = _unwrapMap(response.data);
      return StylistDayAvailability.fromJson(payload);
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  /// Submits a new customer appointment (`POST /appointments`).
  Future<CustomerAppointment> createAppointment(BookingDraft draft) async {
    try {
      final response = await _apiClient.post(
        '/appointments',
        data: draft.toCreateJson(),
      );
      final payload = _unwrapMap(response.data);
      return CustomerAppointment.fromJson(
        payload,
        fallbackService: draft.service,
      );
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  /// Fetches the signed-in customer's appointments (`GET /appointments/my`).
  Future<List<CustomerAppointment>> fetchMyAppointments() async {
    try {
      final response = await _apiClient.get('/appointments/my');
      final raw = response.data;
      List<dynamic> list = const <dynamic>[];
      if (raw is List) {
        list = raw;
      } else if (raw is Map) {
        final items = raw['items'] ?? raw['data'];
        if (items is List) {
          list = items;
        }
      }
      return list
          .whereType<Map>()
          .map(
            (item) => CustomerAppointment.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList();
    } on DioException catch (error) {
      throw _mapDioError(error);
    }
  }

  bool _looksLikeUuid(String value) {
    return RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(value.trim());
  }

  Map<String, dynamic> _unwrapMap(dynamic raw) {
    if (raw is Map) {
      if (raw['data'] is Map && !raw.containsKey('appointment_id') && !raw.containsKey('slots')) {
        return Map<String, dynamic>.from(raw['data'] as Map);
      }
      return Map<String, dynamic>.from(raw);
    }
    throw const BookingException(
      BookingFailureType.unknown,
      'Unexpected response from the server.',
    );
  }

  BookingException _mapDioError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.connectionError) {
      return const BookingException(
        BookingFailureType.network,
        'Can\'t reach the server. Check your connection and try again.',
      );
    }

    final statusCode = error.response?.statusCode;
    final serverMessage = _extractMessage(error.response?.data);

    if (statusCode == 401) {
      return BookingException(
        BookingFailureType.unauthorized,
        serverMessage ?? 'Please log in to confirm your appointment.',
      );
    }
    if (statusCode == 409) {
      return BookingException(
        BookingFailureType.conflict,
        serverMessage ??
            'This time slot was just taken. Please pick another slot.',
      );
    }
    if (statusCode == 404) {
      return BookingException(
        BookingFailureType.notFound,
        serverMessage ?? 'Selected service or stylist is unavailable.',
      );
    }
    if (statusCode == 400 || statusCode == 422) {
      return BookingException(
        BookingFailureType.validation,
        serverMessage ?? 'Please verify your booking date and time slot.',
      );
    }

    return BookingException(
      BookingFailureType.unknown,
      serverMessage ?? 'Unable to complete booking right now. Please retry.',
    );
  }

  String? _extractMessage(dynamic data) {
    if (data is Map) {
      final msg = data['message'];
      if (msg is String && msg.trim().isNotEmpty) return msg.trim();
      if (msg is List && msg.isNotEmpty) return '${msg.first}'.trim();
    }
    return null;
  }
}
