import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../admin_appointments/application/admin_appointments_providers.dart';
import '../../admin_appointments/data/admin_appointment_models.dart';

/// Appointments scheduled for today (local date formatted YYYY-MM-DD).
final adminTodayAppointmentsProvider =
    FutureProvider<List<AdminAppointment>>((ref) async {
  final now = DateTime.now();
  final date =
      '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  final page = await ref
      .watch(adminAppointmentsRepositoryProvider)
      .fetchAppointments(
        query: AdminAppointmentsQuery(bookingDate: date, page: 1, limit: 20),
      );
  return page.items;
});

/// Pending appointment requests preview (first 5).
final adminPendingRequestsPreviewProvider =
    FutureProvider<List<AdminAppointment>>((ref) async {
  final page = await ref
      .watch(adminAppointmentsRepositoryProvider)
      .fetchAppointments(
        query: const AdminAppointmentsQuery(
          status: AdminAppointmentStatus.pending,
          page: 1,
          limit: 5,
        ),
      );
  return page.items;
});