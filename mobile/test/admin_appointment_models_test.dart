import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';

AdminAppointment _appointment({
  String? serviceName,
  String? offerTitle,
  String? customerName,
}) {
  return AdminAppointment(
    appointmentId: 'WOW-12345',
    customerId: 'u-1',
    customerGender: AdminGender.male,
    stylistId: 'st-1',
    serviceId: serviceName != null ? 'svc-1' : null,
    offerId: offerTitle != null ? 'offer-1' : null,
    bookingDate: DateTime(2026, 9, 24),
    startTime: DateTime(2026, 9, 24, 9, 30),
    endTime: DateTime(2026, 9, 24, 10, 15),
    status: AdminAppointmentStatus.confirmed,
    totalAmount: 3500,
    paymentType: AdminPaymentType.cash,
    pointsToAward: 50,
    customer: customerName == null
        ? null
        : AdminAppointmentCustomer(
            userId: 'u-1',
            fullName: customerName,
            phone: '+94771234567',
            email: 'c@example.com',
            loyaltyTier: 'SILVER',
          ),
    service: serviceName == null
        ? null
        : AdminAppointmentService(
            serviceId: 'svc-1',
            name: serviceName,
            category: 'MEN',
          ),
    offer: offerTitle == null
        ? null
        : AdminAppointmentOffer(offerId: 'offer-1', title: offerTitle),
  );
}

