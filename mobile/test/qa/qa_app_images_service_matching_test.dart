import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/app_images.dart';

void main() {
  group('QA — AppImages.forService asset matching', () {
    test('routes beard and shave keywords to beardGrooming asset', () {
      expect(AppImages.forService(name: 'Beard Trim'), AppImages.beardGrooming);
      expect(AppImages.forService(name: 'Hot Towel Shave'), AppImages.beardGrooming);
      expect(AppImages.forService(name: 'BEARD SCULPT', category: 'MEN'), AppImages.beardGrooming);
    });

    test('routes spa, facial, massage, treatment, keratin, and gloss keywords to spaTreatment', () {
      const names = [
        'Deep Scalp Spa',
        'Gold Facial',
        'Head Massage',
        'Repair Treatment',
        'Keratin Smooth',
        'Crystal Gloss',
      ];
      for (final name in names) {
        expect(AppImages.forService(name: name), AppImages.spaTreatment, reason: 'Service: $name');
      }
    });

    test('routes women styling keywords and women category to womenStyling', () {
      expect(AppImages.forService(name: 'Blow Dry'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Layered Cut'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Hair Color'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Hair Colour'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Beach Waves'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Bridal Updo'), AppImages.womenStyling);
      expect(AppImages.forService(name: 'Signature Trim', category: 'women'), AppImages.womenStyling);
    });

    test('routes men haircut/fade keywords and men category to menHaircut', () {
      expect(AppImages.forService(name: 'Classic Fade'), AppImages.menHaircut);
      expect(AppImages.forService(name: 'Precision Haircut'), AppImages.menHaircut);
      expect(AppImages.forService(name: 'Executive Trim', category: 'MEN'), AppImages.menHaircut);
    });

    test('falls back to spaTreatment for unrecognized service names', () {
      expect(AppImages.forService(name: 'Custom Consultation'), AppImages.spaTreatment);
      expect(AppImages.forService(name: ''), AppImages.spaTreatment);
    });

    test('all constant asset paths live under assets/images/ and have image extensions', () {
      const assets = [
        AppImages.logo,
        AppImages.salonInterior,
        AppImages.aiHairHero,
        AppImages.menHaircut,
        AppImages.beardGrooming,
        AppImages.womenStyling,
        AppImages.spaTreatment,
        AppImages.stylistMale,
        AppImages.stylistFemale,
      ];
      for (final path in assets) {
        expect(path, startsWith('assets/images/'));
        expect(path.endsWith('.jpg') || path.endsWith('.png'), isTrue);
      }
    });
  });
}
