import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/service_models.dart';
import '../data/services_repository.dart';

/// Services repository backed by the shared [apiClientProvider].
/// Override this provider in tests to inject a fake [ServicesRepository].
final servicesRepositoryProvider = Provider<ServicesRepository>(
  (ref) => ServicesRepository(ref.watch(apiClientProvider)),
);

/// Currently selected category filter (`null` represents "All").
class SelectedServiceCategoryNotifier extends Notifier<ServiceCategory?> {
  @override
  ServiceCategory? build() => null;

  void select(ServiceCategory? category) => state = category;

  void clear() => state = null;
}

final selectedServiceCategoryProvider =
    NotifierProvider<SelectedServiceCategoryNotifier, ServiceCategory?>(
  SelectedServiceCategoryNotifier.new,
);

/// Currently entered search query for the services catalog.
class ServiceSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) => state = query;

  void clear() => state = '';
}

final serviceSearchQueryProvider =
    NotifierProvider<ServiceSearchQueryNotifier, String>(
  ServiceSearchQueryNotifier.new,
);

/// Derived customer-facing query combining active filters and `isActive: true`.
final activeServiceQueryProvider = Provider<ServiceQuery>((ref) {
  final category = ref.watch(selectedServiceCategoryProvider);
  final rawSearch = ref.watch(serviceSearchQueryProvider).trim();

  return ServiceQuery(
    category: category,
    isActive: true,
    search: rawSearch.isEmpty ? null : rawSearch,
  );
});

/// Cached service list keyed by [ServiceQuery] equality.
/// Invalidate a query key to force a refresh or retry after an error.
final servicesListProvider =
    FutureProvider.family<List<SalonService>, ServiceQuery>((ref, query) {
  return ref.watch(servicesRepositoryProvider).fetchServices(query: query);
});

/// Customer-facing services list reflecting [activeServiceQueryProvider].
final customerServicesProvider = FutureProvider<List<SalonService>>((ref) {
  final query = ref.watch(activeServiceQueryProvider);
  return ref.watch(servicesListProvider(query).future);
});

/// Auto-disposed single-service detail lookup by service ID.
final serviceDetailProvider =
    FutureProvider.autoDispose.family<SalonService, String>((ref, serviceId) {
  return ref.watch(servicesRepositoryProvider).fetchServiceById(serviceId);
});
