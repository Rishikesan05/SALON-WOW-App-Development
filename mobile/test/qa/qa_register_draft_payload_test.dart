import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/auth/data/auth_models.dart';

void main() {
  group('QA — RegisterDraft.toJson payload contract', () {
    test('serializes required fields and trimmed city_location', () {
      const draft = RegisterDraft(
        fullName: 'Sanduni Fernando',
        phone: '+94771234567',
        email: 'sanduni.fernando@gmail.com',
        gender: Gender.female,
        city: '  Belihuloya  ',
        password: 'Password1!',
      );
      final json = draft.toJson();
      expect(json['full_name'], 'Sanduni Fernando');
      expect(json['phone'], '+94771234567');
      expect(json['email'], 'sanduni.fernando@gmail.com');
      expect(json['gender'], 'FEMALE');
      expect(json['city_location'], 'Belihuloya');
      expect(json['password'], 'Password1!');
    });

    test('omits city_location when empty or whitespace-only', () {
      const draft = RegisterDraft(
        fullName: 'Kasun Silva',
        phone: '+94779876543',
        email: 'kasun@gmail.com',
        gender: Gender.male,
        city: '   ',
        password: 'Password1!',
      );
      final json = draft.toJson();
      expect(json.containsKey('city_location'), isFalse);
      expect(json['gender'], 'MALE');
    });
  });
}
