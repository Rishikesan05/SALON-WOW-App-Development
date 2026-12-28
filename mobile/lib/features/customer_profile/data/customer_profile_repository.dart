import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'customer_profile_models.dart';

class CustomerProfileRepository {
  final ApiClient _apiClient;
  CustomerProfileRepository(this._apiClient);

  Future<CustomerProfile> fetchProfile() async {
    try {
      final response = await _apiClient.get('/users/profile');
      if (response.data is Map) {
        return CustomerProfile.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return const CustomerProfile();
    } on DioException catch (error) {
      throw CustomerProfileException(_message(error, 'Unable to load profile.'));
    }
  }

  Future<CustomerProfile> updateProfile({
    required String name,
    required String phone,
    required String email,
    String? location,
    String? gender,
  }) async {
    try {
      final response = await _apiClient.patch(
        '/users/profile',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'email': email.trim(),
          if (location != null) 'location': location.trim(),
          if (gender != null) 'gender': gender.trim(),
        },
      );
      if (response.data is Map) {
        return CustomerProfile.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return CustomerProfile(
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        location: location?.trim() ?? 'Pambahinna, Belihuloya',
        gender: gender?.trim() ?? 'Male',
      );
    } on DioException catch (error) {
      throw CustomerProfileException(_message(error, 'Unable to update profile.'));
    }
  }

  Future<void> deleteAccount({required String password}) async {
    try {
      await _apiClient.delete(
        '/users/profile',
        data: {'password': password},
      );
    } on DioException catch (error) {
      throw CustomerProfileException(
        _message(error, 'Unable to delete account. Please verify your password.'),
      );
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
    } on DioException catch (error) {
      throw CustomerProfileException(
        _message(error, 'Unable to change password.'),
      );
    }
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
