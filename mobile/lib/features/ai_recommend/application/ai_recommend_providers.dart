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

final aiCreditsProvider = StateProvider<int>((ref) {
  final sessionCredits = ref.watch(sessionProvider)?.user.aiCredits;
  return sessionCredits ?? 2;
});

final savedStylesProvider =
    StateProvider<List<AiRecommendation>>((ref) => const []);

class AiAnalysisNotifier
    extends StateNotifier<AsyncValue<List<AiRecommendation>>> {
  final AiRecommendRepository repository;
  final StateController<int> credits;

  AiAnalysisNotifier(this.repository, this.credits)
      : super(const AsyncData([]));

  Future<void> analyze(
    String faceShape, {
    String hairTexture = 'Wavy',
    String? preferences,
  }) async {
    if (credits.state <= 0) {
      state = AsyncError(
        const AiRecommendException(
          'No AI credits remaining. Complete a salon visit to earn +2 credits.',
        ),
        StackTrace.current,
      );
      return;
    }
    state = const AsyncLoading();
    try {
      await repository.consumeCredit();
      final result = await repository.analyzePhoto(
        faceShape: faceShape,
        hairTexture: hairTexture,
        preferences: preferences,
      );
      if (credits.state > 0) {
        credits.state = credits.state - 1;
      }
      state = AsyncData(result);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  void reset() => state = const AsyncData([]);
}

final aiAnalysisProvider = StateNotifierProvider<AiAnalysisNotifier,
    AsyncValue<List<AiRecommendation>>>((ref) {
  return AiAnalysisNotifier(
    ref.watch(aiRecommendRepositoryProvider),
    ref.read(aiCreditsProvider.notifier),
  );
});

final faceCheckStateProvider =
    StateProvider<AsyncValue<FaceCheckResult?>>((ref) => const AsyncData(null));

final tryOnStateProvider =
    StateProvider<AsyncValue<TryOnResult?>>((ref) => const AsyncData(null));

class AiVirtualTryOnController {
  final AiRecommendRepository repository;
  final Ref ref;

  const AiVirtualTryOnController(this.repository, this.ref);

  Future<FaceCheckResult> validatePhoto({
    required String imageBase64,
    String mimeType = 'image/jpeg',
  }) async {
    ref.read(faceCheckStateProvider.notifier).state = const AsyncLoading();
    try {
      final result = await repository.validateFace(
        imageBase64: imageBase64,
        mimeType: mimeType,
      );
      ref.read(faceCheckStateProvider.notifier).state = AsyncData(result);
      return result;
    } catch (error, stack) {
      ref.read(faceCheckStateProvider.notifier).state =
          AsyncError(error, stack);
      rethrow;
    }
  }

  Future<TryOnResult> previewStyle({
    required String imageBase64,
    required String style,
    String mimeType = 'image/jpeg',
  }) async {
    ref.read(tryOnStateProvider.notifier).state = const AsyncLoading();
    try {
      final result = await repository.tryOnStyle(
        imageBase64: imageBase64,
        style: style,
        mimeType: mimeType,
      );
      ref.read(tryOnStateProvider.notifier).state = AsyncData(result);
      return result;
    } catch (error, stack) {
      ref.read(tryOnStateProvider.notifier).state = AsyncError(error, stack);
      rethrow;
    }
  }
}

final aiVirtualTryOnControllerProvider =
    Provider<AiVirtualTryOnController>((ref) {
  return AiVirtualTryOnController(
    ref.watch(aiRecommendRepositoryProvider),
    ref,
  );
});
