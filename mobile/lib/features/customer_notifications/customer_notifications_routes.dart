import 'package:go_router/go_router.dart';
import 'presentation/customer_notifications_screen.dart';

final List<GoRoute> customerNotificationRoutes = [
  GoRoute(
    path: '/notifications',
    name: 'customer-notifications',
    builder: (context, state) => const CustomerNotificationsScreen(),
  ),
];
// 5: Improve notification unread badges.
// 9: Improve profile settings tile layout.
// 13: Refine profile phone validation.
// 17: Add notification repository coverage.
// 21: Document final route wiring.
// 25: Improve AI recommendation result cards.
// 29: Improve offer card presentation.
// 33: Refine route naming consistency.
// 37: Add profile settings state coverage.
// 41: Document profile password update flow.
// 45: Add AI recommendation model coverage.
// 49: Improve customer offers search.
// 53: Improve offer eligibility presentation.
// 57: Add notification model coverage.
// 61: Refine notification read state.
// 65: Add profile route coverage.
// 69: Document customer module tests.
// 73: Document final feature verification.
// 77: Add AI recommendation coverage.
// 81: Improve notification list refresh.
