import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

CustomerOffer _offer({required num discount, required num cash}) => CustomerOffer(
      id: 'o',
      title: 'Deal',
      description: '',
      serviceName: 'Svc',
      tier: OfferTier.all,
      discountPercent: discount,
      cashPrice: cash,
      wowPoints: 100,
    );

void main() {
  group('QA — CustomerOffer pricing & savings math', () {
    test('reconstructs original price and savings accurately for standard discounts', () {
      final offer = _offer(discount: 20, cash: 1600);
      expect(offer.originalPrice, 2000.0);
      expect(offer.savingsAmount, 400.0);

      final fifteen = _offer(discount: 15, cash: 1700);
      expect(fifteen.originalPrice, 2000.0);
      expect(fifteen.savingsAmount, 300.0);
    });

    test('handles 0%, negative, 100%, and >100% discount boundaries without dividing by zero', () {
      for (final bad in [0, -10, 100, 150]) {
        final offer = _offer(discount: bad, cash: 2500);
        expect(offer.originalPrice, 2500.0, reason: 'Discount: $bad');
        expect(offer.savingsAmount, 0.0, reason: 'Discount: $bad');
      }
    });

    test('handles zero cash price safely', () {
      final offer = _offer(discount: 25, cash: 0);
      expect(offer.originalPrice, 0.0);
      expect(offer.savingsAmount, 0.0);
    });
  });
}
