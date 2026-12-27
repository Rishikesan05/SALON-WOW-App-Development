import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/ai_recommend_models.dart';
import '../data/ai_recommend_repository.dart';

final aiRecommendRepositoryProvider =
    Provider<AiRecommendRepository>((ref) {
  return AiRecommendRepository(ref.watch(apiClientProvider));
});

final salonDetailsProvider =
    FutureProvider<SalonDetails>((ref) {
  return ref.watch(aiRecommendRepositoryProvider).fetchSalonSettings();
});

final aiCreditsProvider = StateProvider<int>((ref) => 3);
final savedStylesProvider =
    StateProvider<List<AiRecommendation>>((ref) => const []);

class AiAnalysisNotifier extends StateNotifier<AsyncValue<List<AiRecommendation>>> {
  final AiRecommendRepository repository;
  final StateController<int> credits;

  AiAnalysisNotifier(this.repository, this.credits)
      : super(const AsyncData([]));

  Future<void> analyze(String faceShape) async {
    if (credits.state <= 0) {
      state = AsyncError(
        const AiRecommendException('No AI credits remaining.'),
        StackTrace.current,
      );
      return;
    }
    state = const AsyncLoading();
    try {
      await repository.consumeCredit();
      final result = await repository.analyzePhoto(faceShape: faceShape);
      credits.state = credits.state - 1;
      state = AsyncData(result);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }
}

final aiAnalysisProvider =
    StateNotifierProvider<AiAnalysisNotifier,
        AsyncValue<List<AiRecommendation>>>((ref) {
  return AiAnalysisNotifier(
    ref.watch(aiRecommendRepositoryProvider),
    ref.read(aiCreditsProvider.notifier),
  );
});
