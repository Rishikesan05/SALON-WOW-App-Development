import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../data/admin_appointment_models.dart';
import '../data/admin_appointments_repository.dart';

/// Repository backed by the shared [apiClientProvider].
/// Override in tests with a fake [AdminAppointmentsRepository].
final adminAppointmentsRepositoryProvider =
    Provider<AdminAppointmentsRepository>(
  (ref) => AdminAppointmentsRepository(ref.watch(apiClientProvider)),
);

/// Status filter (`null` = All).
class AdminAppointmentStatusFilterNotifier
    extends Notifier<AdminAppointmentStatus?> {
  @override
  AdminAppointmentStatus? build() => null;

  void select(AdminAppointmentStatus? status) => state = status;

  void clear() => state = null;
}

final adminAppointmentStatusFilterProvider =
    NotifierProvider<AdminAppointmentStatusFilterNotifier,
        AdminAppointmentStatus?>(
  AdminAppointmentStatusFilterNotifier.new,
);

/// Gender filter (`null` = All Genders).
class AdminAppointmentGenderFilterNotifier extends Notifier<AdminGender?> {
  @override
  AdminGender? build() => null;

  void select(AdminGender? gender) => state = gender;

  void clear() => state = null;
}

final adminAppointmentGenderFilterProvider =
    NotifierProvider<AdminAppointmentGenderFilterNotifier, AdminGender?>(
  AdminAppointmentGenderFilterNotifier.new,
);

/// Derived query for the admin appointments list.
/// Page 1, limit 50 is enough for the dashboard view.
final adminAppointmentsQueryProvider = Provider<AdminAppointmentsQuery>((ref) {
  final status = ref.watch(adminAppointmentStatusFilterProvider);
  final gender = ref.watch(adminAppointmentGenderFilterProvider);

  return AdminAppointmentsQuery(
    status: status,
    customerGender: gender,
    page: 1,
    limit: 50,
  );
});

/// Cached page keyed by [AdminAppointmentsQuery] equality.
final adminAppointmentsPageProvider =
    FutureProvider.family<AdminAppointmentsPage, AdminAppointmentsQuery>(
  (ref, query) {
    return ref
        .watch(adminAppointmentsRepositoryProvider)
        .fetchAppointments(query: query);
  },
);

/// Flat list used by the screen; watches the current query.
final adminAppointmentsListProvider =
    FutureProvider<List<AdminAppointment>>((ref) {
  final query = ref.watch(adminAppointmentsQueryProvider);
  return ref.watch(adminAppointmentsPageProvider(query).future).then(
        (page) => page.items,
      );
});

/// Dashboard summary (today counts, pending count, revenue, customers, stylists).
final adminDashboardSummaryProvider =
    FutureProvider<AdminDashboardSummary>((ref) {
  return ref.watch(adminAppointmentsRepositoryProvider).fetchDashboardSummary();
});

/// Total pending requests derived from the unfiltered admin list.
/// Kept separate so dashboard card can show the count even when a status filter
/// is applied to the list below.
final adminPendingCountProvider = FutureProvider<int>((ref) async {
  final page = await ref
      .watch(adminAppointmentsRepositoryProvider)
      .fetchAppointments(
        query: const AdminAppointmentsQuery(
          status: AdminAppointmentStatus.pending,
          page: 1,
          limit: 1,
        ),
      );
  return page.meta.total;
});