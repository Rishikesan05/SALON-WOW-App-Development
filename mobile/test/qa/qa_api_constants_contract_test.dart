import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/api_constants.dart';

void main() {
  group('QA — ApiConstants contract & safety invariants', () {
    test('baseUrl uses HTTPS or valid HTTP scheme and ends with /api without trailing slash', () {
      final url = ApiConstants.baseUrl;
      expect(url.startsWith('https://') || url.startsWith('http://'), isTrue);
      expect(url.endsWith('/api'), isTrue);
      expect(url.endsWith('/'), isFalse);
      final parsed = Uri.tryParse(url);
      expect(parsed, isNotNull);
      expect(parsed!.host, isNotEmpty);
    });

    test('stylist endpoint builders produce clean leading-slash paths', () {
      expect(ApiConstants.stylists, '/stylists');
      expect(ApiConstants.stylistSlotCheck, '/stylists/slots/check');
      expect(ApiConstants.stylistById('abc-123'), '/stylists/abc-123');
      expect(
        ApiConstants.stylistAvailability('abc-123'),
        '/stylists/abc-123/availability',
      );
      expect(ApiConstants.stylistById('uuid-1').contains('//'), isFalse);
    });

    test('timeouts accommodate Render free-tier cold starts (>=30s)', () {
      expect(ApiConstants.connectTimeout.inSeconds, greaterThanOrEqualTo(30));
      expect(ApiConstants.receiveTimeout.inSeconds, greaterThanOrEqualTo(30));
      expect(ApiConstants.connectTimeout.inSeconds, lessThanOrEqualTo(120));
      expect(ApiConstants.receiveTimeout.inSeconds, lessThanOrEqualTo(120));
    });
  });
}
