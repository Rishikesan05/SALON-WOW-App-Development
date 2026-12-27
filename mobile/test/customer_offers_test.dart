import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/application/customer_offers_providers.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offers_repository.dart';
import 'package:salon_wow/features/customer_offers/presentation/customer_offers_screens.dart';
import 'package:salon_wow/core/network/api_client.dart';

class _FakeOffersRepository extends CustomerOffersRepository {
  _FakeOffersRepository() : super(ApiClient());

  @override
  Future<List<CustomerOffer>> fetchOffers({OfferTier? tier, String? query}) async {
    return [
      const CustomerOffer(
        id: 'offer-1',
        title: 'Glow Hair Package',
        description: 'Wash, cut and style.',
        serviceName: 'Hair Styling',
        tier: OfferTier.gold,
        discountPercent: 20,
        cashPrice: 4800,
        wowPoints: 800,
      ),
    ];
  }

  @override
  Future<CustomerOffer?> fetchOffer(String id) async {
    return const CustomerOffer(
      id: 'offer-1',
      title: 'Glow Hair Package',
      description: 'Wash, cut and style.',
      serviceName: 'Hair Styling',
      tier: OfferTier.gold,
      discountPercent: 20,
      cashPrice: 4800,
      wowPoints: 800,
    );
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

  testWidgets('CustomerOffersScreen renders offers and details',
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
  });
}
