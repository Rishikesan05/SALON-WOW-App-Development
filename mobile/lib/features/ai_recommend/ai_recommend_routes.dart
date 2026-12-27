import 'package:go_router/go_router.dart';
import 'presentation/ai_recommend_screens.dart';

/// Modular GoRouter entries for AI Hair Recommendations, Saved Styles, and Salon Details.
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
