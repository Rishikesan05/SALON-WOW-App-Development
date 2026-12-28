import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/admin_appointments/data/admin_appointment_models.dart';

void main() {
  group('QA — Admin appointment enums & embedded DTOs', () {
    test('AdminAppointmentStatus, AdminGender, and AdminPaymentType parse cleanly', () {
      expect(AdminAppointmentStatus.fromApiValue('confirmed'), AdminAppointmentStatus.confirmed);
      expect(AdminAppointmentStatus.fromApiValue('invalid'), AdminAppointmentStatus.pending);
      expect(AdminGender.fromApiValue('male'), AdminGender.male);
      expect(AdminGender.fromApiValue(null), AdminGender.female);
      expect(AdminPaymentType.fromApiValue('WOW_POINTS'), AdminPaymentType.wowPoints);
      expect(AdminPaymentType.fromApiValue('other'), AdminPaymentType.cash);
    });

    test('nested DTO factories handle missing fields safely', () {
      final cust = AdminAppointmentCustomer.fromJson({'full_name': 'Dilani'});
      final styl = AdminAppointmentStylist.fromJson({'name': 'Mrs. Pubudu'});
      final svc = AdminAppointmentService.fromJson({'name': 'Layer Cut'});
      final offer = AdminAppointmentOffer.fromJson({'title': 'Winter Deal'});

      expect(cust.fullName, 'Dilani');
      expect(cust.userId, '');
      expect(styl.name, 'Mrs. Pubudu');
      expect(svc.name, 'Layer Cut');
      expect(offer.title, 'Winter Deal');
    });
  });
}
