import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/ai_recommend/presentation/widgets/ai_analyzing_widgets.dart';
import 'package:salon_wow/features/ai_recommend/presentation/widgets/ai_recommend_widgets.dart';
import 'package:salon_wow/features/ai_recommend/presentation/widgets/ai_try_on_preview_card.dart';

void main() {
  testWidgets('AiCreditsBanner displays balance and limit copy', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AiCreditsBanner(credits: 2)),
      ),
    );
    expect(find.text('YOUR BALANCE'), findsOneWidget);
    expect(find.text('2 Credits'), findsOneWidget);
    expect(
      find.text('Limit: 2 credits. 1 used per recommendation.'),
      findsOneWidget,
    );
  });

  testWidgets('AiHowItWorksCard displays all three guidance steps',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: AiHowItWorksCard()),
      ),
    );
    expect(find.text('Take or Upload a Photo'), findsOneWidget);
    expect(find.text('Generate Recommendations'), findsOneWidget);
    expect(find.text('Unlock More Credits'), findsOneWidget);
  });

  testWidgets('AiProgressBar and checklist render progress state',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AiProgressBar(progress: 0.7),
              AiAnalyzingChecklistCard(),
            ],
          ),
        ),
      ),
    );
    expect(find.text('70%'), findsOneWidget);
    expect(find.text('Face shape detected'), findsOneWidget);
    expect(find.text('Hair texture matched'), findsOneWidget);
    expect(find.text('Curating hairstyles...'), findsOneWidget);
  });

  testWidgets('AiTryOnPreviewCard renders caption and placeholder cleanly',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              AiTryOnPreviewCard(caption: 'Uses 1 of 2 credits'),
              AiCreditUsageLabel(text: '1 AI credit used'),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Uses 1 of 2 credits'), findsOneWidget);
    expect(find.text('1 AI credit used'), findsOneWidget);
  });
}
