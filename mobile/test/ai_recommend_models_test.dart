import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';

void main() {
  group('SalonDetails', () {
    test('fromJson parses direct payload', () {
      final salon = SalonDetails.fromJson({
        'name': 'Salon WOW Pambahinna',
        'address': 'Pambahinna, Belihuloya',
        'phone': '+94771234567',
        'google_rating': '4.9',
        'map_url': 'https://maps.example.com/salon',
        'opening_hours': {
          'Monday - Saturday': '8:30 AM - 7:30 PM',
          'Sunday': '9:00 AM - 5:00 PM',
        },
      });

      expect(salon.name, 'Salon WOW Pambahinna');
      expect(salon.address, 'Pambahinna, Belihuloya');
      expect(salon.phone, '+94771234567');
      expect(salon.rating, '4.9');
      expect(salon.mapUrl, 'https://maps.example.com/salon');
      expect(salon.openingHours['Monday - Saturday'], '8:30 AM - 7:30 PM');
    });

    test('fromJson unwraps data wrapper', () {
      final salon = SalonDetails.fromJson({
        'data': {
          'salon_name': 'Salon WOW',
          'contact': '+94770000000',
          'rating': '4.5',
        },
      });

      expect(salon.name, 'Salon WOW');
      expect(salon.phone, '+94770000000');
      expect(salon.rating, '4.5');
    });

    test('fromJson falls back to defaults when fields are missing', () {
      final salon = SalonDetails.fromJson(const {});
      expect(salon.name, 'Salon WOW');
      expect(salon.address, '');
      expect(salon.phone, '');
      expect(salon.rating, '');
      expect(salon.openingHours, isEmpty);
      expect(salon.mapUrl, '');
    });

    test('fromJson accepts openingHours camelCase key', () {
      final salon = SalonDetails.fromJson({
        'openingHours': {'Mon': '9-5'},
      });
      expect(salon.openingHours['Mon'], '9-5');
    });
  });

  group('AiRecommendation', () {
    test('fromJson parses snake_case payload', () {
      final rec = AiRecommendation.fromJson({
        'style_id': 'style-1',
        'name': 'Textured Crop',
        'description': 'Short textured crop with soft sides.',
        'face_shape': 'Oval',
        'match_percent': 92,
      });

      expect(rec.id, 'style-1');
      expect(rec.title, 'Textured Crop');
      expect(rec.description, 'Short textured crop with soft sides.');
      expect(rec.faceShape, 'Oval');
      expect(rec.matchPercent, 92);
    });

    test('fromJson accepts camelCase keys and numeric strings', () {
      final rec = AiRecommendation.fromJson({
        'id': 'style-2',
        'title': 'Soft Waves',
        'faceShape': 'Round',
        'matchPercent': '75',
      });

      expect(rec.id, 'style-2');
      expect(rec.title, 'Soft Waves');
      expect(rec.faceShape, 'Round');
      expect(rec.matchPercent, 75);
    });

    test('fromJson defaults matchPercent to 0 when missing', () {
      final rec = AiRecommendation.fromJson(const {});
      expect(rec.matchPercent, 0);
      expect(rec.title, '');
    });
  });
}