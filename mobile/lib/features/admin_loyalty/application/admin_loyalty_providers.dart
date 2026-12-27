import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/admin_loyalty_models.dart';
import '../data/admin_loyalty_repository.dart';

final adminLoyaltyRepositoryProvider = Provider<AdminLoyaltyRepository>((ref) {
  return AdminLoyaltyRepository(ref.watch(apiClientProvider));
});

class AdminLoyaltyQueryNotifier extends Notifier<AdminLoyaltyQuery> {
  @override
  AdminLoyaltyQuery build() => const AdminLoyaltyQuery();

  void setSearch(String value) {
    state = state.copyWith(search: value);
  }

  void setTier(AdminLoyaltyTier? tier) {
    state = tier == null
        ? state.copyWith(clearTier: true)
        : state.copyWith(tier: tier);
  }

  void clearAll() {
    state = const AdminLoyaltyQuery();
  }
}

final adminLoyaltyQueryProvider =
    NotifierProvider<AdminLoyaltyQueryNotifier, AdminLoyaltyQuery>(
  AdminLoyaltyQueryNotifier.new,
);

class AdminCustomersNotifier extends AsyncNotifier<List<AdminCustomerSummary>> {
  @override
  Future<List<AdminCustomerSummary>> build() {
    final query = ref.watch(adminLoyaltyQueryProvider);
    return ref.read(adminLoyaltyRepositoryProvider).fetchCustomers(query: query);
  }

  Future<void> refresh() async {
    final query = ref.read(adminLoyaltyQueryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref
          .read(adminLoyaltyRepositoryProvider)
          .fetchCustomers(query: query),
    );
  }

  Future<AdminCustomerSummary> adjustPoints({
    required String userId,
    required int pointsDelta,
    String? reason,
  }) async {
    final updated = await ref
        .read(adminLoyaltyRepositoryProvider)
        .adjustLoyaltyPoints(
          userId: userId,
          pointsDelta: pointsDelta,
          reason: reason,
        );
    final current = state.value ?? const <AdminCustomerSummary>[];
    state = AsyncData([
      for (final c in current) c.userId == updated.userId ? updated : c,
    ]);
    return updated;
  }
}

final adminCustomersProvider =
    AsyncNotifierProvider<AdminCustomersNotifier, List<AdminCustomerSummary>>(
  AdminCustomersNotifier.new,
);
