import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'ai_recommend_models.dart';

class AiRecommendRepository {
  final ApiClient _apiClient;
  AiRecommendRepository(this._apiClient);

  Future<SalonDetails> fetchSalonSettings() async {
    try {
      final response = await _apiClient.get('/salon/settings');
      if (response.data is Map) {
        return SalonDetails.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );
      }
      return const SalonDetails();
    } on DioException catch (error) {
      throw AiRecommendException(_message(error, 'Unable to load salon details.'));
    }
  }

  Future<List<AiRecommendation>> analyzePhoto({
    required String faceShape,
  }) async {
    try {
      final response = await _apiClient.post(
        '/ai/hair-recommend',
        data: {'face_shape': faceShape},
      );
      final raw = response.data;
      final list = raw is Map
          ? (raw['data'] is List
              ? raw['data'] as List
              : raw['recommendations'] is List
                  ? raw['recommendations'] as List
                  : const <dynamic>[])
          : raw is List
              ? raw
              : const <dynamic>[];
      return list
          .whereType<Map>()
          .map((item) =>
              AiRecommendation.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException catch (error) {
      throw AiRecommendException(
        _message(error, 'Unable to analyze this photo.'),
      );
    }
  }

  Future<void> consumeCredit() async {
    try {
      await _apiClient.post('/users/ai-credits/consume');
    } on DioException catch (error) {
      throw AiRecommendException(
        _message(error, 'Unable to consume AI credit.'),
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