void main() {
  group('AdminAppointmentStatus', () {
    test('apiValue and label mapping', () {
      expect(AdminAppointmentStatus.pending.apiValue, 'PENDING');
      expect(AdminAppointmentStatus.confirmed.apiValue, 'CONFIRMED');
      expect(AdminAppointmentStatus.completed.apiValue, 'COMPLETED');
      expect(AdminAppointmentStatus.rejected.apiValue, 'REJECTED');
      expect(AdminAppointmentStatus.pending.label, 'Pending');
      expect(AdminAppointmentStatus.confirmed.label, 'Confirmed');
    });

    test('fromApiValue handles case and unknown', () {
      expect(
        AdminAppointmentStatus.fromApiValue('confirmed'),
        AdminAppointmentStatus.confirmed,
      );
      expect(
        AdminAppointmentStatus.fromApiValue(' REJECTED '),
        AdminAppointmentStatus.rejected,
      );
      expect(
        AdminAppointmentStatus.fromApiValue('nope'),
        AdminAppointmentStatus.pending,
      );
      expect(
        AdminAppointmentStatus.fromApiValue(null),
        AdminAppointmentStatus.pending,
      );
    });
  });

  group('AdminGender and AdminPaymentType', () {
    test('AdminGender parses api values safely', () {
      expect(AdminGender.fromApiValue('MALE'), AdminGender.male);
      expect(AdminGender.fromApiValue('female'), AdminGender.female);
      expect(AdminGender.fromApiValue(null), AdminGender.female);
    });

    test('AdminPaymentType parses api values safely', () {
      expect(AdminPaymentType.fromApiValue('CASH'), AdminPaymentType.cash);
      expect(
        AdminPaymentType.fromApiValue('wow_points'),
        AdminPaymentType.wowPoints,
      );
      expect(AdminPaymentType.cash.label, 'Pay at Salon');
      expect(AdminPaymentType.wowPoints.label, 'WOW Points');
      expect(AdminPaymentType.fromApiValue(null), AdminPaymentType.cash);
    });
  });

  group('AdminAppointment display helpers', () {
    test('itemTitle prefers service name', () {
      final appointment = _appointment(
        serviceName: 'Haircut & Beard Sculpt',
        offerTitle: 'Midweek Special',
      );
      expect(appointment.itemTitle, 'Haircut & Beard Sculpt');
    });

    test('itemTitle falls back to offer title when no service', () {
      final appointment = _appointment(offerTitle: 'Midweek Special');
      expect(appointment.itemTitle, 'Midweek Special');
    });

    test('itemTitle falls back to appointment id when neither present', () {
      final appointment = _appointment();
      expect(appointment.itemTitle, 'Appointment WOW-12345');
    });

    test('customerName returns name or generic fallback', () {
      expect(
        _appointment(customerName: 'Kasun Perera').customerName,
        'Kasun Perera',
      );
      expect(_appointment().customerName, 'Customer');
    });
  });

  group('AdminAppointment.fromJson', () {
    test('parses full payload including nested customer/stylist/service', () {
      final appointment = AdminAppointment.fromJson({
        'appointment_id': 'WOW-99999',
        'customer_id': 'u-1',
        'customer_gender': 'MALE',
        'stylist_id': 'st-1',
        'service_id': 'svc-1',
        'booking_date': '2026-09-24',
        'start_time': '2026-09-24T09:30:00.000Z',
        'end_time': '2026-09-24T10:15:00.000Z',
        'status': 'CONFIRMED',
        'total_amount': '3500',
        'payment_type': 'CASH',
        'points_to_award': 50,
        'customer': {
          'user_id': 'u-1',
          'full_name': 'Kasun Perera',
          'phone': '+94771234567',
          'email': 'kasun@example.com',
          'loyalty_tier': 'SILVER',
        },
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Nimali Fernando',
          'gender': 'FEMALE',
          'title': 'Master Stylist',
        },
        'service': {
          'service_id': 'svc-1',
          'name': 'Haircut & Beard Sculpt',
          'category': 'MEN',
        },
      });

      expect(appointment.appointmentId, 'WOW-99999');
      expect(appointment.status, AdminAppointmentStatus.confirmed);
      expect(appointment.customerGender, AdminGender.male);
      expect(appointment.paymentType, AdminPaymentType.cash);
      expect(appointment.totalAmount, 3500);
      expect(appointment.pointsToAward, 50);
      expect(appointment.customer?.fullName, 'Kasun Perera');
      expect(appointment.stylist?.name, 'Nimali Fernando');
      expect(appointment.service?.name, 'Haircut & Beard Sculpt');
      expect(appointment.itemTitle, 'Haircut & Beard Sculpt');
      expect(appointment.customerName, 'Kasun Perera');
      expect(appointment.bookingDate.year, 2026);
      expect(appointment.bookingDate.month, 9);
    });

    test('handles missing nested objects gracefully', () {
      final appointment = AdminAppointment.fromJson({
        'appointment_id': 'WOW-1',
        'customer_id': 'u-1',
        'customer_gender': 'FEMALE',
        'stylist_id': 'st-1',
        'booking_date': '2026-09-24',
        'start_time': '2026-09-24T09:30:00.000Z',
        'end_time': '2026-09-24T10:15:00.000Z',
        'status': 'PENDING',
        'total_amount': 0,
        'payment_type': 'WOW_POINTS',
        'points_to_award': 0,
      });

      expect(appointment.customer, isNull);
      expect(appointment.stylist, isNull);
      expect(appointment.service, isNull);
      expect(appointment.offer, isNull);
      expect(appointment.paymentType, AdminPaymentType.wowPoints);
    });
  });

  group('AdminAppointmentsPage and Meta', () {
    test('fromJson parses page with items and meta', () {
      final page = AdminAppointmentsPage.fromJson({
        'items': [
          {
            'appointment_id': 'WOW-1',
            'customer_id': 'u-1',
            'customer_gender': 'MALE',
            'stylist_id': 'st-1',
            'booking_date': '2026-09-24',
            'start_time': '2026-09-24T09:30:00.000Z',
            'end_time': '2026-09-24T10:15:00.000Z',
            'status': 'CONFIRMED',
            'total_amount': 3500,
            'payment_type': 'CASH',
            'points_to_award': 50,
          },
        ],
        'meta': {
          'total': 1,
          'page': 1,
          'limit': 20,
          'totalPages': 1,
        },
      });

      expect(page.items.length, 1);
      expect(page.items.first.appointmentId, 'WOW-1');
      expect(page.meta.total, 1);
      expect(page.meta.page, 1);
      expect(page.meta.limit, 20);
      expect(page.meta.totalPages, 1);
    });

    test('fromJson handles empty payload', () {
      final page = AdminAppointmentsPage.fromJson(const {});
      expect(page.items, isEmpty);
      expect(page.meta.total, 0);
      expect(page.meta.page, 1);
    });
  });

  group('AdminAppointmentsQuery', () {
    test('toQueryParams includes defaults and skips null filters', () {
      const query = AdminAppointmentsQuery();
      final params = query.toQueryParams();

      expect(params['page'], 1);
      expect(params['limit'], 20);
      expect(params.containsKey('status'), isFalse);
      expect(params.containsKey('booking_date'), isFalse);
      expect(params.containsKey('customer_gender'), isFalse);
    });

    test('toQueryParams emits all filter fields when provided', () {
      const query = AdminAppointmentsQuery(
        status: AdminAppointmentStatus.pending,
        bookingDate: '2026-09-24',
        stylistId: 'st-1',
        customerGender: AdminGender.male,
        page: 2,
        limit: 50,
      );

      final params = query.toQueryParams();
      expect(params['status'], 'PENDING');
      expect(params['booking_date'], '2026-09-24');
      expect(params['stylist_id'], 'st-1');
      expect(params['customer_gender'], 'MALE');
      expect(params['page'], 2);
      expect(params['limit'], 50);
    });
  });

  group('AdminDashboardSummary', () {
    test('fromJson parses snake_case summary', () {
      final summary = AdminDashboardSummary.fromJson({
        'date': '2026-12-27',
        'today_appointments': 4,
        'pending_requests': 2,
        'completed_appointments': 3,
        'total_cash_revenue_lkr': '25000',
        'total_customers': 12,
        'active_stylists': 2,
      });

      expect(summary.date, '2026-12-27');
      expect(summary.todayAppointments, 4);
      expect(summary.pendingRequests, 2);
      expect(summary.completedAppointments, 3);
      expect(summary.totalCashRevenueLkr, 25000);
      expect(summary.totalCustomers, 12);
      expect(summary.activeStylists, 2);
    });

    test('fromJson handles empty payload with zeros', () {
      final summary = AdminDashboardSummary.fromJson(const {});
      expect(summary.todayAppointments, 0);
      expect(summary.pendingRequests, 0);
      expect(summary.totalCashRevenueLkr, 0);
    });
  });
}