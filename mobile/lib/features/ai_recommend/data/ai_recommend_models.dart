class SalonDetails {
  final String name;
  final String address;
  final String phone;
  final String rating;
  final Map<String, String> openingHours;
  final String mapUrl;

  const SalonDetails({
    this.name = 'Salon WOW',
    this.address = '',
    this.phone = '',
    this.rating = '',
    this.openingHours = const {},
    this.mapUrl = '',
  });

  factory SalonDetails.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final rawHours = data['opening_hours'] ?? data['openingHours'];
    final hours = <String, String>{};
    if (rawHours is Map) {
      rawHours.forEach((key, value) {
        hours[key.toString()] = value.toString();
      });
    }
    return SalonDetails(
      name: (data['name'] ?? data['salon_name'] ?? 'Salon WOW').toString(),
      address: (data['address'] ?? '').toString(),
      phone: (data['phone'] ?? data['contact'] ?? '').toString(),
      rating: (data['rating'] ?? data['google_rating'] ?? '').toString(),
      openingHours: hours,
      mapUrl: (data['map_url'] ?? data['maps_url'] ?? '').toString(),
    );
  }
}

class AiRecommendation {
  final String id;
  final String title;
  final String description;
  final String faceShape;
  final int matchPercent;

  const AiRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.faceShape,
    required this.matchPercent,
  });

  factory AiRecommendation.fromJson(Map<String, dynamic> json) {
    final numMatch = json['match_percent'] ?? json['matchPercent'] ?? 0;
    return AiRecommendation(
      id: (json['id'] ?? json['style_id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      faceShape: (json['face_shape'] ?? json['faceShape'] ?? '').toString(),
      matchPercent:
          numMatch is num ? numMatch.toInt() : int.tryParse('$numMatch') ?? 0,
    );
  }
}

class AiRecommendException implements Exception {
  final String message;
  const AiRecommendException(this.message);

  @override
  String toString() => message;
}
