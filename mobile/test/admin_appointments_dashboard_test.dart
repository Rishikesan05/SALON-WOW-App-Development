import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/admin_appointments/application/admin_appointments_providers.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointments_repository.dart';
import 'package:salon_wow/features/admin_appointments/presentation/admin_appointments_dashboard_screen.dart';
import 'package:salon_wow/features/admin_appointments/presentation/widgets/admin_appointment_card.dart';
import 'package:salon_wow/features/admin_appointments/presentation/widgets/admin_appointment_widgets.dart';

const _sampleSummary = AdminDashboardSummary(
  date: '2026-12-27',
  todayAppointments: 4,
  pendingRequests: 1,
  completedAppointments: 1,
  totalCashRevenueLkr: 25000,
  totalCustomers: 12,
  activeStylists: 2,
);

AdminAppointment _appt({
  required String id,
  required AdminAppointmentStatus status,
  required AdminGender gender,
  required String customerName,
  required String serviceName,
  double total = 2500,
  int points = 100,
}) {
  return AdminAppointment(
    appointmentId: id,
    customerId: 'c-$id',
    customerGender: gender,
    stylistId: 'st-1',
    serviceId: 's-$id',
    bookingDate: DateTime(2026, 12, 27),
    startTime: DateTime(2026, 12, 27, 9, 30),
    endTime: DateTime(2026, 12, 27, 10, 15),
    status: status,
    totalAmount: total,
    paymentType: AdminPaymentType.cash,
    pointsToAward: points,
    createdAt: DateTime(2026, 12, 26, 12),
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
      category: 'WOMEN',
    ),
  );
}

final _sampleAppointments = <AdminAppointment>[
  _appt(
    id: 'apt-1',
    status: AdminAppointmentStatus.pending,
    gender: AdminGender.male,
    customerName: 'Kasun Perera',
    serviceName: 'Haircut & Beard Sculpt',
  ),
  _appt(
    id: 'apt-2',
    status: AdminAppointmentStatus.confirmed,
    gender: AdminGender.female,
    customerName: 'Dilani Perera',
    serviceName: 'Botanical Styling & Waves',
    total: 3500,
    points: 150,
  ),
  _appt(
    id: 'apt-3',
    status: AdminAppointmentStatus.completed,
    gender: AdminGender.male,
    customerName: 'Arjun Nair',
    serviceName: 'Classic Fade',
    total: 2000,
    points: 50,
  ),
  _appt(
    id: 'apt-4',
    status: AdminAppointmentStatus.rejected,
    gender: AdminGender.female,
    customerName: 'Tharushi Fernando',
    serviceName: 'Bridal Glow Facial',
    total: 15000,
    points: 0,
  ),
];

class _FakeAdminAppointmentsRepository extends AdminAppointmentsRepository {
  List<AdminAppointment> catalog;
  AdminDashboardSummary summary;
  Completer<AdminAppointmentsPage>? pendingFetch;
  AdminAppointmentsException? errorToThrow;
  final List<AdminAppointmentsQuery?> recordedQueries = [];
  int confirmCalls = 0;
  int rejectCalls = 0;
  int completeCalls = 0;
  String? lastRejectReason;

  _FakeAdminAppointmentsRepository({List<AdminAppointment>? catalog})
      : catalog = List<AdminAppointment>.from(catalog ?? _sampleAppointments),
        summary = _sampleSummary,
        super(ApiClient());

  @override
  Future<AdminDashboardSummary> fetchDashboardSummary() async => summary;

  @override
  Future<AdminAppointmentsPage> fetchAppointments({
    AdminAppointmentsQuery? query,
  }) async {
    recordedQueries.add(query);
    if (pendingFetch != null) return pendingFetch!.future;
    if (errorToThrow != null) throw errorToThrow!;

    final q = query ?? const AdminAppointmentsQuery();
    final filtered = catalog.where((a) {
      if (q.status != null && a.status != q.status) return false;
      if (q.customerGender != null &&
          a.customerGender != q.customerGender) {
        return false;
      }
      return true;
    }).toList();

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
    return _replaceStatus(id, AdminAppointmentStatus.confirmed);
  }

  @override
  Future<AdminAppointment> rejectAppointment(
    String id, {
    String? reason,
  }) async {
    rejectCalls++;
    lastRejectReason = reason;
    return _replaceStatus(id, AdminAppointmentStatus.rejected);
  }

  @override
  Future<AdminAppointment> completeAppointment(String id) async {
    completeCalls++;
    return _replaceStatus(id, AdminAppointmentStatus.completed);
  }

