import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

CustomerOffer _offer(String title, [String desc = '']) => CustomerOffer(
      id: 'o',
      title: title,
      description: desc,
      serviceName: 'Service',
      tier: OfferTier.all,
      discountPercent: 10,
      cashPrice: 1000,
      wowPoints: 100,
    );

void main() {
  group('QA — CustomerOffer.category classification precedence', () {
    test('seasonal keywords take precedence over package keywords', () {
      expect(
        _offer('Midweek Scalp & Style', 'Organic detox ritual package').category,
        CustomerOfferCategory.seasonal,
      );
      expect(_offer('Christmas Combo').category, CustomerOfferCategory.seasonal);
      expect(_offer('New Year Bundle').category, CustomerOfferCategory.seasonal);
      expect(_offer('Weekend Ritual').category, CustomerOfferCategory.seasonal);
      expect(_offer('Autumn Glow').category, CustomerOfferCategory.seasonal);
    });

    test('package keywords classify non-seasonal bundles as packages', () {
      expect(_offer('Bridal Package').category, CustomerOfferCategory.packages);
      expect(_offer('Grooming Bundle').category, CustomerOfferCategory.packages);
      expect(_offer('2-in-1 Cut & Wash').category, CustomerOfferCategory.packages);
      expect(_offer('Keratin Ritual').category, CustomerOfferCategory.packages);
    });

    test('falls back to discounts for plain promotional titles', () {
      expect(_offer('Student 15% Off').category, CustomerOfferCategory.discounts);
      expect(_offer('First Visit Deal').category, CustomerOfferCategory.discounts);
    });
  });
}
