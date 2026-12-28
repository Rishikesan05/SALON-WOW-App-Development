import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/core/widgets/admin_bottom_nav_bar.dart';
import 'package:salon_wow/features/admin_profile/presentation/admin_settings_preferences_screen.dart';

void main() {
  group('Admin Figma Parity Widgets', () {
    testWidgets('AdminBottomNavBar renders all 5 Figma admin tabs',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              bottomNavigationBar: AdminBottomNavBar(currentIndex: 0),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('admin_nav_home')), findsOneWidget);
      expect(find.byKey(const Key('admin_nav_schedule')), findsOneWidget);
      expect(find.byKey(const Key('admin_nav_services')), findsOneWidget);
      expect(find.byKey(const Key('admin_nav_offers')), findsOneWidget);
      expect(find.byKey(const Key('admin_nav_profile')), findsOneWidget);
    });

    testWidgets('AdminSettingsPreferencesScreen toggles sync & biometric',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp.router(
            routerConfig: createAppRouter(initialLocation: '/admin/settings'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdminSettingsPreferencesScreen), findsOneWidget);
      expect(find.text('PREFERENCES'), findsOneWidget);
      expect(find.text('SECURITY & ACCESS'), findsOneWidget);
      expect(find.byKey(const Key('admin_settings_language_tile')),
          findsOneWidget);

      final biometricFinder =
          find.byKey(const Key('admin_settings_biometric_switch'));
      await tester.ensureVisible(biometricFinder);
      await tester.pumpAndSettle();
      final before = tester.widget<SwitchListTile>(biometricFinder).value;
      await tester.tap(biometricFinder);
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(biometricFinder).value,
        !before,
      );
    });
  });
}
