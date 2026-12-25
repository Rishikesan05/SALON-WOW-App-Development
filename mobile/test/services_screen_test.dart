import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/services/application/services_providers.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/services/data/services_repository.dart';
import 'package:salon_wow/features/services/presentation/customer_services_screen.dart';
import 'package:salon_wow/features/services/presentation/widgets/service_card.dart';
import 'package:salon_wow/features/services/presentation/widgets/services_widgets.dart';

const _kavinda = ServiceStylist(
  stylistId: 'st-1',
  name: 'Kavinda M.',
  gender: 'MALE',
  title: 'Master Stylist',
);

const _nimali = ServiceStylist(
  stylistId: 'st-2',
  name: 'Nimali P.',
  gender: 'FEMALE',
  title: 'Senior Stylist',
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
    stylist: _kavinda,
  ),
  SalonService(
    serviceId: 's-2',
    stylistId: 'st-2',
    category: ServiceCategory.women,
    name: 'Signature Hair Styling',
    description: 'Blow-dry and tailored event styling.',
    price: 2500.5,
    durationMinutes: 45,
    pointsReward: 60,
    stylist: _nimali,
  ),
  SalonService(
    serviceId: 's-3',
    stylistId: 'st-1',
    category: ServiceCategory.kids,
    name: 'Junior Cut',
    description: 'Gentle haircut for kids under 12.',
    price: 900,
    durationMinutes: 20,
    pointsReward: 20,
    stylist: _kavinda,
  ),
  SalonService(
    serviceId: 's-4',
    stylistId: 'st-2',
    category: ServiceCategory.unisex,
    name: 'Keratin Care',
    description: 'Deep smoothing salon treatment.',
    price: 4500,
    durationMinutes: 60,
    pointsReward: 100,
    stylist: _nimali,
  ),
];

/// In-memory stand-in so widget tests never hit the real backend.
class _FakeServicesRepository extends ServicesRepository {
  Completer<List<SalonService>>? pendingFetch;
  ServicesException? errorToThrow;
  final List<ServiceQuery?> recordedQueries = [];
  List<SalonService> catalog;

  _FakeServicesRepository({List<SalonService>? catalog})
      : catalog = catalog ?? _sampleServices,
        super(ApiClient());

  @override
  Future<List<SalonService>> fetchServices({ServiceQuery? query}) async {
    recordedQueries.add(query);
    if (pendingFetch != null) {
      return pendingFetch!.future;
    }
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return catalog.where((service) {
      if (query?.isActive == true && !service.isActive) return false;
      if (query?.category != null && service.category != query!.category) {
        return false;
      }
      final search = query?.search?.trim().toLowerCase();
      if (search != null && search.isNotEmpty) {
        final inName = service.name.toLowerCase().contains(search);
        final inDesc =
            service.description?.toLowerCase().contains(search) ?? false;
        if (!inName && !inDesc) return false;
      }
      return true;
    }).toList();
  }
}

