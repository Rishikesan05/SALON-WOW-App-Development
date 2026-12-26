import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import 'offer_models.dart';

/// Talks to the NestJS `/offers` endpoints and maps failures to [OffersException].
class OffersRepository {
  final ApiClient _api;

  OffersRepository(this._api);

  Future<List<Offer>> fetchOffers({OffersQuery? query}) async {
    try {
      final queryParams = query?.toQueryParams();
      final res = await _api.get(
        '/offers',
        queryParams:
            queryParams != null && queryParams.isNotEmpty ? queryParams : null,
      );
      final data = res.data;
      if (data is! List) {
        throw const OffersException(
          OffersFailureType.invalidResponse,
          'Unexpected response format from offers API.',
        );
      }

      return data.map((item) {
        if (item is! Map) {
          throw const OffersException(
            OffersFailureType.invalidResponse,
            'Unexpected offer item format from offers API.',
          );
        }
        return Offer.fromJson(Map<String, dynamic>.from(item));
      }).toList();
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<Offer> fetchOfferById(String id) async {
    try {
      final res = await _api.get('/offers/$id');
      final data = res.data;
      if (data is! Map) {
        throw const OffersException(
          OffersFailureType.invalidResponse,
          'Unexpected response format from offers API.',
        );
      }
      return Offer.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: create a new offer.
  Future<Offer> createOffer({
    required String stylistId,
    required String title,
    String? description,
    required double cashPrice,
    required int pointsCost,
    required DateTime validUntil,
    OfferTargetTier targetTier = OfferTargetTier.all,
    OfferStatus status = OfferStatus.active,
  }) async {
    try {
      final trimmedDesc = description?.trim();
      final payload = <String, dynamic>{
        'stylist_id': stylistId.trim(),
        'title': title.trim(),
        if (trimmedDesc != null && trimmedDesc.isNotEmpty)
          'description': trimmedDesc,
        'cash_price': cashPrice,
        'points_cost': pointsCost,
        'valid_until': validUntil.toIso8601String().split('T').first,
        'target_tier': targetTier.apiValue,
        'status': status.apiValue,
      };
      final res = await _api.post('/offers', data: payload);
      return _parseOfferMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: update an existing offer. Only non-null fields are sent.
  Future<Offer> updateOffer(
    String id, {
    String? stylistId,
    String? title,
    String? description,
    double? cashPrice,
    int? pointsCost,
    DateTime? validUntil,
    OfferTargetTier? targetTier,
    OfferStatus? status,
  }) async {
    try {
      final payload = <String, dynamic>{};
      if (stylistId != null) payload['stylist_id'] = stylistId.trim();
      if (title != null) payload['title'] = title.trim();
      if (description != null) {
        final trimmed = description.trim();
        payload['description'] = trimmed.isEmpty ? null : trimmed;
      }
      if (cashPrice != null) payload['cash_price'] = cashPrice;
      if (pointsCost != null) payload['points_cost'] = pointsCost;
      if (validUntil != null) {
        payload['valid_until'] = validUntil.toIso8601String().split('T').first;
      }
      if (targetTier != null) payload['target_tier'] = targetTier.apiValue;
      if (status != null) payload['status'] = status.apiValue;

      final res = await _api.patch('/offers/$id', data: payload);
      return _parseOfferMap(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  /// Admin: deactivate/expire an offer (`DELETE /offers/:id`).
  Future<Offer> expireOffer(String id) async {
    try {
      final res = await _api.delete('/offers/$id');
      final data = res.data;
      if (data is Map) {
        return Offer.fromJson(Map<String, dynamic>.from(data));
      }
      // Some backend paths return the offer without `stylist`; fall back to minimal parse.
      return Offer(
        offerId: id,
        stylistId: '',
        title: '',
        cashPrice: 0,
        pointsCost: 0,
        validUntil: DateTime.now(),
        status: OfferStatus.expired,
      );
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Offer _parseOfferMap(dynamic data) {
    if (data is! Map) {
      throw const OffersException(
        OffersFailureType.invalidResponse,
        'Unexpected response format from offers API.',
      );
    }
    return Offer.fromJson(Map<String, dynamic>.from(data));
  }

  OffersException _map(DioException e) {
    final status = e.response?.statusCode;
    final message = _extractMessage(e.response?.data);

    if (status == null) {
      return const OffersException(
        OffersFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    }
    switch (status) {
      case 404:
        return OffersException(OffersFailureType.notFound, message);
      case 400:
        return OffersException(OffersFailureType.validation, message);
      default:
        return OffersException(OffersFailureType.unknown, message);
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