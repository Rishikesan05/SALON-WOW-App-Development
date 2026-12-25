import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/application/auth_providers.dart';
import '../../services/data/service_models.dart';
import '../data/booking_models.dart';
import '../data/booking_repository.dart';

/// Booking repository backed by [apiClientProvider].
/// Override in widget tests to inject an in-memory fake repository.
final bookingRepositoryProvider = Provider<BookingRepository>(
  (ref) => BookingRepository(ref.watch(apiClientProvider)),
);

/// Currently selected service on Screen 21 (`CustomerServicesScreen`) for the
/// sticky bottom "1 Selected • Schedule ->" bar.
class SelectedBookingServiceNotifier extends Notifier<SalonService?> {
  @override
  SalonService? build() => null;

  void select(SalonService service) => state = service;

  void toggle(SalonService service) {
    if (state?.serviceId == service.serviceId) {
      state = null;
    } else {
      state = service;
    }
  }

  void clear() => state = null;
}

final selectedBookingServiceProvider =
    NotifierProvider<SelectedBookingServiceNotifier, SalonService?>(
  SelectedBookingServiceNotifier.new,
);

/// Fetches available/booked time slots for a stylist & date (`Screen 22`).
final stylistAvailabilityProvider = FutureProvider.autoDispose
    .family<StylistDayAvailability, AvailabilityRequest>((ref, request) {
  return ref.watch(bookingRepositoryProvider).fetchAvailability(request);
});

/// Fetches the signed-in customer's appointments (`GET /appointments/my`).
final myAppointmentsProvider =
    FutureProvider.autoDispose<List<CustomerAppointment>>((ref) {
  return ref.watch(bookingRepositoryProvider).fetchMyAppointments();
});
