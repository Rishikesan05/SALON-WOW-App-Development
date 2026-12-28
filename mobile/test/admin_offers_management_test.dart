import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/offers/application/admin_offers_providers.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';
import 'package:salon_wow/features/offers/data/offers_repository.dart';
import 'package:salon_wow/features/offers/presentation/admin_offers_management_screen.dart';
import 'package:salon_wow/features/offers/presentation/widgets/admin_offer_widgets.dart';

const _stylist = OfferStylist(
  stylistId: 'st-1',
  name: 'Kavinda M.',
  gender: 'MALE',
  title: 'Master Stylist',
);

Offer _offer({
  required String id,
  required String title,
  required OfferStatus status,
  OfferTargetTier tier = OfferTargetTier.all,
  double cashPrice = 4675,
  int pointsCost = 500,
}) {
  return Offer(
    offerId: id,
    stylistId: 'st-1',
    title: title,
    description: 'Organic detox ritual & blowout',
    cashPrice: cashPrice,
    pointsCost: pointsCost,
    validUntil: DateTime(DateTime.now().year + 1, 10, 15),
    targetTier: tier,
    status: status,
    stylist: _stylist,
  );
}

List<Offer> _defaultOffers() => [
      _offer(
        id: 'o-1',
        title: 'Midweek Scalp & Style',
        status: OfferStatus.active,
      ),
      _offer(
        id: 'o-2',
        title: 'New Guest Welcome',
        status: OfferStatus.expired,
        tier: OfferTargetTier.silver,
        cashPrice: 0,
        pointsCost: 0,
      ),
    ];

class _FakeOffersRepository extends OffersRepository {
  List<Offer> catalog;
  Completer<List<Offer>>? pendingFetch;
  OffersException? errorToThrow;
  final List<OffersQuery?> recordedQueries = [];
  int createCalls = 0;
  int updateCalls = 0;
  int expireCalls = 0;

  _FakeOffersRepository({List<Offer>? catalog})
      : catalog = catalog ?? _defaultOffers(),
        super(ApiClient());

