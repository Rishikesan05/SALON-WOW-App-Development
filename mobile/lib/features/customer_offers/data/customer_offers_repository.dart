import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'customer_offer_models.dart';

class CustomerOffersRepository {
  final ApiClient _apiClient;
  CustomerOffersRepository(this._apiClient);

  Future<List<CustomerOffer>> fetchOffers({OfferTier? tier, String? query}) async {
    try {
      final response = await _apiClient.get(
        '/offers',
        queryParams: {
          if (tier != null && tier != OfferTier.all) 'tier': tier.name,
          if (query != null && query.trim().isNotEmpty) 'search': query.trim(),
        },
      );
      return _extractList(response.data)
          .whereType<Map>()
          .map((item) => CustomerOffer.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } on DioException catch (error) {
      throw CustomerOffersException(_message(error, 'Unable to load offers.'));
    }
  }

  Future<CustomerOffer?> fetchOffer(String id) async {
    try {
      final response = await _apiClient.get('/offers/$id');
      final data = response.data;
      if (data is Map) {
        return CustomerOffer.fromJson(Map<String, dynamic>.from(data));
      }
      return null;
    } on DioException catch (error) {
      throw CustomerOffersException(
        _message(error, 'Unable to load offer details.'),
      );
    }
  }

  List<dynamic> _extractList(dynamic raw) {
    if (raw is List) return raw;
    if (raw is Map) {
      for (final key in const ['data', 'items', 'offers']) {
        if (raw[key] is List) return raw[key] as List<dynamic>;
      }
      if (raw['data'] is Map) {
        final data = raw['data'] as Map;
        for (final key in const ['items', 'offers']) {
          if (data[key] is List) return data[key] as List<dynamic>;
        }
      }
    }
    return const [];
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
