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

final customerPreferencesProvider =
    NotifierProvider<CustomerPreferencesNotifier, CustomerPreferences>(
  CustomerPreferencesNotifier.new,
);

class CustomerPreferencesNotifier extends Notifier<CustomerPreferences> {
  @override
  CustomerPreferences build() => const CustomerPreferences();

  void setLanguage(String language) =>
      state = state.copyWith(language: language);

  void setAppearance(String appearance) =>
      state = state.copyWith(appearance: appearance);

  void toggleSyncCalendar(bool value) =>
      state = state.copyWith(syncCalendar: value);

  void toggleNotifications(bool value) =>
      state = state.copyWith(notificationsEnabled: value);

  void toggleAppointmentReminders(bool value) =>
      state = state.copyWith(appointmentReminders: value);

  void toggleOffersPromotions(bool value) =>
      state = state.copyWith(offersPromotions: value);

  void toggleHairCareRituals(bool value) =>
      state = state.copyWith(hairCareRituals: value);
}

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
    String? location,
    String? gender,
  }) async {
    final previous = state.valueOrNull;
    state = await AsyncValue.guard(
      () async {
        final updated =
            await ref.read(customerProfileRepositoryProvider).updateProfile(
                  name: name,
                  phone: phone,
                  email: email,
                  location: location,
                  gender: gender,
                );
        if (previous == null) return updated;
        return previous.copyWith(
          name: updated.name.isEmpty ? name.trim() : updated.name,
          phone: updated.phone.isEmpty ? phone.trim() : updated.phone,
          email: updated.email.isEmpty ? email.trim() : updated.email,
          location: location?.trim().isNotEmpty == true
              ? location!.trim()
              : updated.location,
          gender: gender?.trim().isNotEmpty == true
              ? gender!.trim()
              : updated.gender,
        );
      },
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

  Future<void> deleteAccount({required String password}) async {
    await ref
        .read(customerProfileRepositoryProvider)
        .deleteAccount(password: password);
    ref.read(sessionProvider.notifier).clear();
  }
}
