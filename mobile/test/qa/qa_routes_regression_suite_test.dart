import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:salon_wow/core/router/app_router.dart';

void main() {
  group('QA — appRouter route table regression suite', () {
    test('registers unique non-empty route paths with zero duplicates', () {
      final router = createAppRouter();
      final paths = <String>[];

      void collect(List<RouteBase> routes) {
        for (final route in routes) {
          if (route is GoRoute) {
            paths.add(route.path);
          }
          if (route.routes.isNotEmpty) {
            collect(route.routes);
          }
        }
      }

      collect(router.configuration.routes);
      expect(paths, isNotEmpty);
      expect(paths.every((p) => p.startsWith('/')), isTrue);
      expect(paths.toSet().length, paths.length, reason: 'Duplicate route path detected');
    });

    test('contains core onboarding, auth, customer, and admin entry routes', () {
      final router = createAppRouter();
      final paths = router.configuration.routes
          .whereType<GoRoute>()
          .map((r) => r.path)
          .toSet();

      for (final expected in [
        '/',
        '/get-started',
        '/auth-choice',
        '/login',
        '/register',
        '/forgot-password',
        '/home',
        '/admin/wow-points',
      ]) {
        expect(paths, contains(expected), reason: 'Missing route: $expected');
      }
    });
  });
}
