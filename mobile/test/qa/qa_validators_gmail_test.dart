import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';

void main() {
  group('QA — Validators.isGmail', () {
    test('accepts standard lowercase and mixed-case Gmail addresses', () {
      const valid = [
        'kasun@gmail.com',
        'RISHIKESAN.WOW@GMAIL.COM',
        'first.last+tag@Gmail.Com',
        'user_123-abc@gmail.com',
        '  trimmed@gmail.com  ',
        'a@gmail.com',
      ];
      for (final email in valid) {
        expect(Validators.isGmail(email), isTrue, reason: 'Expected valid: $email');
      }
    });

    test('rejects non-Gmail domains and lookalike spoofed domains', () {
      const invalid = [
        'user@yahoo.com',
        'user@outlook.com',
        'user@googlemail.com',
        'user@gmail.co.uk',
        'user@gmail.com.evil.com',
        'user@notgmail.com',
        'user@sub.gmail.com',
        'user@gmail.org',
        'user@gmail.cm',
      ];
      for (final email in invalid) {
        expect(Validators.isGmail(email), isFalse, reason: 'Expected rejected: $email');
      }
    });

    test('rejects malformed, empty, whitespace-only, and double-@ strings', () {
      const invalid = [
        '',
        '   ',
        '@gmail.com',
        'user@@gmail.com',
        'user name@gmail.com',
        'user\tname@gmail.com',
        'user\n@gmail.com',
        'gmail.com',
        'user@',
      ];
      for (final email in invalid) {
        expect(Validators.isGmail(email), isFalse, reason: 'Expected rejected: $email');
      }
    });

    test('isEmail accepts general valid email domains while rejecting malformed ones', () {
      expect(Validators.isEmail('admin@salonwow.lk'), isTrue);
      expect(Validators.isEmail('owner@company.co.uk'), isTrue);
      expect(Validators.isEmail('plainaddress'), isFalse);
      expect(Validators.isEmail('missing@dot'), isFalse);
      expect(Validators.isEmail('a b@example.com'), isFalse);
      expect(Validators.isEmail(''), isFalse);
    });
  });
}
