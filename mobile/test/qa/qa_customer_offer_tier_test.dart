import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

void main() {
  group('QA — OfferTier enum parsing & labels', () {
    test('maps API strings case-insensitively with all fallback', () {
      expect(OfferTier.fromApi('SILVER'), OfferTier.silver);
      expect(OfferTier.fromApi('gold'), OfferTier.gold);
      expect(OfferTier.fromApi('Platinum'), OfferTier.platinum);
      expect(OfferTier.fromApi('ALL'), OfferTier.all);
      expect(OfferTier.fromApi(null), OfferTier.all);
      expect(OfferTier.fromApi('DIAMOND'), OfferTier.all);
    });

    test('capitalizes UI labels cleanly', () {
      expect(OfferTier.all.label, 'All');
      expect(OfferTier.silver.label, 'Silver');
      expect(OfferTier.gold.label, 'Gold');
      expect(OfferTier.platinum.label, 'Platinum');
    });
  });
}
