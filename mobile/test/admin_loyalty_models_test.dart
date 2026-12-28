import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';

void main() {
  group('AdminLoyaltyTier', () {
    test('parses valid API strings and falls back to silver', () {
      expect(AdminLoyaltyTier.fromApi('GOLD'), AdminLoyaltyTier.gold);
      expect(AdminLoyaltyTier.fromApi('platinum'), AdminLoyaltyTier.platinum);
      expect(AdminLoyaltyTier.fromApi('SILVER'), AdminLoyaltyTier.silver);
      expect(AdminLoyaltyTier.fromApi(null), AdminLoyaltyTier.silver);
      expect(AdminLoyaltyTier.fromApi('unknown'), AdminLoyaltyTier.silver);
    });

    test('exposes uppercase apiValue and readable labels', () {
      expect(AdminLoyaltyTier.silver.apiValue, 'SILVER');
      expect(AdminLoyaltyTier.silver.label, 'Silver');
      expect(AdminLoyaltyTier.gold.apiValue, 'GOLD');
      expect(AdminLoyaltyTier.gold.label, 'Gold');
      expect(AdminLoyaltyTier.platinum.apiValue, 'PLATINUM');
      expect(AdminLoyaltyTier.platinum.label, 'Platinum');
    });
  });

  group('AdminCustomerSummary', () {
    test('fromJson parses snake_case backend payloads', () {
      final customer = AdminCustomerSummary.fromJson({
        'user_id': 'u-101',
        'full_name': 'Dilani Perera',
        'email': 'dilani@example.com',
        'phone': '+94772345678',
        'gender': 'FEMALE',
        'city_location': 'Colombo',
        'loyalty_points': 650,
        'loyalty_tier': 'GOLD',
        'ai_credits': 3,
      });

      expect(customer.userId, 'u-101');
      expect(customer.fullName, 'Dilani Perera');
      expect(customer.email, 'dilani@example.com');
      expect(customer.phone, '+94772345678');
      expect(customer.gender, 'FEMALE');
      expect(customer.cityLocation, 'Colombo');
      expect(customer.loyaltyPoints, 650);
      expect(customer.loyaltyTier, AdminLoyaltyTier.gold);
      expect(customer.aiCredits, 3);
    });

    test('copyWith updates points and tier cleanly', () {
      final base = AdminCustomerSummary.fromJson({
        'user_id': 'u-102',
        'full_name': 'Kasun Silva',
        'loyalty_points': 100,
        'loyalty_tier': 'SILVER',
      });

      final updated = base.copyWith(
        loyaltyPoints: 1200,
        loyaltyTier: AdminLoyaltyTier.platinum,
      );

      expect(updated.userId, 'u-102');
      expect(updated.fullName, 'Kasun Silva');
      expect(updated.loyaltyPoints, 1200);
      expect(updated.loyaltyTier, AdminLoyaltyTier.platinum);
    });
  });

  group('AdminLoyaltyQuery', () {
    test('toQueryParams omits blank search and supports clearTier', () {
      const base = AdminLoyaltyQuery(
        search: '  Dilani ',
        tier: AdminLoyaltyTier.gold,
      );

      expect(base.toQueryParams(), {
        'search': 'Dilani',
        'loyalty_tier': 'GOLD',
      });

      final cleared = base.copyWith(search: '', clearTier: true);
      expect(cleared.toQueryParams(), isEmpty);
    });
  });
}
