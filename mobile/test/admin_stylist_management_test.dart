import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/stylists/application/admin_stylists_providers.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';
import 'package:salon_wow/features/stylists/data/stylists_repository.dart';
import 'package:salon_wow/features/stylists/presentation/admin_stylist_management_screen.dart';
import 'package:salon_wow/features/stylists/presentation/widgets/admin_stylist_widgets.dart';

const _nimali = StylistProfile(
  stylistId: 'st-1',
  name: 'Nimali Fernando',
  gender: StylistGender.female,
  title: 'Master Stylist',
  specialization: 'Ladies Hair Styling, Ayurvedic Treatment',
  experienceYears: 8,
  status: StylistStatus.active,
);

const _kavinda = StylistProfile(
  stylistId: 'st-2',
  name: 'Kavinda Silva',
  gender: StylistGender.male,
  title: 'Senior Colorist',
  specialization: 'Men\'s Precision Cut, Beard Sculpting',
  experienceYears: 11,
  status: StylistStatus.inactive,
);

class _FakeStylistsRepository extends StylistsRepository {
  List<StylistProfile> catalog;
  Completer<List<StylistProfile>>? pendingFetch;
  StylistsException? errorToThrow;
  final List<StylistsQuery?> recordedQueries = [];
  int createCalls = 0;
  int updateCalls = 0;

  _FakeStylistsRepository({List<StylistProfile>? catalog})
      : catalog = catalog ?? [_nimali, _kavinda],
        super(ApiClient());

  @override
  Future<List<StylistProfile>> fetchStylists({StylistsQuery? query}) async {
    recordedQueries.add(query);
    if (pendingFetch != null) return pendingFetch!.future;
    if (errorToThrow != null) throw errorToThrow!;

    return catalog.where((s) {
      if (query?.status != null && s.status != query!.status) return false;
      if (query?.gender != null && s.gender != query!.gender) return false;
      return true;
    }).toList();
  }

  @override
  Future<StylistProfile> createStylist({
    required String name,
    required StylistGender gender,
    required String title,
    required String specialization,
    required int experienceYears,
    StylistStatus status = StylistStatus.active,
  }) async {
    createCalls++;
    final created = StylistProfile(
      stylistId: 'st-${catalog.length + 1}',
      name: name,
      gender: gender,
      title: title,
      specialization: specialization,
      experienceYears: experienceYears,
      status: status,
    );
    catalog = [...catalog, created];
    return created;
  }

  @override
  Future<StylistProfile> updateStylist(
    String id, {
    String? name,
    StylistGender? gender,
    String? title,
    String? specialization,
    int? experienceYears,
    StylistStatus? status,
  }) async {
    updateCalls++;
    final idx = catalog.indexWhere((s) => s.stylistId == id);
    final existing = catalog[idx];
    final updated = StylistProfile(
      stylistId: existing.stylistId,
      name: name ?? existing.name,
      gender: gender ?? existing.gender,
      title: title ?? existing.title,
      specialization: specialization ?? existing.specialization,
      experienceYears: experienceYears ?? existing.experienceYears,
      status: status ?? existing.status,
    );
    catalog = [...catalog]..[idx] = updated;
    return updated;
  }
}

Future<void> _pumpStylists(
  WidgetTester tester,
  _FakeStylistsRepository repo, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [stylistsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/admin/stylists'),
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
  testWidgets('Shows loading then renders stylist cards', (tester) async {
    final completer = Completer<List<StylistProfile>>();
    final repo = _FakeStylistsRepository()..pendingFetch = completer;

    await _pumpStylists(tester, repo, settle: false);
    expect(find.byType(AdminStylistManagementScreen), findsOneWidget);

    completer.complete([_nimali, _kavinda]);
    await tester.pumpAndSettle();

    expect(find.byType(AdminStylistCard), findsNWidgets(2));
    expect(find.text('Nimali Fernando'), findsOneWidget);
    expect(find.text('Kavinda Silva'), findsOneWidget);
  });

  testWidgets('Filters by status and gender', (tester) async {
    final repo = _FakeStylistsRepository();
    await _pumpStylists(tester, repo);

    await tester.tap(find.byKey(const Key('stylist_status_chip_Active')));
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.status, StylistStatus.active);
    expect(find.text('Nimali Fernando'), findsOneWidget);
    expect(find.text('Kavinda Silva'), findsNothing);

    await tester.tap(find.byKey(const Key('stylist_status_chip_All')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stylist_gender_chip_Male')));
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.gender, StylistGender.male);
    expect(find.text('Kavinda Silva'), findsOneWidget);
    expect(find.text('Nimali Fernando'), findsNothing);
  });

  testWidgets('Toggles stylist status On Leave', (tester) async {
    final repo = _FakeStylistsRepository();
    await _pumpStylists(tester, repo);

    await tester.tap(find.byKey(const Key('stylist_toggle_st-1')));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(repo.catalog.first.status, StylistStatus.inactive);
  });

  testWidgets('Creates a new stylist through the form', (tester) async {
    final repo = _FakeStylistsRepository();
    await _pumpStylists(tester, repo);

    await tester.tap(find.byKey(const Key('admin_stylists_add_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('stylist_name_field')),
      'Ruwani Perera',
    );
    await tester.enterText(
      find.byKey(const Key('stylist_title_field')),
      'Senior Stylist',
    );
    await tester.enterText(
      find.byKey(const Key('stylist_specialization_field')),
      'Bridal & Balayage',
    );
    await tester.enterText(
      find.byKey(const Key('stylist_experience_field')),
      '6',
    );
    await tester.tap(find.byKey(const Key('stylist_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.text('Ruwani Perera'), findsOneWidget);
  });

  testWidgets('Edits an existing stylist through the form', (tester) async {
    final repo = _FakeStylistsRepository();
    await _pumpStylists(tester, repo);

    await tester.tap(find.byKey(const Key('stylist_edit_st-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('stylist_name_field')),
      'Nimali F. Updated',
    );
    await tester.tap(find.byKey(const Key('stylist_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(find.text('Nimali F. Updated'), findsOneWidget);
  });

  testWidgets('Error state shows Retry and reloads', (tester) async {
    final repo = _FakeStylistsRepository()
      ..errorToThrow = const StylistsException(
        StylistsFailureType.network,
        "Can't reach the server.",
      );
    await _pumpStylists(tester, repo);

    expect(find.text('Unable to load stylists'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminStylistCard), findsNWidgets(2));
  });
}