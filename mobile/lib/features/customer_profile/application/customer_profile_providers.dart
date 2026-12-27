import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/customer_profile_models.dart';
import '../data/customer_profile_repository.dart';

final customerProfileRepositoryProvider =
    Provider<CustomerProfileRepository>((ref) {
  return CustomerProfileRepository(ref.watch(apiClientProvider));
});

final customerProfileProvider =
    AsyncNotifierProvider<CustomerProfileNotifier, CustomerProfile>(
  CustomerProfileNotifier.new,
);

class CustomerProfileNotifier extends AsyncNotifier<CustomerProfile> {
  @override
  Future<CustomerProfile> build() {
    return ref.read(customerProfileRepositoryProvider).fetchProfile();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(customerProfileRepositoryProvider).fetchProfile(),
    );
  }

  Future<void> updateProfileData({
    required String name,
    required String phone,
    required String email,
  }) async {
    state = await AsyncValue.guard(
      () => ref.read(customerProfileRepositoryProvider).updateProfile(
            name: name,
            phone: phone,
            email: email,
          ),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await ref.read(customerProfileRepositoryProvider).changePassword(
          currentPassword: currentPassword,
          newPassword: newPassword,
        );
  }
}
