import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_home/data/admin_home_models.dart';

void main() {
  group('QA — adminQuickActions integrity & route regression', () {
    test('all quick actions have unique labels and unique /admin/ routes', () {
      final labels = adminQuickActions.map((a) => a.label).toSet();
      final routes = adminQuickActions.map((a) => a.route).toSet();
      expect(labels.length, adminQuickActions.length);
      expect(routes.length, adminQuickActions.length);
      for (final action in adminQuickActions) {
        expect(action.route, startsWith('/admin/'));
        expect(action.label.trim(), isNotEmpty);
      }
    });

    test('regression: WOW Points tile routes specifically to /admin/wow-points', () {
      final wowAction = adminQuickActions.firstWhere((a) => a.label == 'WOW Points');
      expect(wowAction.route, '/admin/wow-points');
    });
  });
}
