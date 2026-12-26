import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/service_models.dart';
import 'services_providers.dart';

class AdminServiceSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;

  void clear() => state = '';
}

final adminServiceSearchQueryProvider =
    NotifierProvider<AdminServiceSearchNotifier, String>(
  AdminServiceSearchNotifier.new,
);

class AdminServiceCategoryNotifier extends Notifier<ServiceCategory?> {
  @override
  ServiceCategory? build() => null;

  void select(ServiceCategory? category) => state = category;

  void clear() => state = null;
}

final adminServiceCategoryFilterProvider =
    NotifierProvider<AdminServiceCategoryNotifier, ServiceCategory?>(
  AdminServiceCategoryNotifier.new,
);

class AdminServiceStatusNotifier extends Notifier<bool?> {
  @override
  bool? build() => null;

  void select(bool? isActive) => state = isActive;

  void clear() => state = null;
}

final adminServiceStatusFilterProvider =
    NotifierProvider<AdminServiceStatusNotifier, bool?>(
  AdminServiceStatusNotifier.new,
);

final adminServicesQueryProvider = Provider<ServiceQuery>((ref) {
  final category = ref.watch(adminServiceCategoryFilterProvider);
  final rawSearch = ref.watch(adminServiceSearchQueryProvider).trim();
  final isActive = ref.watch(adminServiceStatusFilterProvider);

  return ServiceQuery(
    category: category,
    isActive: isActive,
    search: rawSearch.isEmpty ? null : rawSearch,
  );
});

final adminServicesListProvider =
    FutureProvider.family<List<SalonService>, ServiceQuery>((ref, query) {
  return ref.watch(servicesRepositoryProvider).fetchServices(query: query);
});

final adminServicesProvider = FutureProvider<List<SalonService>>((ref) {
  final query = ref.watch(adminServicesQueryProvider);
  return ref.watch(adminServicesListProvider(query).future);
});