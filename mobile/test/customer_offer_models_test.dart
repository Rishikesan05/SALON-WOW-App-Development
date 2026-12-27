import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

void main() {
  group('CustomerOffer', () {
    test('fromJson parses full snake_case payload', () {
      final offer = CustomerOffer.fromJson({
        'id': 'offer-1',
        'title': 'Glow Hair Package',
        'description': 'Wash, cut and style.',
        'service_name': 'Hair Styling',
        'tier': 'platinum',
        'discount_percent': 20,
        'cash_price': '4800',
        'wow_points': 800,
      });

      expect(offer.id, 'offer-1');
      expect(offer.title, 'Glow Hair Package');
      expect(offer.description, 'Wash, cut and style.');
      expect(offer.serviceName, 'Hair Styling');
      expect(offer.tier, OfferTier.platinum);
      expect(offer.discountPercent, 20);
      expect(offer.cashPrice, 4800);
      expect(offer.wowPoints, 800);
    });

    test('fromJson parses gold tier', () {
      final offer = CustomerOffer.fromJson({
        'id': 'offer-2',
        'title': 'Gold Member Special',
        'description': 'Exclusive treatment for Gold members.',
        'service_name': 'Keratin Treatment',
        'tier': 'gold',
        'discount_percent': 15,
        'cash_price': 6500,
        'wow_points': 1000,
      });

      expect(offer.tier, OfferTier.gold);
      expect(offer.cashPrice, 6500);
    });

    test('fromJson accepts numeric cash_price as int', () {
      final offer = CustomerOffer.fromJson({
        'id': 'offer-3',
        'title': 'Silver Sunday Saver',
        'description': 'Weekend discount for Silver members.',
        'service_name': 'Haircut',
        'tier': 'silver',
        'discount_percent': 10,
        'cash_price': 2700,
        'wow_points': 400,
      });

      expect(offer.cashPrice, 2700);
      expect(offer.discountPercent, 10);
    });
  });

  group('OfferTier', () {
    test('known tiers are distinct', () {
      expect(OfferTier.silver, isNot(OfferTier.gold));
      expect(OfferTier.gold, isNot(OfferTier.platinum));
    });
  });
}