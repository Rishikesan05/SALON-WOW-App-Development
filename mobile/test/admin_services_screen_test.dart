import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/services/application/services_providers.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/services/data/services_repository.dart';
import 'package:salon_wow/features/services/presentation/admin_services_management_screen.dart';
import 'package:salon_wow/features/services/presentation/widgets/admin_service_widgets.dart';

const _stylist = ServiceStylist(
  stylistId: 'st-1',
  name: 'Kavinda M.',
  gender: 'MALE',
  title: 'Master Stylist',
);

const _sampleServices = <SalonService>[
  SalonService(
    serviceId: 's-1',
    stylistId: 'st-1',
    category: ServiceCategory.men,
    name: 'Classic Beard Trim',
    description: 'Precision shaping and hot towel finish.',
    price: 1200,
    durationMinutes: 20,
    pointsReward: 30,
    stylist: _stylist,
  ),
  SalonService(
    serviceId: 's-2',
    stylistId: 'st-1',
    category: ServiceCategory.women,
    name: 'Signature Hair Styling',
    description: 'Blow-dry and tailored event styling.',
    price: 2500,
    durationMinutes: 45,
    pointsReward: 60,
    isActive: false,
    stylist: _stylist,
  ),
];

class _FakeAdminServicesRepository extends ServicesRepository {
  List<SalonService> catalog;
  Completer<List<SalonService>>? pendingFetch;
  ServicesException? errorToThrow;
  final List<ServiceQuery?> recordedQueries = [];
  int createCalls = 0;
  int updateCalls = 0;
  int deactivateCalls = 0;

  _FakeAdminServicesRepository({List<SalonService>? catalog})
      : catalog = catalog ?? _sampleServices,
        super(ApiClient());

  @override
  Future<List<SalonService>> fetchServices({ServiceQuery? query}) async {
    recordedQueries.add(query);
    if (pendingFetch != null) return pendingFetch!.future;
    if (errorToThrow != null) throw errorToThrow!;
    return catalog.where((s) {
      if (query?.category != null && s.category != query!.category) return false;
      if (query?.isActive != null && s.isActive != query!.isActive) {
        return false;
      }
      final search = query?.search?.trim().toLowerCase();
      if (search != null && search.isNotEmpty) {
        final inName = s.name.toLowerCase().contains(search);
        final inDesc = s.description?.toLowerCase().contains(search) ?? false;
        if (!inName && !inDesc) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<SalonService> createService({
    required String stylistId,
    required ServiceCategory category,
    required String name,
    String? description,
    required double price,
    required int durationMinutes,
    int pointsReward = 0,
    bool isActive = true,
  }) async {
    createCalls++;
    final created = SalonService(
      serviceId: 'new-${catalog.length + 1}',
      stylistId: stylistId,
      category: category,
      name: name,
      description: description,
      price: price,
      durationMinutes: durationMinutes,
      pointsReward: pointsReward,
      isActive: isActive,
    );
    catalog = [...catalog, created];
    return created;
  }

  @override
  Future<SalonService> updateService(
    String id, {
    String? stylistId,
    ServiceCategory? category,
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    int? pointsReward,
    bool? isActive,
  }) async {
    updateCalls++;
    final idx = catalog.indexWhere((s) => s.serviceId == id);
    final existing = catalog[idx];
    final updated = SalonService(
      serviceId: existing.serviceId,
      stylistId: stylistId ?? existing.stylistId,
      category: category ?? existing.category,
      name: name ?? existing.name,
      description: description ?? existing.description,
      price: price ?? existing.price,
      durationMinutes: durationMinutes ?? existing.durationMinutes,
      pointsReward: pointsReward ?? existing.pointsReward,
      isActive: isActive ?? existing.isActive,
      stylist: existing.stylist,
    );
    catalog = [...catalog]..[idx] = updated;
    return updated;
  }

  @override
  Future<SalonService> deactivateService(String id) async {
    deactivateCalls++;
    return updateService(id, isActive: false);
  }
}

Future<void> _pumpAdmin(
  WidgetTester tester,
  _FakeAdminServicesRepository repo, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [servicesRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/admin/services'),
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
  testWidgets('Shows loading skeleton then admin service cards', (tester) async {
    final completer = Completer<List<SalonService>>();
    final repo = _FakeAdminServicesRepository()..pendingFetch = completer;

    await _pumpAdmin(tester, repo, settle: false);
    expect(find.byType(AdminServicesManagementScreen), findsOneWidget);

    completer.complete(_sampleServices);
    await tester.pumpAndSettle();

    expect(find.byType(AdminServiceCard), findsNWidgets(2));
    expect(find.text('Classic Beard Trim'), findsOneWidget);
    expect(find.text('LKR 1,200'), findsOneWidget);
  });

  testWidgets('Filters by active status and search', (tester) async {
    final repo = _FakeAdminServicesRepository();
    await _pumpAdmin(tester, repo);

    await tester.tap(find.byKey(const Key('admin_services_filter_button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('admin_status_active')));
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.isActive, isTrue);
    expect(find.text('Classic Beard Trim'), findsOneWidget);
    expect(find.text('Signature Hair Styling'), findsNothing);

    await tester.enterText(
      find.byKey(const Key('admin_services_search_field')),
      'beard',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.search, 'beard');
  });

  testWidgets('Deactivates an active service', (tester) async {
    final repo = _FakeAdminServicesRepository();
    await _pumpAdmin(tester, repo);

    await tester.tap(find.byKey(const Key('admin_service_toggle_s-1')));
    await tester.pumpAndSettle();

    expect(repo.deactivateCalls, 1);
  });

  testWidgets('Validates and creates a service through the form',
      (tester) async {
    final repo = _FakeAdminServicesRepository();
    await _pumpAdmin(tester, repo);

    await tester.tap(find.text('Add Service'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('admin_service_name_field')),
      'Kids Trim',
    );
    await tester.enterText(
      find.byKey(const Key('admin_service_stylist_field')),
      'st-1',
    );
    await tester.enterText(
      find.byKey(const Key('admin_service_price_field')),
      '1500',
    );
    await tester.enterText(
      find.byKey(const Key('admin_service_duration_field')),
      '30',
    );
    await tester.tap(find.byKey(const Key('admin_service_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
  });

  testWidgets('Error state shows Retry and reloads', (tester) async {
    final repo = _FakeAdminServicesRepository()
      ..errorToThrow = const ServicesException(
        ServicesFailureType.network,
        "Can't reach the server.",
      );
    await _pumpAdmin(tester, repo);

    expect(find.text('Unable to load services'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminServiceCard), findsNWidgets(2));
  });
}