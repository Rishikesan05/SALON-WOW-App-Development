import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';

void main() {
  group('QA — Validators.normalizeIdentifier', () {
    test('lowercases and trims email identifiers', () {
      expect(
        Validators.normalizeIdentifier('  Rishikesan.Wow@GMAIL.COM  '),
        'rishikesan.wow@gmail.com',
      );
      expect(
        Validators.normalizeIdentifier('Admin@SalonWow.lk'),
        'admin@salonwow.lk',
      );
    });

    test('normalizes valid Sri Lankan phone identifiers to +94 format', () {
      expect(Validators.normalizeIdentifier('077 123 4567'), '+94771234567');
      expect(Validators.normalizeIdentifier('771234567'), '+94771234567');
      expect(Validators.normalizeIdentifier('94771234567'), '+94771234567');
      expect(Validators.normalizeIdentifier('+94 71 222 3333'), '+94712223333');
    });

    test('preserves trimmed unparseable non-email identifiers as-is', () {
      expect(Validators.normalizeIdentifier('  invalid  '), 'invalid');
      expect(Validators.normalizeIdentifier('12345'), '12345');
      expect(Validators.normalizeIdentifier(''), '');
    });

    test('treats any input containing @ as an email path', () {
      expect(Validators.normalizeIdentifier('USER@DOMAIN'), 'user@domain');
      expect(Validators.normalizeIdentifier('  @  '), '@');
    });
  });
}
