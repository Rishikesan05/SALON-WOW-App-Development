import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/network/api_client.dart';

void main() {
  group('QA — ApiClient token lifecycle', () {
    test('initializes with null accessToken', () {
      final client = ApiClient();
      expect(client.accessToken, isNull);
    });

    test('stores, rotates, and clears bearer token in memory', () {
      final client = ApiClient();
      client.accessToken = 'token_v1';
      expect(client.accessToken, 'token_v1');

      client.accessToken = 'token_v2';
      expect(client.accessToken, 'token_v2');

      client.accessToken = null;
      expect(client.accessToken, isNull);
    });

    test('independent ApiClient instances do not share mutable token state', () {
      final first = ApiClient();
      final second = ApiClient();
      first.accessToken = 'session_a';
      expect(second.accessToken, isNull);
    });
  });
}
