import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';

void main() {
  group('QA — OfferStatus & OfferTargetTier enums', () {
    test('OfferStatus maps API values and labels with active fallback', () {
      expect(OfferStatus.fromApiValue('ACTIVE'), OfferStatus.active);
      expect(OfferStatus.fromApiValue('  expired '), OfferStatus.expired);
      expect(OfferStatus.expired.label, 'Deactivated');
      expect(OfferStatus.fromApiValue('unknown'), OfferStatus.active);
    });

    test('OfferTargetTier maps all tiers case-insensitively with ALL fallback', () {
      expect(OfferTargetTier.fromApiValue('ALL'), OfferTargetTier.all);
      expect(OfferTargetTier.fromApiValue('silver'), OfferTargetTier.silver);
      expect(OfferTargetTier.fromApiValue('Gold'), OfferTargetTier.gold);
      expect(OfferTargetTier.fromApiValue('PLATINUM'), OfferTargetTier.platinum);
      expect(OfferTargetTier.fromApiValue(null), OfferTargetTier.all);
    });
  });
}
