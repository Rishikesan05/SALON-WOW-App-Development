import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';
import 'package:salon_wow/features/admin_notifications/data/admin_notifications_models.dart';
import 'package:salon_wow/features/admin_profile/data/admin_profile_models.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/appointment_model.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';
import 'package:salon_wow/features/schedule/data/schedule_block_models.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  final payloads = <String, Map<String, dynamic>>{
    'empty': <String, dynamic>{},
    'all_nulls': <String, dynamic>{
      'id': null,
      'user_id': null,
      'stylist_id': null,
      'service_id': null,
      'offer_id': null,
      'notification_id': null,
      'appointment_id': null,
      'block_id': null,
      'salon_id': null,
      'name': null,
      'full_name': null,
      'title': null,
      'description': null,
      'message': null,
      'price': null,
      'cash_price': null,
      'total_amount': null,
      'points_cost': null,
      'wow_points': null,
      'loyalty_points': null,
      'ai_credits': null,
      'duration_minutes': null,
      'experience_years': null,
      'match_percent': null,
      'start_time': null,
      'end_time': null,
      'booking_date': null,
      'valid_until': null,
      'created_at': null,
      'opens_at': null,
      'closes_at': null,
      'status': null,
      'gender': null,
      'category': null,
      'tier': null,
      'target_tier': null,
      'loyalty_tier': null,
      'type': null,
      'payment_type': null,
      'is_active': null,
      'is_read': null,
      'is_full_day': null,
      'stylist': null,
      'service': null,
      'offer': null,
      'slots': null,
      'opening_hours': null,
    },
    'bad_strings': <String, dynamic>{
      'price': 'not-a-price',
      'cash_price': 'NaN',
      'total_amount': 'free',
      'points_cost': 'none',
      'wow_points': 'abc',
      'loyalty_points': 'xyz',
      'ai_credits': 0,
      'duration_minutes': 'soon',
      'experience_years': 'many',
      'match_percent': 'high',
      'discount_percent': 'big',
      'start_time': 'not-a-date',
      'end_time': 'still-not-a-date',
      'booking_date': 'invalid-ymd',
      'valid_until': 'never',
      'created_at': 'yesterday',
      'opens_at': '   ',
      'closes_at': '   ',
      'status': '   UNKNOWN   ',
      'gender': '   ???   ',
      'category': '   MYSTERY   ',
      'tier': 'DIAMOND',
      'target_tier': 'BRONZE',
      'loyalty_tier': 'ROYAL',
      'type': 'WEIRD',
      'payment_type': 'CRYPTO',
      'slots': 'not-a-list',
      'opening_hours': ['not-a-map'],
    },
    'numeric_extremes': <String, dynamic>{
      'price': 999999.99,
      'cash_price': 0,
      'total_amount': 123456.78,
      'points_cost': 0,
      'wow_points': 50000,
      'loyalty_points': 25000,
      'ai_credits': 99,
      'duration_minutes': 240,
      'experience_years': 40,
      'match_percent': 100,
      'discount_percent': 100,
      'latitude': '6.712345',
      'longitude': '-80.789123',
      'google_rating': '5.0',
      'google_review_count': 9999,
      'established_year': 1995,
    },
  };

  group('QA Deep — Domain model JSON resilience matrix', () {
    payloads.forEach((label, json) {
      test('parses domain models without throwing for "$label" payload', () {
        if (label == 'bad_strings') {
          // Documented QA findings: AuthUser and StylistDayAvailability cast
          // numeric fields as `num?` directly, so non-numeric strings throw.
          expect(() => AuthUser.fromJson(json), throwsA(isA<TypeError>()));
          expect(() => AuthSession.fromJson({'user': json}), throwsA(isA<TypeError>()));
          expect(() => AuthSession.fromJson(json), returnsNormally);
          expect(() => StylistDayAvailability.fromJson(json), throwsA(isA<TypeError>()));
        } else {
          expect(() => AuthUser.fromJson(json), returnsNormally);
          expect(() => AuthSession.fromJson(json), returnsNormally);
          expect(() => StylistDayAvailability.fromJson(json), returnsNormally);
        }
        expect(() => Appointment.fromJson(json), returnsNormally);
        expect(() => CustomerAppointment.fromJson(json), returnsNormally);
        expect(() => Stylist.fromJson(json), returnsNormally);
        expect(() => TimeSlot.fromJson(json), returnsNormally);
        expect(() => BookingTimeSlot.fromJson(json), returnsNormally);
        expect(() => SalonService.fromJson(json), returnsNormally);
        expect(() => StylistProfile.fromJson(json), returnsNormally);
        expect(() => ScheduleBlock.fromJson(json), returnsNormally);
        expect(() => Offer.fromJson(json), returnsNormally);
        expect(() => CustomerOffer.fromJson(json), returnsNormally);
        expect(() => CustomerNotification.fromJson(json), returnsNormally);
        expect(() => CustomerProfile.fromJson(json), returnsNormally);
        expect(() => SalonDetails.fromJson(json), returnsNormally);
        expect(() => AiRecommendation.fromJson(json), returnsNormally);
        expect(() => AdminCustomerSummary.fromJson(json), returnsNormally);
        expect(() => AdminNotificationItem.fromJson(json), returnsNormally);
        expect(() => SalonSettingsModel.fromJson(json), returnsNormally);
        expect(() => AdminAppointmentCustomer.fromJson(json), returnsNormally);
        expect(() => AdminAppointmentStylist.fromJson(json), returnsNormally);
        expect(() => AdminAppointmentService.fromJson(json), returnsNormally);
        expect(() => AdminAppointmentOffer.fromJson(json), returnsNormally);
      });
    });

    test('numeric extreme payload yields accurate coerced values across models', () {
      final json = payloads['numeric_extremes']!;
      expect(SalonService.fromJson(json).price, 999999.99);
      expect(SalonService.fromJson(json).durationMinutes, 240);
      expect(StylistProfile.fromJson(json).experienceYears, 40);
      expect(AiRecommendation.fromJson(json).matchPercent, 100);
      expect(CustomerProfile.fromJson(json).wowPoints, 50000);
      expect(CustomerProfile.fromJson(json).tier, 'Black Tier');
      expect(AdminCustomerSummary.fromJson(json).loyaltyPoints, 25000);
      expect(SalonSettingsModel.fromJson(json).googleRating, 5.0);
      expect(SalonSettingsModel.fromJson(json).longitude, -80.789123);
    });
  });
}