  @override
  Future<List<Offer>> fetchOffers({OffersQuery? query}) async {
    recordedQueries.add(query);
    if (pendingFetch != null) return pendingFetch!.future;
    if (errorToThrow != null) throw errorToThrow!;

    return catalog.where((o) {
      if (query?.status != null && o.status != query!.status) return false;
      if (query?.targetTier != null && o.targetTier != query!.targetTier) {
        return false;
      }
      if (query?.includeExpired != true && query?.status == null) {
        if (o.status != OfferStatus.active) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<Offer> createOffer({
    required String stylistId,
    required String title,
    String? description,
    required double cashPrice,
    required int pointsCost,
    required DateTime validUntil,
    OfferTargetTier targetTier = OfferTargetTier.all,
    OfferStatus status = OfferStatus.active,
  }) async {
    createCalls++;
    final created = Offer(
      offerId: 'o-${catalog.length + 1}',
      stylistId: stylistId,
      title: title,
      description: description,
      cashPrice: cashPrice,
      pointsCost: pointsCost,
      validUntil: validUntil,
      targetTier: targetTier,
      status: status,
      stylist: _stylist,
    );
    catalog = [...catalog, created];
    return created;
  }

  @override
  Future<Offer> updateOffer(
    String id, {
    String? stylistId,
    String? title,
    String? description,
    double? cashPrice,
    int? pointsCost,
    DateTime? validUntil,
    OfferTargetTier? targetTier,
    OfferStatus? status,
  }) async {
    updateCalls++;
    final idx = catalog.indexWhere((o) => o.offerId == id);
    final existing = catalog[idx];
    final updated = Offer(
      offerId: existing.offerId,
      stylistId: stylistId ?? existing.stylistId,
      title: title ?? existing.title,
      description: description ?? existing.description,
      cashPrice: cashPrice ?? existing.cashPrice,
      pointsCost: pointsCost ?? existing.pointsCost,
      validUntil: validUntil ?? existing.validUntil,
      targetTier: targetTier ?? existing.targetTier,
      status: status ?? existing.status,
      stylist: existing.stylist,
    );
    catalog = [...catalog]..[idx] = updated;
    return updated;
  }

  @override
  Future<Offer> expireOffer(String id) async {
    expireCalls++;
    return updateOffer(id, status: OfferStatus.expired);
  }
}

Future<void> _pumpOffers(
  WidgetTester tester,
  _FakeOffersRepository repo, {
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [offersRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: '/admin/offers'),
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
  testWidgets('Shows loading then renders offer cards', (tester) async {
    final completer = Completer<List<Offer>>();
    final repo = _FakeOffersRepository()..pendingFetch = completer;

    await _pumpOffers(tester, repo, settle: false);
    expect(find.byType(AdminOffersManagementScreen), findsOneWidget);

    completer.complete(_defaultOffers());
    await tester.pumpAndSettle();

    expect(find.byType(AdminOfferCard), findsNWidgets(2));
    expect(find.text('Midweek Scalp & Style'), findsOneWidget);
    expect(find.text('New Guest Welcome'), findsOneWidget);
  });

  testWidgets('Filters by status and tier', (tester) async {
    final repo = _FakeOffersRepository();
    await _pumpOffers(tester, repo);

    await tester.tap(find.byKey(const Key('offer_status_chip_Active')));
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.status, OfferStatus.active);
    expect(find.text('Midweek Scalp & Style'), findsOneWidget);
    expect(find.text('New Guest Welcome'), findsNothing);

        await tester.tap(find.byKey(const Key('offer_status_chip_All')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('admin_offers_tier_filter_button')));
    await tester.pumpAndSettle();

    final silverChip =
        find.byKey(const Key('offer_tier_chip_Silver Member'));
    await tester.ensureVisible(silverChip);
    await tester.pumpAndSettle();
    await tester.tap(silverChip);
    await tester.pumpAndSettle();
    expect(repo.recordedQueries.last?.targetTier, OfferTargetTier.silver);
    expect(find.text('New Guest Welcome'), findsOneWidget);
    expect(find.text('Midweek Scalp & Style'), findsNothing);
  });

  testWidgets('Deactivates an active offer', (tester) async {
    final repo = _FakeOffersRepository();
    await _pumpOffers(tester, repo);

    await tester.tap(find.byKey(const Key('offer_toggle_o-1')));
    await tester.pumpAndSettle();

    expect(repo.expireCalls, 1);
    expect(repo.catalog.first.status, OfferStatus.expired);
  });

  testWidgets('Creates an offer through the form', (tester) async {
    final repo = _FakeOffersRepository();
    await _pumpOffers(tester, repo);

    await tester.tap(find.byKey(const Key('admin_offers_add_button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('offer_title_field')),
      'Weekend Glow Package',
    );
    await tester.enterText(
      find.byKey(const Key('offer_stylist_field')),
      'st-1',
    );
    await tester.enterText(
      find.byKey(const Key('offer_cash_price_field')),
      '3800',
    );
    await tester.enterText(
      find.byKey(const Key('offer_points_field')),
      '400',
    );
    await tester.tap(find.byKey(const Key('offer_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.createCalls, 1);
    expect(find.text('Weekend Glow Package'), findsOneWidget);
  });

  testWidgets('Edits an existing offer', (tester) async {
    final repo = _FakeOffersRepository();
    await _pumpOffers(tester, repo);

    await tester.tap(find.byKey(const Key('offer_edit_o-1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('offer_title_field')),
      'Midweek Scalp & Style Updated',
    );
    await tester.tap(find.byKey(const Key('offer_submit_button')));
    await tester.pumpAndSettle();

    expect(repo.updateCalls, 1);
    expect(find.text('Midweek Scalp & Style Updated'), findsOneWidget);
  });

  testWidgets('Error state shows Retry and reloads', (tester) async {
    final repo = _FakeOffersRepository()
      ..errorToThrow = const OffersException(
        OffersFailureType.network,
        "Can't reach the server.",
      );
    await _pumpOffers(tester, repo);

    expect(find.text('Unable to load offers'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminOfferCard), findsNWidgets(2));
  });
}