import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/offer_models.dart';
import '../data/offers_repository.dart';

/// Offers repository backed by the shared [apiClientProvider].
final offersRepositoryProvider = Provider<OffersRepository>(
  (ref) => OffersRepository(ref.watch(apiClientProvider)),
);

/// Admin status filter: null = All (includes expired), Active, Deactivated.
class AdminOfferStatusFilterNotifier extends Notifier<OfferStatus?> {
  @override
  OfferStatus? build() => null;

  void select(OfferStatus? status) => state = status;

  void clear() => state = null;
}

final adminOfferStatusFilterProvider =
    NotifierProvider<AdminOfferStatusFilterNotifier, OfferStatus?>(
  AdminOfferStatusFilterNotifier.new,
);

/// Admin target tier filter (optional, null = All tiers).
class AdminOfferTierFilterNotifier extends Notifier<OfferTargetTier?> {
  @override
  OfferTargetTier? build() => null;

  void select(OfferTargetTier? tier) => state = tier;

  void clear() => state = null;
}

final adminOfferTierFilterProvider =
    NotifierProvider<AdminOfferTierFilterNotifier, OfferTargetTier?>(
  AdminOfferTierFilterNotifier.new,
);

/// Derived query for admin offers list.
/// When no status is selected, include expired offers so admins see all.
final adminOffersQueryProvider = Provider<OffersQuery>((ref) {
  final status = ref.watch(adminOfferStatusFilterProvider);
  final tier = ref.watch(adminOfferTierFilterProvider);

  if (status == null) {
    return OffersQuery(
      targetTier: tier,
      includeExpired: true,
    );
  }
  return OffersQuery(
    status: status,
    targetTier: tier,
  );
});

/// Cached admin offers list keyed by [OffersQuery].
final adminOffersListProvider =
    FutureProvider.family<List<Offer>, OffersQuery>((ref, query) {
  return ref.watch(offersRepositoryProvider).fetchOffers(query: query);
});

/// Admin offers list reflecting current filters.
final adminOffersProvider = FutureProvider<List<Offer>>((ref) {
  final query = ref.watch(adminOffersQueryProvider);
  return ref.watch(adminOffersListProvider(query).future);
});