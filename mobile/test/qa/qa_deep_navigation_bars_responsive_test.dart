import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:salon_wow/core/widgets/admin_bottom_nav_bar.dart';
import 'package:salon_wow/core/widgets/customer_bottom_nav_bar.dart';

GoRouter _buildCustomerRouter() => GoRouter(
      initialLocation: '/home',
      routes: [
        for (final item in CustomerBottomNavBar.items)
          GoRoute(
            path: item.route,
            builder: (context, state) => Scaffold(
              body: Center(child: Text('PAGE:${item.label}')),
              bottomNavigationBar: CustomerBottomNavBar(
                currentIndex: CustomerBottomNavBar.items.indexOf(item),
              ),
            ),
          ),
      ],
    );

GoRouter _buildAdminRouter() {
  const routes = [
    (label: 'Home', route: '/admin/home', index: 0),
    (label: 'Schedule', route: '/admin/appointments', index: 1),
    (label: 'Services', route: '/admin/services', index: 2),
    (label: 'Offers', route: '/admin/offers', index: 3),
    (label: 'Profile', route: '/admin/profile', index: 4),
  ];
  return GoRouter(
    initialLocation: '/admin/home',
    routes: [
      for (final r in routes)
        GoRoute(
          path: r.route,
          builder: (context, state) => Scaffold(
            body: Center(child: Text('ADMIN:${r.label}')),
            bottomNavigationBar: AdminBottomNavBar(currentIndex: r.index),
          ),
        ),
    ],
  );
}

void main() {
  const widths = [320.0, 360.0, 390.0, 430.0, 768.0];

  group('QA Deep — CustomerBottomNavBar responsive & navigation matrix', () {
    for (final w in widths) {
      testWidgets('renders all 5 tabs cleanly at ${w.toInt()}px width', (tester) async {
        tester.view.physicalSize = Size(w, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp.router(routerConfig: _buildCustomerRouter()),
        );
        await tester.pumpAndSettle();

        for (final item in CustomerBottomNavBar.items) {
          expect(find.byKey(Key('nav_${item.label}')), findsOneWidget);
          expect(find.text(item.label), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('navigates between all 5 routes and ignores repeat taps on active tab', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(routerConfig: _buildCustomerRouter()),
      );
      await tester.pumpAndSettle();

      // Active tab tap keeps page intact
      await tester.tap(find.byKey(const Key('nav_Home')));
      await tester.pumpAndSettle();
      expect(find.text('PAGE:Home'), findsOneWidget);

      for (final item in CustomerBottomNavBar.items.skip(1)) {
        await tester.tap(find.byKey(Key('nav_${item.label}')));
        await tester.pumpAndSettle();
        expect(find.text('PAGE:${item.label}'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('onTapOverride intercepts tab navigation when provided', (tester) async {
      int? tapped;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            bottomNavigationBar: CustomerBottomNavBar(
              currentIndex: 0,
              onTapOverride: (i) => tapped = i,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('nav_Offers')));
      expect(tapped, 2);
      await tester.tap(find.byKey(const Key('nav_Profile')));
      expect(tapped, 4);
    });
  });

  group('QA Deep — AdminBottomNavBar responsive & navigation matrix', () {
    for (final w in widths) {
      testWidgets('renders all 5 admin tabs cleanly at ${w.toInt()}px width', (tester) async {
        tester.view.physicalSize = Size(w, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp.router(routerConfig: _buildAdminRouter()),
        );
        await tester.pumpAndSettle();

        for (final label in ['home', 'schedule', 'services', 'offers', 'profile']) {
          expect(find.byKey(Key('admin_nav_$label')), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('switches across every admin tab route cleanly', (tester) async {
      await tester.pumpWidget(
        MaterialApp.router(routerConfig: _buildAdminRouter()),
      );
      await tester.pumpAndSettle();

      for (final entry in [
        ('schedule', 'ADMIN:Schedule'),
        ('services', 'ADMIN:Services'),
        ('offers', 'ADMIN:Offers'),
        ('profile', 'ADMIN:Profile'),
        ('home', 'ADMIN:Home'),
      ]) {
        await tester.tap(find.byKey(Key('admin_nav_${entry.$1}')));
        await tester.pumpAndSettle();
        expect(find.text(entry.$2), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });
  });
}
