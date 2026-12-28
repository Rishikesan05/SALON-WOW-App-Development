import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/core/utils/validators.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/customer_profile/data/customer_profile_models.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  group('QA i18n — Unicode, Sinhala, Tamil, accented & emoji names', () {
    test('AuthUser.firstName preserves Sinhala, Tamil, and accented Latin names', () {
      expect(
        AuthUser.fromJson({'full_name': 'කසුන් පෙරේරා'}).firstName,
        'කසුන්',
      );
      expect(
        AuthUser.fromJson({'full_name': 'ரிஷிகேசன் குமார்'}).firstName,
        'ரிஷிகேசன்',
      );
      expect(
        AuthUser.fromJson({'full_name': 'José Álvarez'}).firstName,
        'José',
      );
      expect(
        AuthUser.fromJson({'full_name': 'Amélie Laurent'}).firstName,
        'Amélie',
      );
    });

    test('initials helpers do not throw on Unicode, single-char, or accented names', () {
      for (final name in ['කසුන් පෙරේරා', 'ரிஷி', 'Élodie Martin', 'Z', '  ']) {
        expect(() => Stylist.fromJson({'name': name}).initials, returnsNormally);
        expect(() => StylistProfile.fromJson({'name': name}).initials, returnsNormally);
        expect(() => CustomerProfile(name: name).initials, returnsNormally);
      }
      expect(const CustomerProfile(name: 'Élodie Martin').initials, 'ÉM');
      expect(Stylist.fromJson({'name': 'Z'}).initials, 'Z');
    });

    test('Validators cleanly handle non-ASCII emails and unicode whitespace', () {
      expect(Validators.isGmail('user@gmail.com\u200B'), isFalse);
      expect(Validators.normalizeLkPhone('٠٧٧١٢٣٤٥٦٧'), isNull); // Arabic-Indic digits
      expect(Validators.hasNumberOrSymbol('पासवर्ड'), isTrue); // Devanagari chars match non-ASCII symbol rule
      expect(Validators.isEmail('kasun@gmail.com'), isTrue);
    });
  });
}
