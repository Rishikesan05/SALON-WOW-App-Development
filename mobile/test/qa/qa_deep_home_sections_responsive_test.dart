import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/home/presentation/widgets/home_content_sections.dart';
import 'package:salon_wow/features/home/presentation/widgets/home_top_sections.dart';

void main() {
  const goldUser = AuthUser(
    userId: 'u1',
    fullName: 'Rishikesan Kumar',
    phone: '+94771234567',
    email: 'rishikesan.wow@gmail.com',
    role: 'CUSTOMER',
    aiCredits: 2,
    loyaltyPoints: 1250,
    loyaltyTier: 'GOLD',
  );

  const platinumUser = AuthUser(
    userId: 'u2',
    fullName: 'Dilani Perera',
    phone: '+94779998888',
    email: 'dilani@gmail.com',
    role: 'CUSTOMER',
    aiCredits: 0,
    loyaltyPoints: 102450,
    loyaltyTier: 'PLATINUM',
  );

  const viewports = [Size(430, 1400), Size(480, 1400), Size(768, 1400)];

  group('QA Deep — Customer Home top & content sections responsive matrix', () {
    for (final size in viewports) {
      testWidgets('renders all home cards without overflow at ${size.width.toInt()}px', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var taps = 0;
        final aboutActions = <String>[];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeTopBar(
                      onNotifications: () => taps++,
                      onProfile: () => taps++,
                    ),
                    const SizedBox(height: 12),
                    const HomeGreeting(user: goldUser),
                    const SizedBox(height: 12),
                    BookAppointmentButton(onPressed: () => taps++),
                    const SizedBox(height: 12),
                    AiRecommendationCard(credits: 2, onTry: () => taps++),
                    const SizedBox(height: 12),
                    const HomeSectionHeader(title: 'Upcoming Appointment', dot: true),
                    const SizedBox(height: 8),
                    UpcomingAppointmentCard(onViewDetails: () => taps++),
                    const SizedBox(height: 12),
                    HomeSectionHeader(
                      title: 'Popular Services',
                      action: 'See all',
                      onAction: () => taps++,
                    ),
                    const SizedBox(height: 8),
                    PopularServicesList(onAdd: () => taps++),
                    const SizedBox(height: 12),
                    SpecialOfferCard(onClaim: () => taps++),
                    const SizedBox(height: 12),
                    AboutSalonCard(onAction: aboutActions.add),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('SALON WOW'), findsOneWidget);
        expect(find.text('1,250 pts'), findsOneWidget);
        expect(find.text('Gold Member'), findsOneWidget);
        expect(find.text('250 pts to Platinum'), findsOneWidget);
        expect(find.text('2 CREDITS AVAILABLE'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('HomeGreeting handles guest (null user) and large Platinum point totals', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                HomeGreeting(user: null),
                HomeGreeting(user: platinumUser),
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.textContaining('there'), findsOneWidget);
      expect(find.text('0 pts'), findsOneWidget);
      expect(find.text('Silver Member'), findsOneWidget);
      expect(find.text('500 pts to Gold'), findsOneWidget);

      expect(find.textContaining('Dilani'), findsOneWidget);
      expect(find.text('102,450 pts'), findsOneWidget);
      expect(find.text('Platinum Member'), findsOneWidget);
      expect(find.textContaining('to Platinum'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wires every interactive callback on About, Book, AI, Offer, and Appointment cards', (tester) async {
      var bookCount = 0;
      var aiCount = 0;
      var detailsCount = 0;
      var claimCount = 0;
      final aboutLabels = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  BookAppointmentButton(onPressed: () => bookCount++),
                  AiRecommendationCard(credits: 0, onTry: () => aiCount++),
                  UpcomingAppointmentCard(onViewDetails: () => detailsCount++),
                  SpecialOfferCard(onClaim: () => claimCount++),
                  AboutSalonCard(onAction: aboutLabels.add),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final label in [
        'Book an Appointment',
        'Try now',
        'View Details',
        'Claim Offer →',
        'Call',
        'Directions',
        'Details',
      ]) {
        final finder = find.text(label);
        await tester.ensureVisible(finder);
        await tester.tap(finder);
        await tester.pump();
      }

      expect(bookCount, 1);
      expect(aiCount, 1);
      expect(detailsCount, 1);
      expect(claimCount, 1);
      expect(aboutLabels, ['Call', 'Directions', 'Details']);
      expect(find.text('0 CREDITS AVAILABLE'), findsOneWidget);
    });
  });
}
