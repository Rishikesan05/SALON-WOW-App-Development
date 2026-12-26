import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';
import 'package:salon_wow/core/router/app_router.dart';
import 'package:salon_wow/features/auth/application/auth_providers.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/application/booking_providers.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/booking/data/booking_repository.dart';
import 'package:salon_wow/features/services/application/services_providers.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/services/data/services_repository.dart';

const _nethmi = ServiceStylist(
  stylistId: '11111111-1111-4111-8111-111111111111',
  name: 'Nethmi Rathnayake',
  gender: 'FEMALE',
  title: 'Senior Stylist',
);

const _botanicalService = SalonService(
  serviceId: '22222222-2222-4222-8222-222222222222',
  stylistId: '11111111-1111-4111-8111-111111111111',
  category: ServiceCategory.women,
  name: 'Botanical Styling & Waves',
  description: 'Nourishing wash, botanical shine, and soft textured waves.',
  price: 2500,
  durationMinutes: 45,
  pointsReward: 25,
  stylist: _nethmi,
);

class _FakeServicesRepository extends ServicesRepository {
  _FakeServicesRepository() : super(ApiClient());

  @override
  Future<List<SalonService>> fetchServices({ServiceQuery? query}) async {
    return const <SalonService>[_botanicalService];
  }
}

class _FakeBookingRepository extends BookingRepository {
  BookingDraft? lastCreatedDraft;
  final List<CustomerAppointment> storedAppointments = <CustomerAppointment>[];

  _FakeBookingRepository() : super(ApiClient());

  @override
  Future<StylistDayAvailability> fetchAvailability(
    AvailabilityRequest request,
  ) async {
    // 03:30 UTC -> 09:00 AM Colombo; 05:00 UTC -> 10:30 AM; 07:30 UTC -> 01:00 PM
    return StylistDayAvailability.fromJson(<String, dynamic>{
      'stylist_id': request.stylistId,
      'stylist_name': 'Nethmi Rathnayake',
      'stylist_gender': 'FEMALE',
      'date': request.dateYmd,
      'duration_minutes': request.durationMinutes,
      'slots': <Map<String, dynamic>>[
        <String, dynamic>{
          'start_time': '${request.dateYmd}T03:30:00.000Z',
          'end_time': '${request.dateYmd}T04:15:00.000Z',
          'status': 'AVAILABLE',
        },
        <String, dynamic>{
          'start_time': '${request.dateYmd}T05:00:00.000Z',
          'end_time': '${request.dateYmd}T05:45:00.000Z',
          'status': 'AVAILABLE',
        },
        <String, dynamic>{
          'start_time': '${request.dateYmd}T06:00:00.000Z',
          'end_time': '${request.dateYmd}T06:45:00.000Z',
          'status': 'BOOKED',
        },
        <String, dynamic>{
          'start_time': '${request.dateYmd}T07:30:00.000Z',
          'end_time': '${request.dateYmd}T08:15:00.000Z',
          'status': 'AVAILABLE',
        },
      ],
    });
  }

  @override
  Future<CustomerAppointment> createAppointment(BookingDraft draft) async {
    lastCreatedDraft = draft;
    final created = CustomerAppointment(
      appointmentId: 'WOW-84920',
      bookingDate: draft.selectedDate,
      startTime: draft.selectedSlot.startTime,
      endTime: draft.selectedSlot.endTime,
      status: AppointmentLifecycleStatus.pending,
      totalAmount: draft.service.price,
      paymentType: 'CASH',
      pointsToAward: draft.service.pointsReward,
      serviceName: draft.service.name,
      durationMinutes: draft.service.durationMinutes,
      stylistName: draft.stylistName,
      stylistTitle: draft.stylistTitle,
    );
    storedAppointments.insert(0, created);
    return created;
  }

  @override
  Future<List<CustomerAppointment>> fetchMyAppointments() async {
    return storedAppointments;
  }
}

