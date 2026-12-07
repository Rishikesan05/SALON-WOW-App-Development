import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/customer_profile/application/customer_profile_providers.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_repository.dart';
import 'package:salon_wow/features/customer_profile/presentation/customer_profile_screens.dart';
import 'package:salon_wow/core/network/api_client.dart';

class _FakeProfileRepository extends CustomerProfileRepository {
  _FakeProfileRepository() : super(ApiClient());

  @override
  Future<CustomerProfile> fetchProfile() async {
    return const CustomerProfile(
      id: 'u-1',
      name: 'Nimal Perera',
      phone: '0771234567',
      email: 'nimal@example.com',
      wowPoints: 2450,
      completedBookings: 8,
    );
  }

  @override
  Future<CustomerProfile> updateProfile({
    required String name,
    required String phone,
    required String email,
  }) async {
    return CustomerProfile(name: name, phone: phone, email: email);
  }
}

void main() {
  test('CustomerProfile parses API payload', () {
    final profile = CustomerProfile.fromJson({
      'user_id': 'u-9',
      'name': 'Kamal',
      'phone': '0711234567',
      'wow_points': 500,
    });
    expect(profile.id, 'u-9');
    expect(profile.wowPoints, 500);
  });

  testWidgets('CustomerProfileScreen renders profile', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          customerProfileRepositoryProvider.overrideWithValue(
            _FakeProfileRepository(),
          ),
        ],
        child: const MaterialApp(home: CustomerProfileScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nimal Perera'), findsOneWidget);
    expect(find.text('2450 WOW Points'), findsOneWidget);
  });
}
