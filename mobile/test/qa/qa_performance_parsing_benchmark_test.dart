import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/booking_models.dart';
import 'package:salon_wow/features/customer_notifications/data/customer_notification_models.dart';
import 'package:salon_wow/features/customer_offers/data/customer_offer_models.dart';
import 'package:salon_wow/features/services/data/service_models.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  group('QA Perf — Parsing throughput & large list rendering', () {
    test('parses 1,000 records per core domain model within CI latency budget (<2000ms)', () {
      final sw = Stopwatch()..start();

      for (var i = 0; i < 1000; i++) {
        AuthUser.fromJson({
          'user_id': 'u-$i',
          'full_name': 'Customer $i',
          'phone': '+9477${i.toString().padLeft(7, '0')}',
          'email': 'c$i@gmail.com',
          'role': 'CUSTOMER',
          'ai_credits': 2,
          'loyalty_points': i,
          'loyalty_tier': 'GOLD',
        });
        SalonService.fromJson({
          'service_id': 's-$i',
          'stylist_id': 'st-1',
          'category': 'MEN',
          'name': 'Service $i',
          'price': 2000 + i,
          'duration_minutes': 30,
          'points_reward': 20,
          'is_active': true,
        });
        CustomerAppointment.fromJson({
          'appointment_id': 'a-$i',
          'booking_date': '2026-12-28',
          'start_time': '2026-12-28T05:00:00Z',
          'end_time': '2026-12-28T05:30:00Z',
          'status': 'CONFIRMED',
          'total_amount': 2500,
          'service': {'name': 'Fade $i'},
          'stylist': {'name': 'Mr. Pubudu', 'title': 'Lead'},
        });
        CustomerOffer.fromJson({
          'id': 'o-$i',
          'title': 'Offer $i',
          'description': 'Seasonal promo',
          'discount_percent': 15,
          'cash_price': 1700,
          'wow_points': 170,
        });
        CustomerNotification.fromJson({
          'id': 'n-$i',
          'title': 'Notice $i',
          'message': 'Body $i',
          'type': 'BOOKING',
          'is_read': i.isEven,
          'created_at': '2026-12-28T10:00:00Z',
        });
        StylistProfile.fromJson({
          'stylist_id': 'st-$i',
          'name': 'Stylist $i',
          'gender': i.isEven ? 'MALE' : 'FEMALE',
          'title': 'Senior',
          'specialization': 'Hair',
          'experience_years': 5,
          'status': 'ACTIVE',
        });
      }

      sw.stop();
      expect(sw.elapsedMilliseconds, lessThan(2000));
    });

    testWidgets('renders and scrolls a 500-item catalog list smoothly without errors', (tester) async {
      final items = List.generate(
        500,
        (i) => SalonService(
          serviceId: 's-$i',
          stylistId: 'st-1',
          category: ServiceCategory.unisex,
          name: 'Treatment #$i',
          price: 1500.0 + i,
          durationMinutes: 30,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(items[i].name),
                trailing: Text('LKR ${items[i].price.toInt()}'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Treatment #0'), findsOneWidget);
      await tester.fling(find.byType(ListView), const Offset(0, -15000), 3000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
