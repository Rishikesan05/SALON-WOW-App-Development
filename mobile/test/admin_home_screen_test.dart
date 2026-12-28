import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/admin_appointments/application/admin_appointments_providers.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointments_repository.dart';
import 'package:salon_wow/features/admin_appointments/presentation/widgets/admin_appointment_card.dart';
import 'package:salon_wow/features/admin_home/presentation/admin_home_screen.dart';

const _summary = AdminDashboardSummary(
  date: '2026-12-27',
  todayAppointments: 1,
  pendingRequests: 1,
  completedAppointments: 2,
  totalCashRevenueLkr: 25000,
  totalCustomers: 12,
  activeStylists: 2,
);

AdminAppointment _appointment({
  required String id,
  required AdminAppointmentStatus status,
  required DateTime bookingDate,
  required String customerName,
  required String serviceName,
}) {
  return AdminAppointment(
    appointmentId: id,
    customerId: 'c-$id',
    customerGender: AdminGender.male,
    stylistId: 'st-1',
    serviceId: 's-$id',
    bookingDate: bookingDate,
    startTime: DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
      9,
      30,
    ),
    endTime: DateTime(
      bookingDate.year,
      bookingDate.month,
      bookingDate.day,
      10,
      15,
    ),
    status: status,
    totalAmount: 2500,
    paymentType: AdminPaymentType.cash,
    pointsToAward: 100,
    customer: AdminAppointmentCustomer(
      userId: 'c-$id',
      fullName: customerName,
      phone: '+94 77 123 4567',
      email: '$id@example.com',
      loyaltyTier: 'SILVER',
    ),
    stylist: const AdminAppointmentStylist(
      stylistId: 'st-1',
      name: 'Nimali Fernando',
      gender: 'FEMALE',
      title: 'Master Stylist',
    ),
    service: AdminAppointmentService(
      serviceId: 's-$id',
      name: serviceName,
      category: 'MEN',
    ),
  );
}

class _FakeAdminAppointmentsRepository extends AdminAppointmentsRepository {
  List<AdminAppointment> catalog;
  bool throwOnSummary = false;
  int confirmCalls = 0;
  int rejectCalls = 0;
  String? lastRejectReason;

  _FakeAdminAppointmentsRepository({List<AdminAppointment>? catalog})
      : catalog = catalog ?? _defaultCatalog(),
        super(ApiClient());

  static List<AdminAppointment> _defaultCatalog() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return [
      _appointment(
        id: 'apt-p1',
        status: AdminAppointmentStatus.pending,
        bookingDate: today.add(const Duration(days: 1)),
        customerName: 'Kasun Perera',
        serviceName: 'Haircut & Beard Sculpt',
      ),
      _appointment(
        id: 'apt-c1',
        status: AdminAppointmentStatus.confirmed,
        bookingDate: today,
        customerName: 'Dilani Perera',
        serviceName: 'Botanical Styling & Waves',
      ),
    ];
  }

  @override
  Future<AdminDashboardSummary> fetchDashboardSummary() async {
    if (throwOnSummary) {
      throw const AdminAppointmentsException(
        AdminAppointmentsFailureType.network,
        "Can't reach the server.",
      );
    }
    return _summary;
  }

  @override
  Future<AdminAppointmentsPage> fetchAppointments({
    AdminAppointmentsQuery? query,
  }) async {
    final q = query ?? const AdminAppointmentsQuery();
    final now = DateTime.now();
    final todayStr =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    List<AdminAppointment> filtered;
    if (q.status == AdminAppointmentStatus.pending) {
      filtered = catalog
          .where((a) => a.status == AdminAppointmentStatus.pending)
          .toList();
    } else if (q.bookingDate == todayStr) {
      filtered = catalog.where((a) {
        final d = a.bookingDate;
        final s =
            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        return s == todayStr;
      }).toList();
    } else {
      filtered = List<AdminAppointment>.from(catalog);
    }

    return AdminAppointmentsPage(
      items: filtered,
      meta: AdminAppointmentsMeta(
        total: filtered.length,
        page: q.page,
        limit: q.limit,
        totalPages: filtered.isEmpty ? 0 : 1,
      ),
    );
  }

  @override
  Future<AdminAppointment> confirmAppointment(String id) async {
    confirmCalls++;
    return _updateStatus(id, AdminAppointmentStatus.confirmed);
  }

  @override
  Future<AdminAppointment> rejectAppointment(String id, {String? reason}) async {
    rejectCalls++;
    lastRejectReason = reason;
    return _updateStatus(id, AdminAppointmentStatus.rejected);
  }

  @override
  Future<AdminAppointment> completeAppointment(String id) async {
    return _updateStatus(id, AdminAppointmentStatus.completed);
  }

  AdminAppointment _updateStatus(String id, AdminAppointmentStatus status) {
    final index = catalog.indexWhere((a) => a.appointmentId == id);
    final existing = catalog[index];
    final updated = AdminAppointment(
      appointmentId: existing.appointmentId,
      customerId: existing.customerId,
      customerGender: existing.customerGender,
      stylistId: existing.stylistId,
      serviceId: existing.serviceId,
      offerId: existing.offerId,
      bookingDate: existing.bookingDate,
      startTime: existing.startTime,
      endTime: existing.endTime,
      status: status,
      totalAmount: existing.totalAmount,
      paymentType: existing.paymentType,
      pointsToAward: existing.pointsToAward,
      createdAt: existing.createdAt,
      customer: existing.customer,
      stylist: existing.stylist,
      service: existing.service,
      offer: existing.offer,
    );
    catalog = [...catalog]..[index] = updated;
    return updated;
  }
}

