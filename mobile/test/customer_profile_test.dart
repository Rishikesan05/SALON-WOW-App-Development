import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/features/customer_profile/application/customer_profile_providers.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_repository.dart';
import 'package:salon_wow/features/customer_profile/presentation/customer_profile_screens.dart';

class _FakeProfileRepository extends CustomerProfileRepository {
  _FakeProfileRepository() : super(ApiClient());

  @override
  Future<CustomerProfile> fetchProfile() async {
    return const CustomerProfile(
      id: 'u-1',
      name: 'Kasun Perera',
      phone: '+94 77 123 4567',
      email: 'kasun.perera@example.com',
      location: 'Pambahinna, Belihuloya',
      gender: 'Male',
      tier: 'Silver Member',
      wowPoints: 240,
      aiCredits: 2,
      completedBookings: 8,
      lastStylistName: 'Nirmali F.',
      lastServiceSummary: 'Architectural Fade • 14 Mar',
    );
  }

  @override
  Future<CustomerProfile> updateProfile({
    required String name,
    required String phone,
    required String email,
    String? location,
    String? gender,
  }) async {
    return CustomerProfile(
      name: name,
      phone: phone,
      email: email,
      location: location ?? 'Pambahinna, Belihuloya',
      gender: gender ?? 'Male',
    );
  }

  @override
  Future<void> deleteAccount({required String password}) async {}
}

Widget _wrapWithProviders(Widget child) {
  return ProviderScope(
    overrides: [
      customerProfileRepositoryProvider.overrideWithValue(
        _FakeProfileRepository(),
      ),
    ],
    child: MaterialApp(home: child),
  );
}

void main() {
  test('CustomerProfile parses extended API payload and initials', () {
    final profile = CustomerProfile.fromJson({
      'user_id': 'u-9',
      'name': 'Kasun Perera',
      'phone': '0711234567',
      'wow_points': 1450,
      'ai_credits': 8,
      'location': 'Colombo 07',
      'gender': 'Male',
    });
    expect(profile.id, 'u-9');
    expect(profile.wowPoints, 1450);
    expect(profile.aiCredits, 8);
    expect(profile.tier, 'Black Tier');
    expect(profile.location, 'Colombo 07');
    expect(profile.initials, 'KP');
  });

  test('CustomerPreferences copyWith updates toggles', () {
    const prefs = CustomerPreferences();
    final updated = prefs.copyWith(
      language: 'සිංහල',
      offersPromotions: true,
      syncCalendar: false,
    );
    expect(updated.language, 'සිංහල');
    expect(updated.offersPromotions, isTrue);
    expect(updated.syncCalendar, isFalse);
  });

  testWidgets('CustomerProfileScreen (Screen 28) renders key sections',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const CustomerProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsWidgets);
    expect(find.text('Kasun Perera'), findsOneWidget);
    expect(find.text('240'), findsOneWidget);
    expect(find.text('WOW POINTS'), findsOneWidget);
    expect(find.text('AI CREDITS'), findsOneWidget);
    expect(find.text('Rebook'), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Settings & Preferences'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
  });

  testWidgets('CustomerProfileScreen opens LogoutConfirmationSheet (Screen 33)',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const CustomerProfileScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('profile_logout_button')),
      200,
    );
    await tester.tap(find.byKey(const Key('profile_logout_button')));
    await tester.pumpAndSettle();

    expect(
      find.text('Are you sure you want to log out of your account?'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('logout_confirm_button')), findsOneWidget);
    expect(find.byKey(const Key('logout_cancel_button')), findsOneWidget);
  });

  testWidgets('EditProfileScreen (Screen 29) renders form fields and buttons',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const EditProfileScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.byKey(const Key('edit_profile_phone')), findsOneWidget);
    expect(find.text('Male'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('edit_profile_save')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('edit_profile_save')), findsOneWidget);
    expect(find.text('Cancel & Revert'), findsOneWidget);
  });

  testWidgets('SettingsPreferencesScreen (Screen 30) renders all sections',
      (tester) async {
    await tester
        .pumpWidget(_wrapWithProviders(const SettingsPreferencesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Settings & Preferences'), findsOneWidget);
    expect(find.text('App Language'), findsOneWidget);
    expect(find.text('Sync Appointments to Calendar'), findsOneWidget);
    expect(find.text('Appointment Reminders'), findsOneWidget);
    expect(find.text('Offers & Promotions'), findsOneWidget);
    expect(find.text('Hair Care Rituals'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Delete Account'),
      200,
    );
    expect(find.text('Change Password'), findsOneWidget);
    expect(find.text('Delete Account'), findsOneWidget);
  });

  testWidgets('DeleteAccountScreen (Screen 31) validates empty password',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const DeleteAccountScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Delete Your Account'), findsOneWidget);
    expect(find.text('Non-reversible'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byKey(const Key('delete_account_confirm_button')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const Key('delete_account_confirm_button')));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your current password.'), findsOneWidget);
    expect(find.byKey(const Key('delete_account_keep_button')), findsOneWidget);
  });

  testWidgets('PrivacyPolicyScreen (Screen 32) renders policy sections',
      (tester) async {
    await tester.pumpWidget(_wrapWithProviders(const PrivacyPolicyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Care & Confidentiality'), findsOneWidget);
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('AI Hair Recommendation'), findsOneWidget);
    expect(find.text('Your Privacy Rights'), findsOneWidget);
    expect(find.text('v2.4'), findsOneWidget);
  });
}
