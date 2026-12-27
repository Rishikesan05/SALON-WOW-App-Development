import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/booking/data/stylist_model.dart';
import 'package:salon_wow/features/booking/data/time_slot_model.dart';

void main() {
  group('Stylist model parsing', () {
    test('parses valid JSON payload and exposes helpers', () {
      final stylist = Stylist.fromJson(<String, dynamic>{
        'stylist_id': 'st-101',
        'name': 'Nethmi Rathnayake',
        'gender': 'FEMALE',
        'title': 'Senior Stylist',
        'specialization': 'Hair coloring and bridal styling',
        'experience_years': 6,
        'status': 'ACTIVE',
      });

      expect(stylist.stylistId, 'st-101');
      expect(stylist.name, 'Nethmi Rathnayake');
      expect(stylist.gender, 'FEMALE');
      expect(stylist.genderLabel, 'Female');
      expect(stylist.title, 'Senior Stylist');
      expect(stylist.specialization, 'Hair coloring and bridal styling');
      expect(stylist.experienceYears, 6);
      expect(stylist.isActive, isTrue);
      expect(stylist.initials, 'NR');
    });

    test('handles string experience years and inactive status', () {
      final stylist = Stylist.fromJson(<String, dynamic>{
        'stylist_id': 'st-202',
        'name': 'Pubudu',
        'gender': 'male',
        'title': 'Master Barber',
        'specialization': 'Classic cuts',
        'experience_years': '8',
        'status': 'inactive',
      });

      expect(stylist.experienceYears, 8);
      expect(stylist.genderLabel, 'Male');
      expect(stylist.isActive, isFalse);
      expect(stylist.initials, 'P');
    });

    test('round-trips via toJson', () {
      const original = Stylist(
        stylistId: 'st-303',
        name: 'Kasun Perera',
        gender: 'MALE',
        title: 'Lead Stylist',
        specialization: 'Fades and beard trim',
        experienceYears: 5,
      );

      final parsed = Stylist.fromJson(original.toJson());
      expect(parsed.stylistId, original.stylistId);
      expect(parsed.name, original.name);
      expect(parsed.experienceYears, original.experienceYears);
      expect(parsed.status, 'ACTIVE');
    });
  });

  group('TimeSlot model parsing', () {
    test('parses AVAILABLE slot accurately', () {
      final slot = TimeSlot.fromJson(<String, dynamic>{
        'start_time': '2026-12-27T04:00:00.000Z',
        'end_time': '2026-12-27T04:30:00.000Z',
        'status': 'AVAILABLE',
      });

      expect(slot.status, TimeSlotStatus.available);
      expect(slot.isAvailable, isTrue);
      expect(slot.isBooked, isFalse);
      expect(slot.isBlocked, isFalse);
      expect(slot.blockTitle, isNull);
    });

    test('parses BOOKED and BLOCKED slots with block title', () {
      final booked = TimeSlot.fromJson(<String, dynamic>{
        'start_time': '2026-12-27T05:00:00.000Z',
        'end_time': '2026-12-27T05:30:00.000Z',
        'status': 'booked',
      });
      final blocked = TimeSlot.fromJson(<String, dynamic>{
        'start_time': '2026-12-27T06:00:00.000Z',
        'end_time': '2026-12-27T06:30:00.000Z',
        'status': 'BLOCKED',
        'block_title': 'Lunch Break',
      });

      expect(booked.isBooked, isTrue);
      expect(booked.isAvailable, isFalse);
      expect(blocked.isBlocked, isTrue);
      expect(blocked.blockTitle, 'Lunch Break');
      expect(blocked.toJson()['block_title'], 'Lunch Break');
    });
  });
}
