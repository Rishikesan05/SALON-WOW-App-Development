import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';

void main() {
  group('QA — Offer.fromJson & OfferStylist', () {
    test('parses complete offer payload including string prices and nested stylist', () {
      final offer = Offer.fromJson({
        'offer_id': 'of-1',
        'stylist_id': 'st-2',
        'title': 'Gold Hair Spa',
        'description': '  Relaxing ritual  ',
        'cash_price': '4500.50',
        'points_cost': '450',
        'valid_until': '2027-06-30T00:00:00.000Z',
        'target_tier': 'GOLD',
        'status': 'EXPIRED',
        'stylist': {
          'stylist_id': 'st-2',
          'name': 'Mrs. Pubudu',
          'gender': 'FEMALE',
          'title': 'Senior Stylist',
        },
      });

      expect(offer.cashPrice, 4500.5);
      expect(offer.pointsCost, 450);
      expect(offer.description, 'Relaxing ritual');
      expect(offer.targetTier, OfferTargetTier.gold);
      expect(offer.status, OfferStatus.expired);
      expect(offer.stylist?.name, 'Mrs. Pubudu');
    });

    test('handles blank description and invalid numbers safely', () {
      final offer = Offer.fromJson({
        'description': '   ',
        'cash_price': 'abc',
        'points_cost': null,
      });
      expect(offer.description, isNull);
      expect(offer.cashPrice, 0.0);
      expect(offer.pointsCost, 0);
      expect(offer.stylist, isNull);
    });
  });
}
