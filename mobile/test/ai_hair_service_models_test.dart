import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';

void main() {
  group('FaceHints', () {
    test('parses snake_case ratio hints', () {
      final hints = FaceHints.fromJson({
        'length_to_width': 1.32,
        'jaw_to_cheek': 0.78,
      });
      expect(hints.lengthToWidth, 1.32);
      expect(hints.jawToCheek, 0.78);
    });

    test('parses camelCase ratio hints with defaults', () {
      final hints = FaceHints.fromJson({
        'lengthToWidth': '1.25',
      });
      expect(hints.lengthToWidth, 1.25);
      expect(hints.jawToCheek, 0.0);
    });
  });

  group('FaceCheckResult', () {
    test('parses valid face check with nested hints', () {
      final result = FaceCheckResult.fromJson({
        'ok': true,
        'reason': null,
        'hints': {
          'length_to_width': 1.28,
          'jaw_to_cheek': 0.82,
        },
      });
      expect(result.ok, isTrue);
      expect(result.reason, isNull);
      expect(result.hints, isNotNull);
      expect(result.hints!.lengthToWidth, 1.28);
    });

    test('parses failed face check with reason', () {
      final result = FaceCheckResult.fromJson({
        'ok': false,
        'reason': 'Lighting is too dark or too bright.',
      });
      expect(result.ok, isFalse);
      expect(result.reason, 'Lighting is too dark or too bright.');
      expect(result.hints, isNull);
    });
  });

  group('TryOnResult', () {
    test('parses snake_case backend response', () {
      final result = TryOnResult.fromJson({
        'style': 'Textured Bob',
        'mime_type': 'image/png',
        'image_base64': 'ZmFrZQ==',
      });
      expect(result.style, 'Textured Bob');
      expect(result.mimeType, 'image/png');
      expect(result.imageBase64, 'ZmFrZQ==');
    });

    test('parses camelCase FastAPI response', () {
      final result = TryOnResult.fromJson({
        'mimeType': 'image/jpeg',
        'imageBase64': 'YWJj',
      });
      expect(result.mimeType, 'image/jpeg');
      expect(result.imageBase64, 'YWJj');
    });
  });
}
