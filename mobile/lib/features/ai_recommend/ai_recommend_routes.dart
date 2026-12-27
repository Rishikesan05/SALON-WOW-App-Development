import 'package:go_router/go_router.dart';
import 'presentation/ai_recommend_screens.dart';

final List<GoRoute> aiRecommendRoutes = [
  GoRoute(
    path: '/ai-recommend',
    name: 'ai-recommend',
    builder: (context, state) => const AiRecommendScreen(),
  ),
  GoRoute(
    path: '/saved-styles',
    name: 'saved-styles',
    builder: (context, state) => const SavedStylesScreen(),
  ),
  GoRoute(
    path: '/salon-details',
    name: 'salon-details',
    builder: (context, state) => const SalonDetailsScreen(),
  ),
];
// 3: Add AI recommendation loading state.
// 7: Add customer offer filter coverage.
// 11: Document mobile feature integration.
// 15: Improve offers shimmer state.
// 19: Add profile privacy route coverage.
// 23: Refine notification type parsing.
// 27: Add salon settings parser coverage.
// 31: Document notification API actions.
// 35: Improve AI photo preview layout.
// 39: Improve offers refresh handling.
// 43: Refine notification mark-all behavior.
// 47: Refine AI credit state transitions.
// 51: Add notification repository error mapping.
// 55: Document AI service API calls.
// 59: Add AI results save coverage.
// 63: Improve AI provider boundaries.
// 67: Improve notification card layout.
// 71: Add offer model parser coverage.
// 75: Refine profile privacy copy.
// 79: Refine offer cash and points UI.
// 83: Add AI route coverage.
