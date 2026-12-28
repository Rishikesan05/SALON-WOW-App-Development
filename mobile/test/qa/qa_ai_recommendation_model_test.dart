import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';

void main() {
  group('QA — AiRecommendation.fromJson & AiRecommendException', () {
    test('supports snake_case and camelCase keys and numeric coercion', () {
      final r1 = AiRecommendation.fromJson({
        'id': 'ai-1',
        'title': 'Textured Crop',
        'description': 'Sharp modern look',
        'face_shape': 'Oval',
        'match_percent': 94,
      });
      final r2 = AiRecommendation.fromJson({
        'style_id': 'ai-2',
        'name': 'Layered Waves',
        'faceShape': 'Heart',
        'matchPercent': '88',
      });

      expect(r1.matchPercent, 94);
      expect(r1.faceShape, 'Oval');
      expect(r2.id, 'ai-2');
      expect(r2.title, 'Layered Waves');
      expect(r2.matchPercent, 88);
    });

    test('defaults matchPercent to 0 on invalid values', () {
      final r = AiRecommendation.fromJson({'match_percent': 'n/a'});
      expect(r.matchPercent, 0);
    });

    test('AiRecommendException preserves readable message', () {
      const ex = AiRecommendException('No AI credits remaining');
      expect(ex.toString(), 'No AI credits remaining');
    });
  });
}
