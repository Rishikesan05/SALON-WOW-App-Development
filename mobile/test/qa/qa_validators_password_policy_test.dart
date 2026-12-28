import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';

void main() {
  group('QA — Validators password policy', () {
    test('hasMinLength enforces default length 8 and custom boundaries', () {
      expect(Validators.hasMinLength('1234567'), isFalse);
      expect(Validators.hasMinLength('12345678'), isTrue);
      expect(Validators.hasMinLength('123456789'), isTrue);
      expect(Validators.hasMinLength('abc', 4), isFalse);
      expect(Validators.hasMinLength('abcd', 4), isTrue);
      expect(Validators.hasMinLength('', 0), isTrue);
      expect(Validators.hasMinLength('        '), isTrue); // length-only check
    });

    test('hasNumberOrSymbol detects digits and punctuation but ignores spaces', () {
      const truthy = ['0', '9', 'abc1', 'abc!', 'a@b', 'a#b', 'a-b', 'a_b', 'a.b'];
      const falsy = ['', '   ', 'abcdefgh', 'ABCDEFGH', 'hello world'];
      for (final p in truthy) {
        expect(Validators.hasNumberOrSymbol(p), isTrue, reason: 'Expected true: "$p"');
      }
      for (final p in falsy) {
        expect(Validators.hasNumberOrSymbol(p), isFalse, reason: 'Expected false: "$p"');
      }
    });

    test('isStrongPassword requires both >=8 chars and a digit or symbol', () {
      const strong = [
        'Wow@12345',
        'password1',
        'SalonWow!',
        '12345678',
        '--------',
        r'AbcdEfgh$',
      ];
      const weak = [
        '',
        'Wow@1',
        'abc1234',
        'onlyletters',
        'UPPERCASEONLY',
        'letters with spaces',
      ];
      for (final p in strong) {
        expect(Validators.isStrongPassword(p), isTrue, reason: 'Expected strong: "$p"');
      }
      for (final p in weak) {
        expect(Validators.isStrongPassword(p), isFalse, reason: 'Expected weak: "$p"');
      }
    });
  });
}
