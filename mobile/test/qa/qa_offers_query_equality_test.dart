import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';

void main() {
  group('QA — OffersQuery & OffersException', () {
    test('omits include_expired when false or null, emits when true', () {
      expect(const OffersQuery(includeExpired: false).toQueryParams(), isEmpty);
      expect(
        const OffersQuery(
          status: OfferStatus.active,
          targetTier: OfferTargetTier.platinum,
          includeExpired: true,
        ).toQueryParams(),
        {
          'status': 'ACTIVE',
          'target_tier': 'PLATINUM',
          'include_expired': 'true',
        },
      );
    });

    test('value equality and hashCode match for identical OffersQuery instances', () {
      const a = OffersQuery(status: OfferStatus.active, targetTier: OfferTargetTier.gold);
      const b = OffersQuery(status: OfferStatus.active, targetTier: OfferTargetTier.gold);
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('OffersException formats failure type and message', () {
      const ex = OffersException(OffersFailureType.invalidResponse, 'Bad JSON');
      expect(ex.toString(), contains('invalidResponse'));
      expect(ex.toString(), contains('Bad JSON'));
    });
  });
}
