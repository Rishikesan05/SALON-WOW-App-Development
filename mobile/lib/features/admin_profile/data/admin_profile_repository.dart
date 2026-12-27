import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'admin_profile_models.dart';

/// Repository for Admin salon configuration and account security endpoints.
class AdminProfileRepository {
  final ApiClient _apiClient;

  AdminProfileRepository(this._apiClient);

  Future<SalonSettingsModel> fetchSalonSettings() async {
    try {
      final response = await _apiClient.get('/salon/settings');
      final payload = _extractMap(response.data);
      return SalonSettingsModel.fromJson(payload);
    } on DioException catch (e) {
      throw AdminProfileException(_errorMessage(e, 'Unable to load salon settings.'));
    }
  }

  Future<SalonSettingsModel> updateSalonSettings(SalonSettingsModel settings) async {
    try {
      final response = await _apiClient.patch(
        '/salon/settings',
        data: settings.toUpdateJson(),
      );
      final payload = _extractMap(response.data);
      return SalonSettingsModel.fromJson(payload);
    } on DioException catch (e) {
      throw AdminProfileException(_errorMessage(e, 'Unable to update salon settings.'));
    }
  }

  Future<void> updateAdminProfile({
    String? fullName,
    String? cityLocation,
  }) async {
    try {
      await _apiClient.patch(
        '/users/profile',
        data: {
          if (fullName != null && fullName.trim().isNotEmpty)
            'full_name': fullName.trim(),
          if (cityLocation != null && cityLocation.trim().isNotEmpty)
            'city_location': cityLocation.trim(),
        },
      );
    } on DioException catch (e) {
      throw AdminProfileException(_errorMessage(e, 'Unable to update admin profile.'));
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiClient.patch(
        '/users/change-password',
        data: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );
    } on DioException catch (e) {
      throw AdminProfileException(_errorMessage(e, 'Unable to change password.'));
    }
  }

  Map<String, dynamic> _extractMap(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      if (raw['data'] is Map<String, dynamic>) {
        return raw['data'] as Map<String, dynamic>;
      }
      return raw;
    }
    throw const AdminProfileException('Unexpected server response format.');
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
