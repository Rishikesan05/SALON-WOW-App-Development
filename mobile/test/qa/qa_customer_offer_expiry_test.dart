import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';

void main() {
  group('QA — CustomerOffer expiry formatting & days remaining', () {
    final now = DateTime(2026, 12, 28, 10, 0);

    test('handles null expiry as No expiry / null days', () {
      expect(formatOfferValidUntil(null, now: now), 'No expiry');
      expect(offerDaysRemaining(null, now: now), isNull);
    });

    test('handles past expiry as Expired / 0 days', () {
      final past = DateTime(2026, 12, 26, 10, 0);
      expect(formatOfferValidUntil(past, now: now), 'Expired');
      expect(offerDaysRemaining(past, now: now), 0);
    });

    test('handles same-day expiry as Valid till today / 0 days', () {
      final today = DateTime(2026, 12, 28, 20, 0);
      expect(formatOfferValidUntil(today, now: now), 'Valid till today');
      expect(offerDaysRemaining(today, now: now), 0);
    });

    test('formats future dates with short month name and accurate remaining days', () {
      final future = DateTime(2027, 1, 7, 10, 0);
      expect(formatOfferValidUntil(future, now: now), 'Valid till 7 Jan 2027');
      expect(offerDaysRemaining(future, now: now), 10);
    });
  });
}