void main() {
  group('Booking Colombo time & date helpers', () {
    test('formats UTC timestamps accurately into Sri Lanka 12h time', () {
      final morningUtc = DateTime.parse('2026-10-24T05:00:00.000Z');
      final afternoonUtc = DateTime.parse('2026-10-24T07:30:00.000Z');

      expect(formatColomboTime12h(morningUtc), '10:30 AM');
      expect(formatColomboTime12h(afternoonUtc), '01:00 PM');
      expect(formatBookingDateYmd(DateTime(2026, 10, 24)), '2026-10-24');
    });
  });

  testWidgets(
    'End-to-end flow: Screen 21 Services -> Screen 22 Select Date & Time -> Screen 23 Summary -> Screen 24 Booking Confirmed -> My Bookings',
    (tester) async {
      tester.view.physicalSize = const Size(430, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final servicesRepo = _FakeServicesRepository();
      final bookingRepo = _FakeBookingRepository();

      final container = ProviderContainer(
        overrides: [
          servicesRepositoryProvider.overrideWithValue(servicesRepo),
          bookingRepositoryProvider.overrideWithValue(bookingRepo),
        ],
      );
      addTearDown(container.dispose);

      container.read(sessionProvider.notifier).setSession(
            const AuthSession(
              accessToken: 'jwt-token',
              refreshToken: 'refresh-token',
              user: AuthUser(
                userId: 'u-1',
                fullName: 'Kasun Perera',
                phone: '+94771234567',
                email: 'kasun@gmail.com',
                role: 'CUSTOMER',
                loyaltyPoints: 250,
                aiCredits: 2,
              ),
            ),
          );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: createAppRouter(initialLocation: '/services'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // ─── Screen 21: Select service & reveal sticky "1 Selected • Schedule" bar ───
      expect(find.text('Botanical Styling & Waves'), findsOneWidget);
      await tester.tap(
        find.byKey(const Key('book_service_22222222-2222-4222-8222-222222222222')),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 Selected'), findsOneWidget);
      expect(find.text('Schedule'), findsOneWidget);

      await tester.tap(find.byKey(const Key('services_schedule_btn')));
      await tester.pumpAndSettle();

      // ─── Screen 22: Select Date & Time ───
      expect(find.text('Select Date & Time'), findsOneWidget);
      expect(find.text('Available Time'), findsOneWidget);
      expect(find.text('MORNING'), findsOneWidget);
      expect(find.text('AFTERNOON'), findsOneWidget);
      expect(find.text('10:30 AM'), findsOneWidget);
      expect(find.text('01:00 PM'), findsOneWidget);

      // Select 10:30 AM slot
      await tester.tap(find.byKey(const Key('slot_10:30 AM')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('review_booking_summary_btn')));
      await tester.pumpAndSettle();

      // ─── Screen 23: Booking Summary ───
      expect(find.text('Booking Summary'), findsOneWidget);
      expect(find.text('APPOINTMENT'), findsOneWidget);
      expect(find.text('Nethmi Rathnayake'), findsOneWidget);
      expect(find.text('Kasun Perera'), findsOneWidget);
      expect(
        find.text('Earn +25 WOW Points & +2 AI Credits'),
        findsOneWidget,
      );
      expect(find.text('Total Payable'), findsOneWidget);

      await tester.tap(find.byKey(const Key('confirm_booking_btn')));
      await tester.pumpAndSettle();

      // ─── Screen 24: Booking Confirmed ───
      expect(bookingRepo.lastCreatedDraft?.service.serviceId,
          '22222222-2222-4222-8222-222222222222');
      expect(find.text('Booking Confirmed'), findsNWidgets(2));
      expect(find.text('#WOW-84920'), findsOneWidget);
      expect(find.text('View My Bookings'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);

      // Navigate to My Bookings (/bookings)
      await tester.tap(find.byKey(const Key('view_my_bookings_btn')));
      await tester.pumpAndSettle();

      expect(find.text('My Bookings'), findsOneWidget);
      expect(find.text('#WOW-84920'), findsOneWidget);
      expect(find.text('Botanical Styling & Waves'), findsOneWidget);
    },
  );
}
