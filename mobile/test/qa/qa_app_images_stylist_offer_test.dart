import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/constants/app_images.dart';

void main() {
  group('QA — AppImages.forStylist & forOffer asset matching', () {
    test('forStylist selects female portrait for FEMALE gender or Mrs/Nimali names', () {
      expect(AppImages.forStylist('FEMALE'), AppImages.stylistFemale);
      expect(AppImages.forStylist('  female  '), AppImages.stylistFemale);
      expect(AppImages.forStylist(null, name: 'Mrs. Pubudu'), AppImages.stylistFemale);
      expect(AppImages.forStylist('MALE', name: 'Nimali Perera'), AppImages.stylistFemale);
    });

    test('forStylist selects male portrait for MALE, empty, or unknown gender', () {
      expect(AppImages.forStylist('MALE'), AppImages.stylistMale);
      expect(AppImages.forStylist(null), AppImages.stylistMale);
      expect(AppImages.forStylist(''), AppImages.stylistMale);
      expect(AppImages.forStylist('OTHER', name: 'Mr. Pubudu'), AppImages.stylistMale);
    });

    test('forOffer matches grooming, styling, and fallback offer photos', () {
      expect(AppImages.forOffer('Executive Grooming Pack'), AppImages.beardGrooming);
      expect(AppImages.forOffer('Men Midweek Refresh'), AppImages.beardGrooming);
      expect(AppImages.forOffer('Beard Revival Deal'), AppImages.beardGrooming);
      expect(AppImages.forOffer('Signature Style Ritual'), AppImages.womenStyling);
      expect(AppImages.forOffer('Bridal Blowout Offer'), AppImages.womenStyling);
      expect(AppImages.forOffer('Weekend Cut Promo'), AppImages.womenStyling);
      expect(AppImages.forOffer('Festive Surprise Voucher'), AppImages.spaTreatment);
      expect(AppImages.forOffer(''), AppImages.spaTreatment);
    });
  });
}
