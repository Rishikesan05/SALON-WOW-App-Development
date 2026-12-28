import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/stylists/data/stylist_models.dart';

void main() {
  group('StylistGender', () {
    test('apiValue and label mapping', () {
      expect(StylistGender.male.apiValue, 'MALE');
      expect(StylistGender.female.apiValue, 'FEMALE');
      expect(StylistGender.male.label, 'Male');
      expect(StylistGender.female.label, 'Female');
    });

    test('fromApiValue handles case and unknown values', () {
      expect(StylistGender.fromApiValue('male'), StylistGender.male);
      expect(StylistGender.fromApiValue(' FEMALE '), StylistGender.female);
      expect(StylistGender.fromApiValue('unknown'), StylistGender.female);
      expect(StylistGender.fromApiValue(null), StylistGender.female);
    });
  });

  group('StylistStatus', () {
    test('apiValue and label mapping', () {
      expect(StylistStatus.active.apiValue, 'ACTIVE');
      expect(StylistStatus.inactive.apiValue, 'INACTIVE');
      expect(StylistStatus.active.label, 'Active');
      expect(StylistStatus.inactive.label, 'On Leave');
    });

    test('fromApiValue handles case and unknown values', () {
      expect(StylistStatus.fromApiValue('inactive'), StylistStatus.inactive);
      expect(StylistStatus.fromApiValue(' ACTIVE '), StylistStatus.active);
      expect(StylistStatus.fromApiValue('nope'), StylistStatus.active);
      expect(StylistStatus.fromApiValue(null), StylistStatus.active);
    });
  });

  group('StylistProfile', () {
    test('fromJson parses full stylist payload', () {
      final stylist = StylistProfile.fromJson({
        'stylist_id': 'st-1',
        'name': 'Nimali Fernando',
        'gender': 'FEMALE',
        'title': 'Master Stylist',
        'specialization': 'Ladies Hair Styling, Ayurvedic Treatment',
        'experience_years': 8,
        'status': 'ACTIVE',
      });

      expect(stylist.stylistId, 'st-1');
      expect(stylist.name, 'Nimali Fernando');
      expect(stylist.gender, StylistGender.female);
      expect(stylist.title, 'Master Stylist');
      expect(stylist.specialization, 'Ladies Hair Styling, Ayurvedic Treatment');
      expect(stylist.experienceYears, 8);
      expect(stylist.status, StylistStatus.active);
    });

    test('fromJson handles missing fields with safe defaults', () {
      final stylist = StylistProfile.fromJson(const {});

      expect(stylist.stylistId, '');
      expect(stylist.name, '');
      expect(stylist.gender, StylistGender.female);
      expect(stylist.experienceYears, 0);
      expect(stylist.status, StylistStatus.active);
    });

    test('initials returns first letters of first and last name', () {
      final stylist = StylistProfile.fromJson({
        'stylist_id': 'st-2',
        'name': 'Kavinda Silva',
        'gender': 'MALE',
        'title': 'Senior Colorist',
        'specialization': 'Mens Precision Cut',
        'experience_years': 11,
        'status': 'ACTIVE',
      });

      expect(stylist.initials, 'KS');
    });

    test('initials handles single word names', () {
      final stylist = StylistProfile.fromJson({
        'stylist_id': 'st-3',
        'name': 'Samantha',
        'gender': 'FEMALE',
        'title': 'Stylist',
        'specialization': 'Hair Styling',
        'experience_years': 5,
        'status': 'ACTIVE',
      });

      expect(stylist.initials, 'S');
    });

    test('initials falls back to question mark for empty name', () {
      final stylist = StylistProfile.fromJson({
        'stylist_id': 'st-4',
        'name': '   ',
        'gender': 'FEMALE',
        'title': 'Stylist',
        'specialization': 'Hair Styling',
        'experience_years': 5,
        'status': 'ACTIVE',
      });

      expect(stylist.initials, '?');
    });
  });

  group('StylistsQuery', () {
    test('toQueryParams omits null filters', () {
      const query = StylistsQuery();
      expect(query.toQueryParams(), isEmpty);
    });

    test('toQueryParams includes provided filters', () {
      const query = StylistsQuery(
        gender: StylistGender.male,
        status: StylistStatus.active,
      );

      expect(query.toQueryParams(), {
        'gender': 'MALE',
        'status': 'ACTIVE',
      });
    });

    test('equality and hashCode are value-based', () {
      const a = StylistsQuery(
        gender: StylistGender.female,
        status: StylistStatus.inactive,
      );
      const b = StylistsQuery(
        gender: StylistGender.female,
        status: StylistStatus.inactive,
      );
      const c = StylistsQuery(
        gender: StylistGender.male,
        status: StylistStatus.inactive,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });
}