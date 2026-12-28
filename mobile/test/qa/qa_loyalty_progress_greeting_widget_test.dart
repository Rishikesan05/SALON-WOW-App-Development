import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/home/presentation/widgets/home_top_sections.dart';

void main() {
  group('QA — LoyaltyProgress & greetingForNow boundary matrix', () {
    test('sweeps Silver, Gold, and Platinum thresholds accurately', () {
      final s0 = LoyaltyProgress.fromPoints(0);
      expect(s0.tierLabel, 'Silver');
      expect(s0.nextTierLabel, 'Gold');
      expect(s0.pointsToNext, 500);
      expect(s0.progress, 0.0);

      final s499 = LoyaltyProgress.fromPoints(499);
      expect(s499.tierLabel, 'Silver');
      expect(s499.pointsToNext, 1);

      final g500 = LoyaltyProgress.fromPoints(500);
      expect(g500.tierLabel, 'Gold');
      expect(g500.nextTierLabel, 'Platinum');
      expect(g500.pointsToNext, 1000);
      expect(g500.progress, 0.0);

      final p1500 = LoyaltyProgress.fromPoints(1500);
      expect(p1500.tierLabel, 'Platinum');
      expect(p1500.nextTierLabel, isNull);
      expect(p1500.pointsToNext, 0);
      expect(p1500.progress, 1.0);
    });

    test('greetingForNow maps all 24 hour buckets to the correct greeting', () {
      for (var h = 0; h < 24; h++) {
        final greeting = greetingForNow(DateTime(2026, 12, 28, h));
        if (h < 12) {
          expect(greeting, 'Good morning', reason: 'hour=$h');
        } else if (h < 17) {
          expect(greeting, 'Good afternoon', reason: 'hour=$h');
        } else {
          expect(greeting, 'Good evening', reason: 'hour=$h');
        }
      }
    });
  });
}
