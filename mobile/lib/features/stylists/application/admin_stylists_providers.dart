import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/stylist_models.dart';
import '../data/stylists_repository.dart';

/// Stylists repository backed by the shared [apiClientProvider].
/// Override this provider in tests to inject a fake [StylistsRepository].
final stylistsRepositoryProvider = Provider<StylistsRepository>(
  (ref) => StylistsRepository(ref.watch(apiClientProvider)),
);

/// Selected status filter (`null` = All, Active, On Leave).
class AdminStylistStatusFilterNotifier extends Notifier<StylistStatus?> {
  @override
  StylistStatus? build() => null;

  void select(StylistStatus? status) => state = status;

  void clear() => state = null;
}

final adminStylistStatusFilterProvider =
    NotifierProvider<AdminStylistStatusFilterNotifier, StylistStatus?>(
  AdminStylistStatusFilterNotifier.new,
);

/// Selected gender filter (`null` = All).
class AdminStylistGenderFilterNotifier extends Notifier<StylistGender?> {
  @override
  StylistGender? build() => null;

  void select(StylistGender? gender) => state = gender;

  void clear() => state = null;
}

final adminStylistGenderFilterProvider =
    NotifierProvider<AdminStylistGenderFilterNotifier, StylistGender?>(
  AdminStylistGenderFilterNotifier.new,
);

/// Derived query combining the active status and gender filters.
final adminStylistsQueryProvider = Provider<StylistsQuery>((ref) {
  final status = ref.watch(adminStylistStatusFilterProvider);
  final gender = ref.watch(adminStylistGenderFilterProvider);
  return StylistsQuery(status: status, gender: gender);
});

/// Cached stylists list keyed by [StylistsQuery] equality.
/// Invalidate this provider after create/update to refresh.
final adminStylistsListProvider =
    FutureProvider.family<List<StylistProfile>, StylistsQuery>((ref, query) {
  return ref.watch(stylistsRepositoryProvider).fetchStylists(query: query);
});

/// Admin stylists list reflecting current filters.
final adminStylistsProvider = FutureProvider<List<StylistProfile>>((ref) {
  final query = ref.watch(adminStylistsQueryProvider);
  return ref.watch(adminStylistsListProvider(query).future);
});