Future<void> _pumpApp(
  WidgetTester tester,
  _FakeServicesRepository repo, {
  String location = '/services',
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [servicesRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: location),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Finder _categoryChip(String label) => find.descendant(
      of: find.byType(ServiceCategoryChips),
      matching: find.text(label),
    );

void main() {
  group('SalonService model & formatting', () {
    test('parses price robustly from both String and num', () {
      final fromString = SalonService.fromJson({
        'service_id': 's-str',
        'stylist_id': 'st-1',
        'category': 'MEN',
        'name': 'Fade Cut',
        'price': '2000.50',
        'duration_minutes': 30,
        'points_reward': 50,
        'is_active': true,
      });
      final fromNum = SalonService.fromJson({
        'service_id': 's-num',
        'stylist_id': 'st-1',
        'category': 'WOMEN',
        'name': 'Trim',
        'price': 1500,
        'duration_minutes': 25,
      });

      expect(fromString.price, 2000.5);
      expect(fromString.category, ServiceCategory.men);
      expect(fromNum.price, 1500.0);
      expect(fromNum.category, ServiceCategory.women);
    });

    test('formatLkrPrice handles whole and fractional amounts', () {
      expect(formatLkrPrice(2000), 'LKR 2,000');
      expect(formatLkrPrice(2500.5), 'LKR 2,500.50');
      expect(formatLkrPrice(0), 'LKR 0');
    });
  });

  testWidgets('Shows loading skeleton then renders service cards on data',
      (tester) async {
    final completer = Completer<List<SalonService>>();
    final repo = _FakeServicesRepository()..pendingFetch = completer;

    await _pumpApp(tester, repo, settle: false);

    expect(find.byType(ServiceListLoading), findsOneWidget);
    expect(repo.recordedQueries.length, 1);
    expect(repo.recordedQueries.first?.isActive, isTrue);

    completer.complete(_sampleServices);
    await tester.pumpAndSettle();

    expect(find.byType(ServiceListLoading), findsNothing);
    expect(find.byType(ServiceCard), findsNWidgets(4));
    expect(find.text('Classic Beard Trim'), findsOneWidget);
    expect(find.text('LKR 1,200'), findsOneWidget);
    expect(find.text('LKR 2,500.50'), findsOneWidget);
    expect(find.text('20 min'), findsNWidgets(2));
    expect(find.text('Kavinda M.'), findsNWidgets(2));
    expect(find.text('+30 pts'), findsOneWidget);
  });

  testWidgets('Category filter queries selected category and caches All list',
      (tester) async {
    final repo = _FakeServicesRepository();
    await _pumpApp(tester, repo);

    expect(repo.recordedQueries.length, 1);
    expect(repo.recordedQueries.first?.category, isNull);
    expect(repo.recordedQueries.first?.isActive, isTrue);
    expect(find.byType(ServiceCard), findsNWidgets(4));

    await tester.tap(_categoryChip('Men'));
    await tester.pumpAndSettle();

    expect(repo.recordedQueries.length, 2);
    expect(repo.recordedQueries.last?.category, ServiceCategory.men);
    expect(repo.recordedQueries.last?.isActive, isTrue);
    expect(find.text('Classic Beard Trim'), findsOneWidget);
    expect(find.text('Signature Hair Styling'), findsNothing);

    // Switching back to All reuses cached family entry with no extra fetch.
    await tester.tap(_categoryChip('All'));
    await tester.pumpAndSettle();

    expect(repo.recordedQueries.length, 2);
    expect(find.byType(ServiceCard), findsNWidgets(4));
  });

  testWidgets('Search debounces input for 300ms and clear resets immediately',
      (tester) async {
    final repo = _FakeServicesRepository();
    await _pumpApp(tester, repo);

    expect(repo.recordedQueries.length, 1);

    await tester.enterText(find.byKey(const Key('services_search_field')), 'beard');
    await tester.pump(const Duration(milliseconds: 150));

    // Debounce has not elapsed yet.
    expect(repo.recordedQueries.length, 1);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    expect(repo.recordedQueries.length, 2);
    expect(repo.recordedQueries.last?.search, 'beard');
    expect(repo.recordedQueries.last?.isActive, isTrue);
    expect(find.text('Classic Beard Trim'), findsOneWidget);
    expect(find.text('Keratin Care'), findsNothing);

    await tester.tap(find.byKey(const Key('services_clear_search')));
    await tester.pumpAndSettle();

    // Cached unfiltered list is restored without another API call.
    expect(repo.recordedQueries.length, 2);
    expect(find.byType(ServiceCard), findsNWidgets(4));
  });

  testWidgets('Empty state shows Clear filters and resets category and search',
      (tester) async {
    final repo = _FakeServicesRepository();
    await _pumpApp(tester, repo);

    await tester.tap(_categoryChip('Kids'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('services_search_field')),
      'nonexistent',
    );
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.byType(ServiceEmptyState), findsOneWidget);
    expect(find.text('No services found'), findsOneWidget);
    expect(find.text('Clear filters'), findsOneWidget);

    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();

    expect(find.byType(ServiceEmptyState), findsNothing);
    expect(find.byType(ServiceCard), findsNWidgets(4));
  });

  testWidgets('Error state displays message and Retry reloads services',
      (tester) async {
    final repo = _FakeServicesRepository()
      ..errorToThrow = const ServicesException(
        ServicesFailureType.network,
        "Can't reach the server. Check your connection and try again.",
      );
    await _pumpApp(tester, repo);

    expect(find.byType(ServiceErrorState), findsOneWidget);
    expect(find.text('Unable to load services'), findsOneWidget);
    expect(
      find.text(
        "Can't reach the server. Check your connection and try again.",
      ),
      findsOneWidget,
    );

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(ServiceErrorState), findsNothing);
    expect(find.byType(ServiceCard), findsNWidgets(4));
  });

  testWidgets('Customer Home Services tab and See all navigate to Services',
      (tester) async {
    final repo = _FakeServicesRepository();
    await _pumpApp(tester, repo, location: '/home');

    // Bottom navigation tab.
    await tester.tap(find.byKey(const Key('nav_Services')));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerServicesScreen), findsOneWidget);
    expect(find.text('Classic Beard Trim'), findsOneWidget);

    // Back returns to Customer Home.
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Book an Appointment'), findsOneWidget);

    // "See all" CTA on Popular Services section.
    await tester.ensureVisible(find.text('See all'));
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(find.byType(CustomerServicesScreen), findsOneWidget);
    expect(find.byType(ServiceCard), findsNWidgets(4));
  });
}
