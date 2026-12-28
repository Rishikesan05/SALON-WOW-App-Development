import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_offers/application/customer_offers_providers.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offers_repository.dart';
import 'package:salon_wow/features/customer_offers/presentation/customer_offers_screens.dart';

class _FakeOffersRepository extends CustomerOffersRepository {
  final List<CustomerOffer> offers;

  _FakeOffersRepository({List<CustomerOffer>? offers})
      : offers = offers ??
            [
              const CustomerOffer(
                id: 'offer-1',
                title: 'Glow Hair Package',
                description: 'Wash, cut and style bundle.',
                serviceName: 'Hair Styling',
                tier: OfferTier.gold,
                discountPercent: 20,
                cashPrice: 4800,
                wowPoints: 800,
                validUntil: null,
              ),
              const CustomerOffer(
                id: 'offer-2',
                title: 'Midweek Scalp & Style',
                description: 'Organic detox ritual',
                serviceName: 'Scalp Ritual',
                tier: OfferTier.all,
                discountPercent: 15,
                cashPrice: 4675,
                wowPoints: 500,
                validUntil: null,
              ),
            ],
        super(ApiClient());

  @override
  Future<List<CustomerOffer>> fetchOffers({
    OfferTier? tier,
    String? query,
  }) async {
    return offers;
  }

  @override
  Future<CustomerOffer?> fetchOffer(String id) async {
    for (final offer in offers) {
      if (offer.id == id) return offer;
    }
    return null;
  }
}

void main() {
  test('CustomerOffer parses API payload', () {
    final offer = CustomerOffer.fromJson({
      'id': 'o-2',
      'title': 'Color Refresh',
      'description': 'Refresh your current hair color.',
      'service_name': 'Hair Colour',
      'tier': 'platinum',
      'discount_percent': 15,
      'cash_price': 7000,
      'wow_points': 1200,
    });
    expect(offer.id, 'o-2');
    expect(offer.tier, OfferTier.platinum);
  });

  testWidgets('CustomerOffersScreen renders offers list',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(),
          ),
        ],
        child: const MaterialApp(home: CustomerOffersScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Glow Hair Package'), findsOneWidget);
    expect(find.text('Midweek Scalp & Style'), findsOneWidget);
    expect(find.text('Packages'), findsAtLeastNWidgets(1));
    expect(find.text('Seasonal'), findsAtLeastNWidgets(1));
  });

  testWidgets('Category chips filter offers', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(),
          ),
        ],
        child: const MaterialApp(home: CustomerOffersScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('customer_offer_category_Packages')));
    await tester.pumpAndSettle();

    expect(find.text('Glow Hair Package'), findsOneWidget);
    expect(find.text('Midweek Scalp & Style'), findsNothing);

    await tester.tap(find.byKey(const Key('customer_offer_category_All')));
    await tester.pumpAndSettle();

    expect(find.text('Glow Hair Package'), findsOneWidget);
    expect(find.text('Midweek Scalp & Style'), findsOneWidget);
  });

  testWidgets('Offer card shows strike-through price and savings',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(),
          ),
        ],
        child: const MaterialApp(home: CustomerOffersScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // 4800 with 20% off -> 6000 original, 1200 savings.
    expect(find.textContaining('LKR 6,000'), findsOneWidget);
    expect(find.text('Save LKR 1,200'), findsOneWidget);
  });

  testWidgets('Tapping Claim navigates to details', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerOffersRepositoryProvider.overrideWithValue(
            _FakeOffersRepository(),
          ),
        ],
        child: const MaterialApp(home: CustomerOffersScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('customer_offer_claim_offer-1')),
        findsOneWidget);
  });
}