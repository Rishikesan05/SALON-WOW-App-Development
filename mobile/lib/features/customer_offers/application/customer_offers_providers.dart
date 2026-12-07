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

final customerOffersProvider =
    FutureProvider<List<CustomerOffer>>((ref) async {
  final repository = ref.watch(customerOffersRepositoryProvider);
  final tier = ref.watch(customerOfferTierProvider);
  final query = ref.watch(customerOfferSearchProvider);
  return repository.fetchOffers(tier: tier, query: query);
});

final customerOfferDetailProvider =
    FutureProvider.family<CustomerOffer?, String>((ref, id) {
  return ref.watch(customerOffersRepositoryProvider).fetchOffer(id);
});
