import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_loyalty/application/admin_loyalty_providers.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_repository.dart';
import 'package:salon_wow/features/admin_loyalty/presentation/admin_wow_points_screen.dart';

class _FakeAdminLoyaltyRepository extends AdminLoyaltyRepository {
  List<AdminCustomerSummary> customers;
  int adjustCalls = 0;

  _FakeAdminLoyaltyRepository()
      : customers = const [
          AdminCustomerSummary(
            userId: 'u-1',
            fullName: 'Nimal Perera',
            email: 'nimal@gmail.com',
            phone: '+94771112222',
            gender: 'MALE',
            cityLocation: 'Belihuloya',
            loyaltyPoints: 150,
            loyaltyTier: AdminLoyaltyTier.silver,
          ),
          AdminCustomerSummary(
            userId: 'u-2',
            fullName: 'Kavindi Silva',
            email: 'kavindi@gmail.com',
            phone: '+94773334444',
            gender: 'FEMALE',
            cityLocation: 'Pambahinna',
            loyaltyPoints: 620,
            loyaltyTier: AdminLoyaltyTier.gold,
          ),
        ],
        super(ApiClient());

  @override
  Future<List<AdminCustomerSummary>> fetchCustomers({
    AdminLoyaltyQuery query = const AdminLoyaltyQuery(),
  }) async {
    return customers.where((c) {
      if (query.tier != null && c.loyaltyTier != query.tier) return false;
      if (query.search.trim().isNotEmpty) {
        final q = query.search.trim().toLowerCase();
        if (!c.fullName.toLowerCase().contains(q) &&
            !c.email.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Future<AdminCustomerSummary> adjustLoyaltyPoints({
    required String userId,
    required int pointsDelta,
    String? reason,
  }) async {
    adjustCalls++;
    final idx = customers.indexWhere((c) => c.userId == userId);
    final updated = customers[idx].copyWith(
      loyaltyPoints: customers[idx].loyaltyPoints + pointsDelta,
    );
    customers = [
      for (final c in customers) c.userId == userId ? updated : c,
    ];
    return updated;
  }
}

void main() {
  test('AdminCustomerSummary parses snake_case API payload accurately', () {
    final c = AdminCustomerSummary.fromJson({
      'user_id': 'u-99',
      'full_name': 'S. Rishikesan',
      'email': 'rishi@gmail.com',
      'phone': '+94770001111',
      'gender': 'MALE',
      'city_location': 'Belihuloya',
      'loyalty_points': 840,
      'loyalty_tier': 'PLATINUM',
    });
    expect(c.loyaltyTier, AdminLoyaltyTier.platinum);
    expect(c.loyaltyPoints, 840);
  });

  testWidgets('AdminWowPointsScreen filters by tier and adjusts customer points',
      (tester) async {
    final fakeRepo = _FakeAdminLoyaltyRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminLoyaltyRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const MaterialApp(home: AdminWowPointsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nimal Perera'), findsOneWidget);
    expect(find.text('Kavindi Silva'), findsOneWidget);

    await tester.tap(find.byKey(const Key('loyalty_tier_chip_gold')));
    await tester.pumpAndSettle();
    expect(find.text('Kavindi Silva'), findsOneWidget);
    expect(find.text('Nimal Perera'), findsNothing);

    await tester.tap(find.byKey(const Key('adjust_points_u-2')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('points_delta_input')), '100');
    await tester.enterText(
      find.byKey(const Key('points_reason_input')),
      'Holiday bonus',
    );
    await tester.tap(find.byKey(const Key('confirm_points_adjustment_button')));
    await tester.pumpAndSettle();

    expect(fakeRepo.adjustCalls, 1);
    expect(find.text('720 WOW Points'), findsOneWidget);
  });
}
