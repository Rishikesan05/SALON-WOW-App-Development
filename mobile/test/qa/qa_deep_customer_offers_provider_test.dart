import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_offers/application/customer_offers_providers.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offers_repository.dart';

class _StubOffersApiClient extends ApiClient {
  dynamic nextData;
  DioException? nextError;
  String? lastPath;
  Map<String, dynamic>? lastQuery;

  @override
  Future<Response> get(String path, {Map<String, dynamic>? queryParams}) async {
    lastPath = path;
    lastQuery = queryParams;
    if (nextError != null) throw nextError!;
    return Response(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: nextData,
    );
  }
}

class _FakeOffersRepository extends CustomerOffersRepository {
  final List<CustomerOffer> items;
  final Object? failure;

  _FakeOffersRepository(this.items, {this.failure}) : super(ApiClient());

  @override
  Future<List<CustomerOffer>> fetchOffers({OfferTier? tier, String? query}) async {
    if (failure != null) throw failure!;
    return items.where((o) {
      final tierOk = tier == null || tier == OfferTier.all || o.tier == tier;
      final q = (query ?? '').trim().toLowerCase();
      final queryOk = q.isEmpty ||
          o.title.toLowerCase().contains(q) ||
          o.description.toLowerCase().contains(q);
      return tierOk && queryOk;
    }).toList();
  }

  @override
  Future<CustomerOffer?> fetchOffer(String id) async {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }
}

