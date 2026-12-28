import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:salon_wow/core/router/app_router.dart';

Set<String> _allPaths() {
  final router = createAppRouter();
  final paths = <String>{};
  for (final route in router.configuration.routes) {
    if (route is GoRoute) {
      paths.add(route.path);
    }
  }
  return paths;
}

void main() {
  test('all customer and admin routes are registered', () {
    final paths = _allPaths();

    // Core + auth routes
    expect(paths, contains('/'));
    expect(paths, contains('/get-started'));
    expect(paths, contains('/auth-choice'));
    expect(paths, contains('/login'));
    expect(paths, contains('/account-not-found'));
    expect(paths, contains('/register'));
    expect(paths, contains('/verify-phone'));
    expect(paths, contains('/account-created'));
    expect(paths, contains('/forgot-password'));
    expect(paths, contains('/verify-reset'));
    expect(paths, contains('/verify-reset-error'));
    expect(paths, contains('/create-new-password'));
    expect(paths, contains('/password-updated'));

    // Customer home + booking
    expect(paths, contains('/home'));
    expect(paths, contains('/services'));
    expect(paths, contains('/booking/select-stylist'));
    expect(paths, contains('/booking/select-slot'));
    expect(paths, contains('/booking/summary'));
    expect(paths, contains('/booking/confirmed'));
    expect(paths, contains('/bookings'));

    // Customer engagement routes
    expect(paths, contains('/notifications'));
    expect(paths, contains('/customer/offers'));
    expect(paths, contains('/customer/offers/:id'));
    expect(paths, contains('/profile'));
    expect(paths, contains('/profile/edit'));
    expect(paths, contains('/profile/settings'));
    expect(paths, contains('/profile/privacy'));
    expect(paths, contains('/profile/delete'));
    expect(paths, contains('/ai-recommend'));
    expect(paths, contains('/saved-styles'));
    expect(paths, contains('/salon-details'));

    // Admin routes
    expect(paths, contains('/admin/home'));
    expect(paths, contains('/admin/services'));
    expect(paths, contains('/admin/schedule-blocks'));
    expect(paths, contains('/admin/stylists'));
    expect(paths, contains('/admin/offers'));
    expect(paths, contains('/admin/appointments'));
    expect(paths, contains('/admin/notifications'));
    expect(paths, contains('/admin/wow-points'));
    expect(paths, contains('/admin/profile'));
    expect(paths, contains('/admin/salon-settings'));
    expect(paths, contains('/admin/policies'));
  });

  test('no duplicate route paths exist', () {
    final router = createAppRouter();
    final paths = <String>[];
    for (final route in router.configuration.routes) {
      if (route is GoRoute) {
        paths.add(route.path);
      }
    }
    final unique = paths.toSet();
    expect(
      paths.length,
      unique.length,
      reason: 'Duplicate route paths were found: $paths',
    );
  });

  test('router builds without throwing for default initialLocation', () {
    expect(() => createAppRouter(), returnsNormally);
  });
}