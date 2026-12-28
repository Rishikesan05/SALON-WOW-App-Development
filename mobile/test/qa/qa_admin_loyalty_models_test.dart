import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';

void main() {
  group('QA — AdminLoyaltyTier, AdminCustomerSummary & AdminLoyaltyQuery', () {
    test('parses loyalty tiers and defaults unknown values to silver', () {
      expect(AdminLoyaltyTier.fromApi('GOLD'), AdminLoyaltyTier.gold);
      expect(AdminLoyaltyTier.fromApi('platinum'), AdminLoyaltyTier.platinum);
      expect(AdminLoyaltyTier.fromApi('UNKNOWN'), AdminLoyaltyTier.silver);
      expect(AdminLoyaltyTier.gold.apiValue, 'GOLD');
      expect(AdminLoyaltyTier.platinum.label, 'Platinum');
    });

    test('AdminCustomerSummary parses camelCase/snake_case keys and copyWith preserves data', () {
      final c = AdminCustomerSummary.fromJson({
        'id': 'u-9',
        'fullName': 'Kasun Silva',
        'email': 'kasun@gmail.com',
        'phone': '+94771234567',
        'loyaltyPoints': '520',
        'loyaltyTier': 'GOLD',
        'aiCredits': 3,
      });
      expect(c.userId, 'u-9');
      expect(c.loyaltyPoints, 520);
      expect(c.aiCredits, 3);

      final upgraded = c.copyWith(loyaltyPoints: 1600, loyaltyTier: AdminLoyaltyTier.platinum);
      expect(upgraded.loyaltyPoints, 1600);
      expect(upgraded.loyaltyTier, AdminLoyaltyTier.platinum);
      expect(upgraded.fullName, 'Kasun Silva');
    });

    test('AdminLoyaltyQuery builds trimmed params and clearTier resets tier filter', () {
      const q = AdminLoyaltyQuery(search: '  dilani  ', tier: AdminLoyaltyTier.gold);
      expect(q.toQueryParams(), {'search': 'dilani', 'loyalty_tier': 'GOLD'});
      final cleared = q.copyWith(clearTier: true);
      expect(cleared.tier, isNull);
      expect(cleared.toQueryParams(), {'search': 'dilani'});
    });
  });
}
