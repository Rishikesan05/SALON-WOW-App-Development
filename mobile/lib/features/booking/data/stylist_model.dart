/// Stylist model representing a Salon WOW staff member returned by `/stylists`.
class Stylist {
  final String stylistId;
  final String name;
  final String gender;
  final String title;
  final String specialization;
  final int experienceYears;
  final String status;

  const Stylist({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
    required this.specialization,
    required this.experienceYears,
    this.status = 'ACTIVE',
  });

  bool get isActive => status.trim().toUpperCase() == 'ACTIVE';

  String get genderLabel =>
      gender.trim().toUpperCase() == 'MALE' ? 'Male' : 'Female';

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}'
        .toUpperCase();
  }

  factory Stylist.fromJson(Map<String, dynamic> json) {
    return Stylist(
      stylistId: '${json['stylist_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      gender: '${json['gender'] ?? 'FEMALE'}'.toUpperCase(),
      title: '${json['title'] ?? ''}',
      specialization: '${json['specialization'] ?? ''}',
      experienceYears: _parseInt(json['experience_years']),
      status: '${json['status'] ?? 'ACTIVE'}'.toUpperCase(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'stylist_id': stylistId,
        'name': name,
        'gender': gender,
        'title': title,
        'specialization': specialization,
        'experience_years': experienceYears,
        'status': status,
      };
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}
