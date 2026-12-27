import 'package:go_router/go_router.dart';
import 'presentation/customer_offers_screens.dart';
import 'data/customer_offer_models.dart';

final List<GoRoute> customerOffersRoutes = [
  GoRoute(
    path: '/customer/offers',
    name: 'customer-offers',
    builder: (context, state) => const CustomerOffersScreen(),
  ),
  GoRoute(
    path: '/customer/offers/:id',
    name: 'customer-offer-details',
    builder: (context, state) => OfferDetailsScreen(
      offerId: state.pathParameters['id'] ?? '',
      offer: state.extra is CustomerOffer
          ? state.extra! as CustomerOffer
          : null,
    ),
  ),
];
// Customer offer routing contract stabilized for modular integration.
// 2: Add customer offer detail fallback.
// 6: Document customer route contracts.
// 10: Add notification read-action coverage.
// 14: Add saved styles provider coverage.
// 18: Refine AI credit boundary handling.
// 22: Add offers repository fallback coverage.
// 26: Document customer module structure.
// 30: Add AI saved style coverage.
// 34: Add notification empty-state coverage.
// 38: Refine customer notification timestamps.
// 42: Add offer detail route coverage.
// 46: Document customer notification feed.
// 50: Document customer profile privacy.
// 54: Add profile model payload coverage.
// 58: Improve profile account summary.
// 62: Add customer route test coverage.
// 66: Refine offers detail formatting.
// 70: Refine profile field validation.
// 74: Add notification route coverage.
// 78: Document route registration.
// 82: Document final customer suite.
