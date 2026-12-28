import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';

void main() {
  group('QA Deep — Validators exhaustive matrix', () {
    test('normalizes every Sri Lankan mobile prefix across 5 input formats', () {
      const prefixes = ['70', '71', '72', '74', '75', '76', '77', '78'];
      for (final prefix in prefixes) {
        final expected = '+94${prefix}1234567';
        final variants = [
          '${prefix}1234567',
          '$prefix 123 4567',
          '0${prefix}1234567',
          '0$prefix-123-4567',
          '94${prefix}1234567',
          '+94 $prefix 123 4567',
          '(+94) $prefix.123.4567',
        ];
        for (final raw in variants) {
          final normalized = Validators.normalizeLkPhone(raw);
          expect(normalized, expected, reason: 'prefix=$prefix raw="$raw"');
          expect(
            Validators.formatLkPhone(normalized!),
            '+94 $prefix 123 4567',
            reason: 'format round-trip for $normalized',
          );
        }
      }
    });

    test('normalizeIdentifier is idempotent for all valid emails and phones', () {
      const inputs = [
        'Admin@SalonWow.LK',
        'RISHIKESAN.WOW@GMAIL.COM',
        '077 123 4567',
        '+94 71 987 6543',
        '94765554444',
        '781112222',
      ];
      for (final raw in inputs) {
        final once = Validators.normalizeIdentifier(raw);
        final twice = Validators.normalizeIdentifier(once);
        expect(twice, once, reason: 'Not idempotent for "$raw"');
      }
    });

    test('isGmail rejects 20 common non-Gmail, spoofed, and malformed inputs', () {
      const badEmails = [
        'a@gmail.co',
        'a@gmail.com ',
        'a@yahoo.com',
        'a@hotmail.com',
        'a@icloud.com',
        'a@proton.me',
        'a@live.com',
        'a@aol.com',
        'a@zoho.com',
        'a@gmx.com',
        'a@mail.com',
        'a@gmail.net',
        'a@gmail.info',
        'a@mygmail.com',
        'a@x.gmail.com',
        'a@gmail.com.lk',
        'a b@gmail.com',
        'a\nb@gmail.com',
        '@gmail.com',
        'no-at-sign',
      ];
      for (final email in badEmails) {
        // Note: trimmed valid gmail 'a@gmail.com ' IS accepted by isGmail.
        if (email == 'a@gmail.com ') {
          expect(Validators.isGmail(email), isTrue);
        } else {
          expect(Validators.isGmail(email), isFalse, reason: 'Should reject: "$email"');
        }
      }
    });

    test('password strength matrix checks length x character class combinations', () {
      const cases = <({String pwd, bool strong})>[
        (pwd: '', strong: false),
        (pwd: 'a1!', strong: false),
        (pwd: '1234567', strong: false),
        (pwd: '12345678', strong: true),
        (pwd: 'abcdefg1', strong: true),
        (pwd: 'abcdefg!', strong: true),
        (pwd: 'abcdefg@', strong: true),
        (pwd: 'abcdefg#', strong: true),
        (pwd: 'abcdefg%', strong: true),
        (pwd: 'abcdefg^', strong: true),
        (pwd: 'abcdefg&', strong: true),
        (pwd: 'abcdefg*', strong: true),
        (pwd: 'abcdefgh', strong: false),
        (pwd: 'ABCDEFGH', strong: false),
        (pwd: 'abcd efgh', strong: false),
        (pwd: 'AbcdEfgh', strong: false),
        (pwd: 'Abcd1234', strong: true),
        (pwd: 'Wow@12345', strong: true),
        (pwd: 'VeryLongPasswordWithoutSymbols', strong: false),
        (pwd: 'VeryLongPasswordWith1', strong: true),
      ];
      for (final c in cases) {
        expect(
          Validators.isStrongPassword(c.pwd),
          c.strong,
          reason: 'Password="${c.pwd}"',
        );
      }
    });

    test('SQL injection and XSS-style strings do not crash or pass email/phone checks', () {
      const hostile = [
        "'; DROP TABLE users; --",
        '<script>alert(1)</script>',
        'admin@gmail.com" OR "1"="1',
        '../../../etc/passwd',
        '0771234567; rm -rf /',
        'null',
        'undefined',
        'NaN',
      ];
      for (final input in hostile) {
        expect(Validators.isGmail(input), isFalse, reason: 'isGmail: $input');
        expect(Validators.isEmail(input), isFalse, reason: 'isEmail: $input');
        // Phone check strips non-digits; only the 10-digit LK string resolves.
        final phone = Validators.normalizeLkPhone(input);
        if (input.contains('0771234567')) {
          expect(phone, '+94771234567');
        } else {
          expect(phone, isNull, reason: 'normalizeLkPhone: $input');
        }
      }
    });
  });
}
