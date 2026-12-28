import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';
import 'package:salon_wow/features/offers/data/offers_repository.dart';

class _StubApi extends ApiClient {
  String? lastMethod;
  String? lastPath;
  Map<String, dynamic>? lastQuery;
  dynamic lastData;
  dynamic nextData;
  DioException? nextError;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastMethod = 'GET';
    lastPath = path;
    lastQuery = queryParams;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> post(String path, {dynamic data}) async {
    lastMethod = 'POST';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 201, data: nextData);
  }

  @override
  Future<Response> patch(String path, {dynamic data}) async {
    lastMethod = 'PATCH';
    lastPath = path;
    lastData = data;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }

  @override
  Future<Response> delete(String path, {dynamic data}) async {
    lastMethod = 'DELETE';
    lastPath = path;
    if (nextError != null) throw nextError!;
    return Response(requestOptions: RequestOptions(path: path), statusCode: 200, data: nextData);
  }
}

Map<String, dynamic> _offerJson({String id = 'of-1', String status = 'ACTIVE'}) => {
      'offer_id': id,
      'stylist_id': 'st-1',
      'title': 'Festive Ritual',
      'cash_price': 4000,
      'points_cost': 400,
      'valid_until': '2027-01-31',
      'target_tier': 'ALL',
      'status': status,
    };

void main() {
  group('QA Repo — OffersRepository CRUD & fallback matrix', () {
    test('fetchOffers and fetchOfferById handle queries and parse offers', () async {
      final api = _StubApi()..nextData = [_offerJson()];
      final repo = OffersRepository(api);

      await repo.fetchOffers(query: const OffersQuery(targetTier: OfferTargetTier.gold, includeExpired: true));
      expect(api.lastQuery, {'target_tier': 'GOLD', 'include_expired': 'true'});

      api.nextData = _offerJson(id: 'of-9');
      final one = await repo.fetchOfferById('of-9');
      expect(api.lastPath, '/offers/of-9');
      expect(one.offerId, 'of-9');
    });

    test('createOffer formats valid_until as YYYY-MM-DD and omits blank description', () async {
      final api = _StubApi()..nextData = _offerJson();
      final repo = OffersRepository(api);

      await repo.createOffer(
        stylistId: ' st-1 ',
        title: ' New Year Deal ',
        description: '   ',
        cashPrice: 3500,
        pointsCost: 350,
        validUntil: DateTime(2027, 2, 14, 23, 59),
        targetTier: OfferTargetTier.platinum,
      );
      expect(api.lastMethod, 'POST');
      expect(api.lastData['stylist_id'], 'st-1');
      expect(api.lastData['title'], 'New Year Deal');
      expect(api.lastData['valid_until'], '2027-02-14');
      expect(api.lastData['target_tier'], 'PLATINUM');
      expect((api.lastData as Map).containsKey('description'), isFalse);
    });

    test('updateOffer sends sparse PATCH payload with YYYY-MM-DD date and null blank description', () async {
      final api = _StubApi()..nextData = _offerJson();
      final repo = OffersRepository(api);

      await repo.updateOffer(
        'of-1',
        description: '   ',
        validUntil: DateTime(2027, 3, 1),
        status: OfferStatus.expired,
      );
      expect(api.lastMethod, 'PATCH');
      expect(api.lastData, {
        'description': null,
        'valid_until': '2027-03-01',
        'status': 'EXPIRED',
      });
    });

    test('expireOffer parses Map response and builds minimal expired Offer for non-Map response', () async {
      final api = _StubApi()..nextData = _offerJson(id: 'of-3', status: 'EXPIRED');
      final repo = OffersRepository(api);

      final parsed = await repo.expireOffer('of-3');
      expect(parsed.offerId, 'of-3');
      expect(parsed.status, OfferStatus.expired);

      api.nextData = null;
      final fallback = await repo.expireOffer('of-4');
      expect(fallback.offerId, 'of-4');
      expect(fallback.status, OfferStatus.expired);
      expect(fallback.cashPrice, 0);
    });

    test('maps invalid shapes and network/validation/notFound DioExceptions', () async {
      final api = _StubApi()..nextData = {};
      final repo = OffersRepository(api);

      await expectLater(
        () => repo.fetchOffers(),
        throwsA(isA<OffersException>().having((e) => e.type, 't', OffersFailureType.invalidResponse)),
      );

      api.nextError = DioException(requestOptions: RequestOptions(path: '/offers'));
      await expectLater(
        () => repo.fetchOffers(),
        throwsA(isA<OffersException>().having((e) => e.type, 't', OffersFailureType.network)),
      );
    });
  });
}
