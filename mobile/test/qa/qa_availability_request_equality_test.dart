import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';

void main() {
  group('QA — AvailabilityRequest equality & hashCode', () {
    test('equal instances match for Riverpod provider key caching', () {
      const a = AvailabilityRequest(
        stylistId: 'st-1',
        fallbackGender: Gender.male,
        dateYmd: '2026-12-28',
        durationMinutes: 30,
      );
      const b = AvailabilityRequest(
        stylistId: 'st-1',
        fallbackGender: Gender.male,
        dateYmd: '2026-12-28',
        durationMinutes: 30,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('differs when any field changes', () {
      const base = AvailabilityRequest(
        stylistId: 'st-1',
        fallbackGender: Gender.male,
        dateYmd: '2026-12-28',
        durationMinutes: 30,
      );
      expect(
        base ==
            const AvailabilityRequest(
              stylistId: 'st-2',
              fallbackGender: Gender.male,
              dateYmd: '2026-12-28',
              durationMinutes: 30,
            ),
        isFalse,
      );
      expect(
        base ==
            const AvailabilityRequest(
              stylistId: 'st-1',
              fallbackGender: Gender.female,
              dateYmd: '2026-12-28',
              durationMinutes: 30,
            ),
        isFalse,
      );
      expect(
        base ==
            const AvailabilityRequest(
              stylistId: 'st-1',
              fallbackGender: Gender.male,
              dateYmd: '2026-12-29',
              durationMinutes: 30,
            ),
        isFalse,
      );
      expect(
        base ==
            const AvailabilityRequest(
              stylistId: 'st-1',
              fallbackGender: Gender.male,
              dateYmd: '2026-12-28',
              durationMinutes: 45,
            ),
        isFalse,
      );
    });
  });
}
