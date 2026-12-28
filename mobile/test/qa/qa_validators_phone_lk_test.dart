import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';

void main() {
  group('QA — Validators Sri Lankan phone normalization & formatting', () {
    test('normalizes all supported Sri Lankan input formats to E.164 +94XXXXXXXXX', () {
      const cases = <String, String>{
        '771234567': '+94771234567',
        '77 123 4567': '+94771234567',
        '0771234567': '+94771234567',
        '077 123 4567': '+94771234567',
        '077-123-4567': '+94771234567',
        '(077) 123 4567': '+94771234567',
        '+94771234567': '+94771234567',
        '+94 77 123 4567': '+94771234567',
        '94771234567': '+94771234567',
        '  +94 (71) 987-6543  ': '+94719876543',
      };
      cases.forEach((raw, expected) {
        expect(
          Validators.normalizeLkPhone(raw),
          expected,
          reason: 'Raw input: "$raw"',
        );
      });
    });

    test('rejects boundary digit counts and empty strings', () {
      const invalid = [
        '',
        '   ',
        '12345678', // 8 digits
        '1234567890', // 10 digits not starting with 0
        '9412345678', // 10 digits starting with 94
        '941234567890', // 12 digits
        '+94 77 123 45678', // 10 local digits
        'abc-def-ghij',
        '+1 415 555 2671', // US number
      ];
      for (final raw in invalid) {
        expect(
          Validators.normalizeLkPhone(raw),
          isNull,
          reason: 'Expected null for: "$raw"',
        );
      }
      // 9 digits starting with 0 is accepted as a raw 9-digit local number.
      expect(Validators.normalizeLkPhone('012345678'), '+94012345678');
    });

    test('formatLkPhone renders readable grouped format for valid E.164 values', () {
      expect(Validators.formatLkPhone('+94771234567'), '+94 77 123 4567');
      expect(Validators.formatLkPhone('+94700000000'), '+94 70 000 0000');
      expect(Validators.formatLkPhone('+94719998888'), '+94 71 999 8888');
    });

    test('formatLkPhone leaves non-E.164 strings unchanged', () {
      expect(Validators.formatLkPhone('0771234567'), '0771234567');
      expect(Validators.formatLkPhone('+9477123456'), '+9477123456');
      expect(Validators.formatLkPhone('+14155552671'), '+14155552671');
      expect(Validators.formatLkPhone(''), '');
    });
  });
}
