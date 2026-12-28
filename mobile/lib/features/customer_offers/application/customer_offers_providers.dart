import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/customer_offer_models.dart';
import '../data/customer_offers_repository.dart';

final customerOffersRepositoryProvider =
    Provider<CustomerOffersRepository>((ref) {
  return CustomerOffersRepository(ref.watch(apiClientProvider));
});

final customerOfferTierProvider = StateProvider<OfferTier>(
  (ref) => OfferTier.all,
);
final customerOfferSearchProvider = StateProvider<String>((ref) => '');

/// Active Figma category tab filter (`null` represents "All").
final customerOfferCategoryFilterProvider =
    StateProvider<CustomerOfferCategory?>((ref) => null);

final customerOffersProvider =
    FutureProvider<List<CustomerOffer>>((ref) async {
  final repository = ref.watch(customerOffersRepositoryProvider);
  final tier = ref.watch(customerOfferTierProvider);
  final query = ref.watch(customerOfferSearchProvider);
  return repository.fetchOffers(tier: tier, query: query);
});

/// Offers filtered by the active Figma category tab.
final filteredCustomerOffersProvider =
    Provider<AsyncValue<List<CustomerOffer>>>((ref) {
  final async = ref.watch(customerOffersProvider);
  final category = ref.watch(customerOfferCategoryFilterProvider);
  return async.whenData((items) {
    if (category == null) return items;
    return items.where((o) => o.category == category).toList();
  });
});

final customerOfferDetailProvider =
    FutureProvider.family<CustomerOffer?, String>((ref, id) {
  return ref.watch(customerOffersRepositoryProvider).fetchOffer(id);
});