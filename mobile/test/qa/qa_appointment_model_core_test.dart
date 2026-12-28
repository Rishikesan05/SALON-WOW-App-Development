import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/appointment_model.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';

void main() {
  group('QA — Core Appointment, Stylist & TimeSlot models', () {
    test('Appointment.fromJson handles string amount and upcoming states', () {
      final pending = Appointment.fromJson({
        'appointment_id': 'a-1',
        'customer_id': 'c-1',
        'customer_gender': 'male',
        'stylist_id': 'st-1',
        'booking_date': '2026-12-30',
        'start_time': '2026-12-30T04:00:00Z',
        'end_time': '2026-12-30T04:30:00Z',
        'status': 'PENDING',
        'total_amount': '1800',
        'payment_type': 'WOW_POINTS',
        'points_to_award': 18,
      });

      expect(pending.isUpcoming, isTrue);
      expect(pending.customerGender, 'MALE');
      expect(pending.paymentType, AppointmentPaymentType.wowPoints);
      expect(pending.totalAmount, 1800.0);

      final rejected = Appointment.fromJson({'status': 'REJECTED'});
      expect(rejected.isUpcoming, isFalse);
      expect(rejected.status.label, 'Cancelled');
    });

    test('Stylist round-trips toJson/fromJson and computes initials cleanly', () {
      final stylist = Stylist.fromJson({
        'stylist_id': 'st-1',
        'name': '  Mr.   Pubudu  Perera ',
        'gender': 'male',
        'title': 'Senior',
        'specialization': 'Hair',
        'experience_years': '7',
        'status': 'active',
      });
      expect(stylist.isActive, isTrue);
      expect(stylist.genderLabel, 'Male');
      expect(stylist.experienceYears, 7);
      expect(stylist.initials, 'MP');
      expect(Stylist.fromJson(stylist.toJson()).stylistId, 'st-1');
    });

    test('TimeSlot round-trips JSON and exposes exclusive status flags', () {
      final blocked = TimeSlot.fromJson({
        'start_time': '2026-12-28T05:00:00Z',
        'end_time': '2026-12-28T05:30:00Z',
        'status': 'BLOCKED',
        'block_title': 'Holiday',
      });
      expect(blocked.isBlocked, isTrue);
      expect(blocked.isAvailable, isFalse);
      expect(blocked.isBooked, isFalse);
      final json = blocked.toJson();
      expect(json['status'], 'BLOCKED');
      expect(json['block_title'], 'Holiday');
    });
  });
}
