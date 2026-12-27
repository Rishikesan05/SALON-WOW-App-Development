import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/stylist_model.dart';
import '../data/stylist_repository.dart';

/// Repository provider backed by the shared [apiClientProvider].
/// Override in tests with an in-memory fake repository.
final stylistRepositoryProvider = Provider<StylistRepository>(
  (ref) => StylistRepository(ref.watch(apiClientProvider)),
);

/// Fetches all active stylists for the customer booking flow (`Screen 16`).
final activeStylistsProvider =
    FutureProvider.autoDispose<List<Stylist>>((ref) {
  return ref.watch(stylistRepositoryProvider).fetchActiveStylists();
});