Future<void> _pumpAdminHome(
  WidgetTester tester,
  _FakeAdminAppointmentsRepository repo, {
  String location = '/admin/home',
}) async {
  tester.view.physicalSize = const Size(430, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminAppointmentsRepositoryProvider.overrideWithValue(repo),
      ],
      child: MaterialApp.router(
        routerConfig: createAppRouter(initialLocation: location),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Admin Home renders greeting, operations card, pending and schedule',
      (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpAdminHome(tester, repo);

    expect(find.byType(AdminHomeScreen), findsOneWidget);
    expect(find.byKey(const Key('admin_home_operations_card')), findsOneWidget);
    expect(find.byKey(const Key('admin_home_block_day_button')), findsOneWidget);
    expect(find.text('Pending Requests'), findsAtLeastNWidgets(1));
    expect(find.text("Today's Schedule"), findsOneWidget);
    expect(find.byKey(const Key('admin_appt_card_apt-p1')), findsOneWidget);
    expect(find.byKey(const Key('admin_today_card_apt-c1')), findsOneWidget);
  });

  testWidgets('Accepts a pending request from Admin Home', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpAdminHome(tester, repo);

    await tester.tap(find.byKey(const Key('admin_appt_accept_apt-p1')));
    await tester.pumpAndSettle();

    expect(repo.confirmCalls, 1);
    expect(
      repo.catalog.firstWhere((a) => a.appointmentId == 'apt-p1').status,
      AdminAppointmentStatus.confirmed,
    );
  });

  testWidgets('Rejects a pending request with a reason', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpAdminHome(tester, repo);

    await tester.tap(find.byKey(const Key('admin_appt_reject_apt-p1')));
    await tester.pumpAndSettle();
    expect(find.text('Reject Appointment'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('admin_appt_reject_reason_field')),
      'Stylist unavailable',
    );
    await tester.tap(find.byKey(const Key('admin_appt_reject_confirm_button')));
    await tester.pumpAndSettle();

    expect(repo.rejectCalls, 1);
    expect(repo.lastRejectReason, 'Stylist unavailable');
  });

  testWidgets('Shows error banner when summary fails', (tester) async {
    final repo = _FakeAdminAppointmentsRepository()..throwOnSummary = true;
    await _pumpAdminHome(tester, repo);

    expect(find.text('Unable to load dashboard summary.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Profile sheet admin entry navigates to Admin Home', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpAdminHome(tester, repo, location: '/home');

    await tester.tap(find.byKey(const Key('nav_Profile')));
    await tester.pumpAndSettle();

    final entry = find.byKey(const Key('admin_home_entry_button'));
    await tester.ensureVisible(entry);
    await tester.pumpAndSettle();
    await tester.tap(entry);
    await tester.pumpAndSettle();

    expect(find.byType(AdminHomeScreen), findsOneWidget);
  });
}