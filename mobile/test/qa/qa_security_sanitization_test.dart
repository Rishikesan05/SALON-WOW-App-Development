import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';
import 'package:salon_wow/features/admin_loyalty/data/admin_loyalty_models.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/services/data/service_models.dart';

void main() {
  group('QA Security — Hostile, oversized & injection payloads', () {
    test('rejects CRLF, SQLi, XSS, and path-traversal inputs in email validators', () {
      const payloads = [
        'victim@gmail.com\r\nBcc: evil@attacker.com',
        'victim@gmail.com\nInjected: header',
        "' OR 1=1 --@gmail.com",
        '<img src=x onerror=alert(1)>',
        '../../admin/settings',
        'javascript:alert(1)',
        'user@gmail.com;DROP TABLE users',
      ];
      for (final p in payloads) {
        if (p.startsWith("' OR")) {
          // Contains spaces so still invalid.
          expect(Validators.isGmail(p), isFalse);
        } else {
          expect(Validators.isGmail(p), isFalse, reason: 'Payload: $p');
        }
      }
    });

    test('handles 10KB oversized strings safely without crashing or hanging (ReDoS guard)', () {
      final huge = 'a' * 10000;
      final sw = Stopwatch()..start();

      expect(Validators.isGmail('$huge@gmail.com'), isTrue);
      expect(Validators.isGmail(huge), isFalse);
      expect(Validators.normalizeLkPhone(huge), isNull);
      expect(Validators.hasMinLength(huge), isTrue);
      expect(Validators.hasNumberOrSymbol(huge), isFalse);
      expect(Validators.isStrongPassword('${huge}1'), isTrue);

      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(500));
    });

    test('ignores unexpected prototype-pollution-style JSON keys in model parsers', () {
      final hostile = <String, dynamic>{
        '__proto__': {'admin': true},
        'constructor': {'prototype': {'role': 'ADMIN'}},
        'user_id': 'u-safe',
        'full_name': 'Safe Customer',
        'email': 'safe@gmail.com',
        'phone': '+94771234567',
        'role': 'CUSTOMER',
      };

      final user = AuthUser.fromJson(hostile);
      expect(user.role, 'CUSTOMER');
      expect(user.userId, 'u-safe');

      final profile = CustomerProfile.fromJson(hostile);
      expect(profile.id, 'u-safe');

      final summary = AdminCustomerSummary.fromJson(hostile);
      expect(summary.userId, 'u-safe');
    });

    test('ServiceQuery trims control whitespace around search input', () {
      const q = ServiceQuery(search: '  haircut \t\n  ');
      expect(q.toQueryParams()['search'], 'haircut');
    });
  });
}
