import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/admin_profile_models.dart';
import '../data/admin_profile_repository.dart';

final adminProfileRepositoryProvider = Provider<AdminProfileRepository>((ref) {
  return AdminProfileRepository(ref.watch(apiClientProvider));
});

class AdminSalonSettingsNotifier extends AsyncNotifier<SalonSettingsModel> {
  @override
  Future<SalonSettingsModel> build() {
    return ref.read(adminProfileRepositoryProvider).fetchSalonSettings();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(adminProfileRepositoryProvider).fetchSalonSettings(),
    );
  }

  Future<SalonSettingsModel> save(SalonSettingsModel updated) async {
    final saved = await ref
        .read(adminProfileRepositoryProvider)
        .updateSalonSettings(updated);
    state = AsyncData(saved);
    return saved;
  }
}

final adminSalonSettingsProvider =
    AsyncNotifierProvider<AdminSalonSettingsNotifier, SalonSettingsModel>(
  AdminSalonSettingsNotifier.new,
);

class AdminPoliciesNotifier extends Notifier<List<SalonPolicyItem>> {
  @override
  List<SalonPolicyItem> build() => [
        SalonPolicyItem(
          id: 'policy-booking',
          title: 'Booking & Cancellation Policy',
          body:
              'Customers may cancel or reschedule appointments up to 2 hours prior to the reserved slot without penalty.',
          updatedAt: DateTime(2026, 12, 10),
        ),
        SalonPolicyItem(
          id: 'policy-points',
          title: 'WOW Points Loyalty Policy',
          body:
              'WOW Points are awarded upon completed salon visits and may be redeemed against eligible promotional offers.',
          updatedAt: DateTime(2026, 12, 10),
        ),
        SalonPolicyItem(
          id: 'policy-privacy',
          title: 'Customer Privacy & AI Photo Handling',
          body:
              'Customer photos uploaded for AI Hair Recommendations are processed strictly for style analysis and never shared publicly.',
          updatedAt: DateTime(2026, 12, 10),
        ),
      ];

  void updatePolicy(String id, {required String title, required String body}) {
    state = [
      for (final item in state)
        if (item.id == id)
          item.copyWith(
            title: title.trim(),
            body: body.trim(),
            updatedAt: DateTime.now(),
          )
        else
          item,
    ];
  }
}

final adminPoliciesProvider =
    NotifierProvider<AdminPoliciesNotifier, List<SalonPolicyItem>>(
  AdminPoliciesNotifier.new,
);
