import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/admin_profile/application/admin_profile_providers.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_repository.dart';
import 'package:salon_wow/features/admin_profile/presentation/admin_profile_screen.dart';
import 'package:salon_wow/features/admin_profile/presentation/admin_salon_settings_screen.dart';

class _FakeAdminProfileRepository extends AdminProfileRepository {
  SalonSettingsModel current;
  int updateCalls = 0;

  _FakeAdminProfileRepository({SalonSettingsModel? initial})
      : current = initial ??
            const SalonSettingsModel(
              salonId: 'salon-1',
              name: 'Salon WOW',
              phone: '+94771234567',
              address: 'Pambahinna, Ratnapura',
              city: 'Belihuloya',
              opensAt: '09:00',
              closesAt: '19:00',
            ),
        super(ApiClient());

  @override
  Future<SalonSettingsModel> fetchSalonSettings() async => current;

  @override
  Future<SalonSettingsModel> updateSalonSettings(
      SalonSettingsModel settings) async {
    updateCalls++;
    current = settings;
    return current;
  }
}

void main() {
  test('SalonSettingsModel parses ISO timestamps into HH:mm cleanly', () {
    final model = SalonSettingsModel.fromJson({
      'salon_id': 's-1',
      'name': 'Salon WOW',
      'phone': '+94771234567',
      'address': 'Pambahinna',
      'city': 'Belihuloya',
      'opens_at': '1970-01-01T09:00:00.000Z',
      'closes_at': '1970-01-01T19:30:00.000Z',
    });
    expect(model.opensAt, '09:00');
    expect(model.closesAt, '19:30');
    expect(model.toUpdateJson()['opens_at'], '09:00');
  });

  testWidgets('AdminProfileScreen renders hub tiles and opens Salon Settings',
      (tester) async {
    final fakeRepo = _FakeAdminProfileRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          adminProfileRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const MaterialApp(home: AdminProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Admin Profile'), findsOneWidget);
    expect(find.text('Salon Settings & Working Hours'), findsOneWidget);

    await tester.tap(find.byKey(const Key('admin_profile_salon_settings_tile')));
    await tester.pumpAndSettle();

    expect(find.byType(AdminSalonSettingsScreen), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('salon_closes_field')),
      '20:00',
    );
    await tester.tap(find.byKey(const Key('save_salon_settings_button')));
    await tester.pumpAndSettle();

    expect(fakeRepo.updateCalls, 1);
    expect(fakeRepo.current.closesAt, '20:00');
  });

  testWidgets('AdminPolicyEditorScreen updates policy text cleanly',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AdminPolicyEditorScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Booking & Cancellation Policy'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit_policy_policy-booking')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('policy_body_input')),
      'Cancellations are free up to 3 hours before appointment time.',
    );
    await tester.tap(find.byKey(const Key('save_policy_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Cancellations are free up to 3 hours before appointment time.'),
      findsOneWidget,
    );
  });
}
