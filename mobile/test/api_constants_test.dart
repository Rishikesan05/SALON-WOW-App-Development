import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/api_constants.dart';

void main() {
  group('ApiConstants', () {
    test('baseUrl is a non-empty string', () {
      expect(ApiConstants.baseUrl, isNotEmpty);
      expect(ApiConstants.baseUrl, isA<String>());
    });

    test('connectTimeout is a positive Duration', () {
      expect(ApiConstants.connectTimeout, isA<Duration>());
      expect(ApiConstants.connectTimeout.inMilliseconds, greaterThan(0));
    });

    test('receiveTimeout is a positive Duration', () {
      expect(ApiConstants.receiveTimeout, isA<Duration>());
      expect(ApiConstants.receiveTimeout.inMilliseconds, greaterThan(0));
    });

    test('receiveTimeout is at least connectTimeout', () {
      expect(
        ApiConstants.receiveTimeout.inMilliseconds,
        greaterThanOrEqualTo(ApiConstants.connectTimeout.inMilliseconds),
      );
    });
  });
}