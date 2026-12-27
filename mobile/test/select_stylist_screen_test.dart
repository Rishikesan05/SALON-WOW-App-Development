import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/booking/application/stylist_providers.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/stylist_repository.dart';
import 'package:salon_wow/features/booking/presentation/widgets/stylist_card.dart';
import 'package:salon_wow/features/booking/presentation/widgets/stylist_state_views.dart';

const _sampleStylists = <Stylist>[
  Stylist(
    stylistId: 'st-1',
    name: 'Nethmi Rathnayake',
    gender: 'FEMALE',
    title: 'Senior Stylist',
    specialization: 'Bridal styling & botanical hair care',
    experienceYears: 6,
  ),
  Stylist(
    stylistId: 'st-2',
    name: 'Pubudu Harshana',
    gender: 'MALE',
    title: 'Master Stylist',
    specialization: 'Precision fades & beard grooming',
    experienceYears: 8,
  ),
];

class _FakeStylistRepository extends StylistRepository {
  Completer<List<Stylist>>? pendingFetch;
  Object? errorToThrow;
  List<Stylist> stylists;

  _FakeStylistRepository({List<Stylist>? stylists})
      : stylists = stylists ?? _sampleStylists,
        super(ApiClient());

  @override
  Future<List<Stylist>> fetchActiveStylists({String? gender}) async {
    if (pendingFetch != null) {
      return pendingFetch!.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return stylists;
  }
}

Future<void> _pumpSelectStylist(
  WidgetTester tester,
  _FakeStylistRepository repo, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [stylistRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/booking/select-stylist'),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

void main() {
  testWidgets('Shows loading placeholders then renders stylist cards',
      (tester) async {
    final completer = Completer<List<Stylist>>();
    final repo = _FakeStylistRepository()..pendingFetch = completer;

    await _pumpSelectStylist(tester, repo, settle: false);

    expect(find.byType(StylistLoadingList), findsOneWidget);
    expect(find.text('STEP 1 OF 4'), findsOneWidget);

    completer.complete(_sampleStylists);
    await tester.pumpAndSettle();

    expect(find.byType(StylistLoadingList), findsNothing);
    expect(find.byType(StylistCard), findsNWidgets(2));
    expect(find.text('Nethmi Rathnayake'), findsOneWidget);
    expect(find.text('Pubudu Harshana'), findsOneWidget);
  });

  testWidgets('Selecting a stylist updates card state and Continue button',
      (tester) async {
    final repo = _FakeStylistRepository();
    await _pumpSelectStylist(tester, repo);

    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byKey(const Key('stylist_card_st-1')));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Nethmi Rathnayake'), findsOneWidget);
  });

  testWidgets('Shows error state with retry and reloads stylists',
      (tester) async {
    final repo = _FakeStylistRepository()
      ..errorToThrow = 'Unable to load stylists. Please try again.';

    await _pumpSelectStylist(tester, repo);

    expect(find.byType(StylistErrorState), findsOneWidget);
    expect(find.text('Unable to load stylists'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.byKey(const Key('stylists_retry_btn')));
    await tester.pumpAndSettle();

    expect(find.byType(StylistErrorState), findsNothing);
    expect(find.byType(StylistCard), findsNWidgets(2));
  });

  testWidgets('Shows empty state when no stylist is available', (tester) async {
    final repo = _FakeStylistRepository(stylists: const <Stylist>[]);

    await _pumpSelectStylist(tester, repo);

    expect(find.byType(StylistEmptyState), findsOneWidget);
    expect(find.text('No stylists available'), findsOneWidget);
    expect(find.byKey(const Key('stylists_refresh_btn')), findsOneWidget);
  });
}
