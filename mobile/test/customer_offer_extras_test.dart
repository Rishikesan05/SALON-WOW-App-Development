import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

void main() {
  group('CustomerOfferCategory classification', () {
    test('packages for bundle/package/combo keywords', () {
      const offer = CustomerOffer(
        id: 'o-1',
        title: 'Haircut + Scalp Ritual Bundle',
        description: 'Precision haircut with herbal detox',
        serviceName: 'Haircut',
        tier: OfferTier.all,
        discountPercent: 15,
        cashPrice: 4675,
        wowPoints: 500,
      );
      expect(offer.category, CustomerOfferCategory.packages);
    });

    test('seasonal for time-bound keywords', () {
      const offer = CustomerOffer(
        id: 'o-2',
        title: 'Midweek Scalp & Style',
        description: 'Organic detox with styling haircut',
        serviceName: 'Scalp Ritual',
        tier: OfferTier.all,
        discountPercent: 15,
        cashPrice: 4675,
        wowPoints: 500,
      );
      expect(offer.category, CustomerOfferCategory.seasonal);
    });

    test('discounts for generic discount offers', () {
      const offer = CustomerOffer(
        id: 'o-3',
        title: 'New Guest Welcome',
        description: '15% off on your first visit',
        serviceName: 'First Service',
        tier: OfferTier.all,
        discountPercent: 15,
        cashPrice: 1700,
        wowPoints: 200,
      );
      expect(offer.category, CustomerOfferCategory.discounts);
    });
  });

  group('CustomerOffer original price and savings', () {
    test('computes original and savings for a 15% discount', () {
      const offer = CustomerOffer(
        id: 'o-1',
        title: 'Offer',
        description: '',
        serviceName: '',
        tier: OfferTier.all,
        discountPercent: 15,
        cashPrice: 4675,
        wowPoints: 0,
      );
      expect(offer.originalPrice, closeTo(5500, 0.01));
      expect(offer.savingsAmount, closeTo(825, 0.01));
    });

    test('original equals cash when no discount', () {
      const offer = CustomerOffer(
        id: 'o-2',
        title: 'Offer',
        description: '',
        serviceName: '',
        tier: OfferTier.all,
        discountPercent: 0,
        cashPrice: 2500,
        wowPoints: 0,
      );
      expect(offer.originalPrice, 2500);
      expect(offer.savingsAmount, 0);
    });

    test('original equals cash when discount is invalid', () {
      const offer = CustomerOffer(
        id: 'o-3',
        title: 'Offer',
        description: '',
        serviceName: '',
        tier: OfferTier.all,
        discountPercent: 120,
        cashPrice: 1000,
        wowPoints: 0,
      );
      expect(offer.originalPrice, 1000);
      expect(offer.savingsAmount, 0);
    });
  });

  group('Offer date helpers', () {
    test('formatOfferValidUntil returns readable date', () {
      final now = DateTime(2026, 12, 28);
      expect(
        formatOfferValidUntil(DateTime(2027, 10, 15), now: now),
        'Valid till 15 Oct 2027',
      );
    });

    test('formatOfferValidUntil handles today and expiry', () {
      final now = DateTime(2026, 12, 28);
      expect(
        formatOfferValidUntil(DateTime(2026, 12, 28), now: now),
        'Valid till today',
      );
      expect(
        formatOfferValidUntil(DateTime(2026, 12, 1), now: now),
        'Expired',
      );
      expect(formatOfferValidUntil(null), 'No expiry');
    });

    test('offerDaysRemaining returns remaining days', () {
      final now = DateTime(2026, 12, 28);
      expect(offerDaysRemaining(DateTime(2027, 1, 4), now: now), 7);
      expect(offerDaysRemaining(DateTime(2026, 12, 1), now: now), 0);
      expect(offerDaysRemaining(null), isNull);
    });
  });

  group('CustomerOfferStylist parsing', () {
    test('parses nested stylist payload', () {
      final offer = CustomerOffer.fromJson({
        'offer_id': 'o-1',
        'title': 'Midweek Scalp & Style',
        'description': 'Organic detox ritual',
        'cash_price': 4675,
        'discount_percent': 15,
        'wow_points': 500,
        'valid_until': '2027-10-15',
        'target_tier': 'ALL',
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Elena Vance',
          'gender': 'FEMALE',
          'title': 'Master Stylist',
        },
      });
      expect(offer.stylist?.name, 'Elena Vance');
      expect(offer.stylist?.title, 'Master Stylist');
    });
  });
}