void main() {
  final sampleOffers = [
    const CustomerOffer(
      id: 'o1',
      title: 'Midweek Scalp Detox',
      description: 'Organic ritual',
      serviceName: 'Scalp Spa',
      tier: OfferTier.all,
      discountPercent: 15,
      cashPrice: 3400,
      wowPoints: 340,
    ),
    const CustomerOffer(
      id: 'o2',
      title: 'Bridal Glow Package',
      description: 'Full hair & styling bundle',
      serviceName: 'Bridal Suite',
      tier: OfferTier.platinum,
      discountPercent: 25,
      cashPrice: 15000,
      wowPoints: 1500,
    ),
    const CustomerOffer(
      id: 'o3',
      title: 'Student Haircut 10% Off',
      description: 'Valid Mon-Thu',
      serviceName: 'Haircut',
      tier: OfferTier.silver,
      discountPercent: 10,
      cashPrice: 1800,
      wowPoints: 180,
    ),
  ];

  group('QA Deep — CustomerOffersRepository envelope & error matrix', () {
    test('extracts lists from raw array, data, items, offers, and nested data.items', () async {
      final api = _StubOffersApiClient();
      final repo = CustomerOffersRepository(api);
      final row = {'id': 'x1', 'title': 'Deal', 'cash_price': 1000};

      for (final shape in [
        [row],
        {'data': [row]},
        {'items': [row]},
        {'offers': [row]},
        {'data': {'items': [row]}},
        {'data': {'offers': [row]}},
      ]) {
        api.nextData = shape;
        final result = await repo.fetchOffers();
        expect(result.length, 1);
        expect(result.first.id, 'x1');
      }
    });

    test('filters non-Map elements and handles unexpected payload shapes', () async {
      final api = _StubOffersApiClient()
        ..nextData = [
          {'id': 'ok', 'title': 'Valid'},
          'bad',
          123,
          null,
        ];
      final repo = CustomerOffersRepository(api);
      final result = await repo.fetchOffers();
      expect(result.length, 1);
      expect(result.first.id, 'ok');

      api.nextData = 'unexpected-string';
      expect(await repo.fetchOffers(), isEmpty);
    });

    test('sends tier and trimmed search query only when active', () async {
      final api = _StubOffersApiClient()..nextData = const [];
      final repo = CustomerOffersRepository(api);

      await repo.fetchOffers(tier: OfferTier.all, query: '   ');
      expect(api.lastPath, '/offers');
      expect(api.lastQuery, isEmpty);

      await repo.fetchOffers(tier: OfferTier.gold, query: '  bridal  ');
      expect(api.lastQuery, {'tier': 'gold', 'search': 'bridal'});
    });

    test('fetchOffer returns parsed offer or null for non-Map response', () async {
      final api = _StubOffersApiClient()..nextData = {'id': 'd1', 'title': 'VIP'};
      final repo = CustomerOffersRepository(api);
      final offer = await repo.fetchOffer('d1');
      expect(api.lastPath, '/offers/d1');
      expect(offer?.title, 'VIP');

      api.nextData = const [];
      expect(await repo.fetchOffer('d1'), isNull);
    });

    test('maps DioException string, list, and missing messages to CustomerOffersException', () async {
      final api = _StubOffersApiClient();
      final repo = CustomerOffersRepository(api);

      api.nextError = DioException(
        requestOptions: RequestOptions(path: '/offers'),
        response: Response(
          requestOptions: RequestOptions(path: '/offers'),
          statusCode: 500,
          data: {'message': 'Database busy'},
        ),
      );
      expect(
        () => repo.fetchOffers(),
        throwsA(isA<CustomerOffersException>().having((e) => e.message, 'msg', 'Database busy')),
      );

      api.nextError = DioException(
        requestOptions: RequestOptions(path: '/offers'),
        response: Response(
          requestOptions: RequestOptions(path: '/offers'),
          statusCode: 400,
          data: {'message': ['First validation error', 'Second error']},
        ),
      );
      expect(
        () => repo.fetchOffers(),
        throwsA(isA<CustomerOffersException>().having((e) => e.message, 'msg', 'First validation error')),
      );

      api.nextError = DioException(requestOptions: RequestOptions(path: '/offers/missing'));
      expect(
        () => repo.fetchOffer('missing'),
        throwsA(
          isA<CustomerOffersException>().having(
            (e) => e.message,
            'msg',
            'Unable to load offer details.',
          ),
        ),
      );
    });
  });

  group('QA Deep — CustomerOffers Riverpod providers', () {
    test('filters reactively by category tab, tier, and search query', () async {
      final container = ProviderContainer(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(sampleOffers),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Load all offers
      final all = await container.read(customerOffersProvider.future);
      expect(all.length, 3);
      expect(container.read(filteredCustomerOffersProvider).value?.length, 3);

      // Seasonal tab
      container.read(customerOfferCategoryFilterProvider.notifier).state =
          CustomerOfferCategory.seasonal;
      expect(
        container.read(filteredCustomerOffersProvider).value?.map((o) => o.id),
        ['o1'],
      );

      // Packages tab
      container.read(customerOfferCategoryFilterProvider.notifier).state =
          CustomerOfferCategory.packages;
      expect(
        container.read(filteredCustomerOffersProvider).value?.map((o) => o.id),
        ['o2'],
      );

      // Discounts tab
      container.read(customerOfferCategoryFilterProvider.notifier).state =
          CustomerOfferCategory.discounts;
      expect(
        container.read(filteredCustomerOffersProvider).value?.map((o) => o.id),
        ['o3'],
      );

      // Clear category and filter by tier
      container.read(customerOfferCategoryFilterProvider.notifier).state = null;
      container.read(customerOfferTierProvider.notifier).state = OfferTier.platinum;
      final plat = await container.read(customerOffersProvider.future);
      expect(plat.map((o) => o.id), ['o2']);

      // Search query
      container.read(customerOfferTierProvider.notifier).state = OfferTier.all;
      container.read(customerOfferSearchProvider.notifier).state = 'student';
      final searched = await container.read(customerOffersProvider.future);
      expect(searched.map((o) => o.id), ['o3']);
    });

    test('customerOfferDetailProvider resolves matching offer or null', () async {
      final container = ProviderContainer(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(sampleOffers),
          ),
        ],
      );
      addTearDown(container.dispose);

      final found = await container.read(customerOfferDetailProvider('o2').future);
      final missing = await container.read(customerOfferDetailProvider('nope').future);
      expect(found?.title, 'Bridal Glow Package');
      expect(missing, isNull);
    });

    test('propagates repository failure through customerOffersProvider', () async {
      final container = ProviderContainer(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(
              sampleOffers,
              failure: const CustomerOffersException('Offline'),
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        () => container.read(customerOffersProvider.future),
        throwsA(isA<CustomerOffersException>()),
      );
    });
  });
}
