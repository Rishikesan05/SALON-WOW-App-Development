import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/data/ai_recommend_models.dart';
import 'package:salon_wow/features/ai_recommend/presentation/ai_recommend_screens.dart';

void main() {
  test('SalonDetails parses settings payload', () {
    final salon = SalonDetails.fromJson({
      'name': 'Salon WOW Colombo',
      'address': 'Kandy',
      'phone': '+94112345678',
      'google_rating': '4.9',
    });
    expect(salon.name, 'Salon WOW Colombo');
    expect(salon.rating, '4.9');
  });

  testWidgets('AI recommendation screen shows photo preview',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AiRecommendScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ai_photo_preview')), findsOneWidget);
    expect(find.text('Try AI hair recommendation'), findsNothing);
  });
}