  AdminAppointment _replaceStatus(
    String id,
    AdminAppointmentStatus status,
  ) {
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

Future<void> _pumpDashboard(
  WidgetTester tester,
  _FakeAdminAppointmentsRepository repo, {
  String location = '/admin/appointments',
  bool settle = true,
}) async {
  tester.view.physicalSize = const Size(430, 1600);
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
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _tapKey(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Shows summary and appointment cards after loading',
      (tester) async {
    final completer = Completer<AdminAppointmentsPage>();
    final repo = _FakeAdminAppointmentsRepository()..pendingFetch = completer;

    await _pumpDashboard(tester, repo, settle: false);
    expect(find.byType(AdminAppointmentsDashboardScreen), findsOneWidget);
    expect(find.byType(AdminAppointmentsLoading), findsOneWidget);

    completer.complete(
      AdminAppointmentsPage(
        items: List<AdminAppointment>.from(_sampleAppointments),
        meta: const AdminAppointmentsMeta(
          total: 4,
          page: 1,
          limit: 50,
          totalPages: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AdminAppointmentCard), findsNWidgets(4));
    expect(find.text('Scheduled Today'), findsOneWidget);
    expect(find.text('Pending Requests'), findsOneWidget);
  });

  testWidgets('Filters by status and customer gender', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo);

    await _tapKey(tester, const Key('admin_appt_status_chip_Pending'));
    expect(repo.recordedQueries.last?.status, AdminAppointmentStatus.pending);
    expect(find.byKey(const Key('admin_appt_card_apt-1')), findsOneWidget);
    expect(find.byKey(const Key('admin_appt_card_apt-2')), findsNothing);

    await _tapKey(tester, const Key('admin_appt_status_chip_All'));
    await _tapKey(tester, const Key('admin_appt_gender_chip_Male'));
    expect(repo.recordedQueries.last?.customerGender, AdminGender.male);
    expect(find.byKey(const Key('admin_appt_card_apt-1')), findsOneWidget);
    expect(find.byKey(const Key('admin_appt_card_apt-2')), findsNothing);
  });

  testWidgets('Accepts a pending appointment', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo);

    await _tapKey(tester, const Key('admin_appt_accept_apt-1'));

    expect(repo.confirmCalls, 1);
    expect(
      repo.catalog
          .firstWhere((a) => a.appointmentId == 'apt-1')
          .status,
      AdminAppointmentStatus.confirmed,
    );
    expect(
      find.byKey(const Key('admin_appt_complete_apt-1')),
      findsOneWidget,
    );
  });

  testWidgets('Rejects a pending appointment with a reason', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo);

    await _tapKey(tester, const Key('admin_appt_reject_apt-1'));
    expect(find.text('Reject Appointment'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('admin_appt_reject_reason_field')),
      'Stylist unavailable',
    );
    await _tapKey(tester, const Key('admin_appt_reject_confirm_button'));

    expect(repo.rejectCalls, 1);
    expect(repo.lastRejectReason, 'Stylist unavailable');
  });

  testWidgets('Completes a confirmed appointment after confirmation',
      (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo);

    await _tapKey(tester, const Key('admin_appt_complete_apt-2'));
    expect(find.text('Complete Appointment?'), findsOneWidget);
    await _tapKey(tester, const Key('admin_appt_complete_confirm_button'));

    expect(repo.completeCalls, 1);
  });

  testWidgets('Opens appointment detail sheet on card tap', (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo);

    await tester.tap(find.text('Haircut & Beard Sculpt'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('admin_appt_detail_sheet')), findsOneWidget);
    expect(find.text('Appointment #apt-1'), findsOneWidget);
  });

  testWidgets('Error state shows Retry and reloads appointments',
      (tester) async {
    final repo = _FakeAdminAppointmentsRepository()
      ..errorToThrow = const AdminAppointmentsException(
        AdminAppointmentsFailureType.network,
        "Can't reach the server.",
      );
    await _pumpDashboard(tester, repo);

    expect(find.text('Unable to load appointments'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byType(AdminAppointmentCard), findsNWidgets(4));
  });

  testWidgets('Profile sheet admin entry navigates to appointments dashboard',
      (tester) async {
    final repo = _FakeAdminAppointmentsRepository();
    await _pumpDashboard(tester, repo, location: '/home');

    await tester.tap(find.byKey(const Key('nav_Profile')));
    await tester.pumpAndSettle();
    await _tapKey(tester, const Key('admin_appointments_profile_button'));

    expect(find.byType(AdminAppointmentsDashboardScreen), findsOneWidget);
  });
}