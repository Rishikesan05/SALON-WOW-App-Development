import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

void main() {
  group('QA — CustomerOffer.fromJson envelope & alias keys', () {
    test('unwraps nested data envelope and supports alternate key names', () {
      final offer = CustomerOffer.fromJson({
        'data': {
          'offer_id': 'o-42',
          'name': 'Midweek Refresh',
          'description': 'Clean cut',
          'serviceName': 'Haircut',
          'eligible_tier': 'PLATINUM',
          'discount_percent': '20',
          'cash_price': '1600',
          'points_cost': 160,
          'expires_at': '2027-01-15T00:00:00Z',
          'stylist': {
            'stylist_id': 'st-1',
            'name': 'Mr. Pubudu',
            'gender': 'MALE',
            'title': 'Lead',
          },
        },
      });

      expect(offer.id, 'o-42');
      expect(offer.title, 'Midweek Refresh');
      expect(offer.serviceName, 'Haircut');
      expect(offer.tier, OfferTier.platinum);
      expect(offer.discountPercent, 20);
      expect(offer.cashPrice, 1600);
      expect(offer.wowPoints, 160);
      expect(offer.validUntil, isNotNull);
      expect(offer.stylist?.name, 'Mr. Pubudu');
    });

    test('prefers wow_points over points_cost when both are present', () {
      final offer = CustomerOffer.fromJson({
        'wow_points': 250,
        'points_cost': 100,
      });
      expect(offer.wowPoints, 250);
    });
  });
}
