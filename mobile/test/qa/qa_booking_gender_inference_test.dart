import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

SalonService _svc(ServiceCategory cat, {String? stylistGender}) => SalonService(
      serviceId: 's-1',
      stylistId: 'st-1',
      category: cat,
      name: 'Test Service',
      price: 2000,
      durationMinutes: 30,
      stylist: stylistGender == null
          ? null
          : ServiceStylist(
              stylistId: 'st-1',
              name: 'Stylist',
              gender: stylistGender,
              title: 'Senior',
            ),
    );

void main() {
  group('QA — inferDefaultBookingGender', () {
    test('returns male for MEN services regardless of stylist gender', () {
      expect(inferDefaultBookingGender(_svc(ServiceCategory.men, stylistGender: 'FEMALE')), Gender.male);
      expect(inferDefaultBookingGender(_svc(ServiceCategory.men)), Gender.male);
    });

    test('returns female for WOMEN services regardless of stylist gender', () {
      expect(inferDefaultBookingGender(_svc(ServiceCategory.women, stylistGender: 'MALE')), Gender.female);
      expect(inferDefaultBookingGender(_svc(ServiceCategory.women)), Gender.female);
    });

    test('falls back to stylist gender for UNISEX and KIDS services', () {
      expect(inferDefaultBookingGender(_svc(ServiceCategory.unisex, stylistGender: 'male')), Gender.male);
      expect(inferDefaultBookingGender(_svc(ServiceCategory.kids, stylistGender: 'MALE')), Gender.male);
      expect(inferDefaultBookingGender(_svc(ServiceCategory.unisex, stylistGender: 'FEMALE')), Gender.female);
      expect(inferDefaultBookingGender(_svc(ServiceCategory.unisex)), Gender.female);
    });
  });
}
