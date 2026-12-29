class SalonDetails {
  final String name;
  final String address;
  final String city;
  final String phone;
  final String rating;
  final int reviewCount;
  final int establishedYear;
  final String opensAt;
  final String closesAt;
  final Map<String, String> openingHours;
  final String mapUrl;

  const SalonDetails({
    this.name = 'Salon WOW',
    this.address = '',
    this.city = 'Belihuloya',
    this.phone = '',
    this.rating = '',
    this.reviewCount = 184,
    this.establishedYear = 2019,
    this.opensAt = '09:00',
    this.closesAt = '19:00',
    this.openingHours = const {},
    this.mapUrl = '',
  });

  static String _formatClock(dynamic raw, String fallback) {
    final text = (raw ?? '').toString().trim();
    if (text.isEmpty) return fallback;
    final isoMatch = RegExp(r'T(\d{2}:\d{2})').firstMatch(text);
    if (isoMatch != null) return isoMatch.group(1)!;
    final hmMatch = RegExp(r'^(\d{2}:\d{2})').firstMatch(text);
    if (hmMatch != null) return hmMatch.group(1)!;
    return text;
  }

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
    final rawReviews = data['google_review_count'] ?? data['reviewCount'];
    final rawEst = data['established_year'] ?? data['establishedYear'];
    return SalonDetails(
      name: (data['name'] ?? data['salon_name'] ?? 'Salon WOW').toString(),
      address: (data['address'] ?? '').toString(),
      city: (data['city'] ?? 'Belihuloya').toString(),
      phone: (data['phone'] ?? data['contact'] ?? '').toString(),
      rating: (data['rating'] ?? data['google_rating'] ?? '').toString(),
      reviewCount: rawReviews is num
          ? rawReviews.toInt()
          : int.tryParse('${rawReviews ?? ''}') ?? 184,
      establishedYear: rawEst is num
          ? rawEst.toInt()
          : int.tryParse('${rawEst ?? ''}') ?? 2019,
      opensAt: _formatClock(data['opens_at'] ?? data['opensAt'], '09:00'),
      closesAt: _formatClock(data['closes_at'] ?? data['closesAt'], '19:00'),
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

/// Facial proportion ratios returned by MediaPipe Face Mesh in hair-ai-service.
class FaceHints {
  final double lengthToWidth;
  final double jawToCheek;

  const FaceHints({
    required this.lengthToWidth,
    required this.jawToCheek,
  });

  factory FaceHints.fromJson(Map<String, dynamic> json) {
    double readDouble(String snake, String camel) {
      final raw = json[snake] ?? json[camel];
      if (raw is num) return raw.toDouble();
      return double.tryParse('${raw ?? ''}') ?? 0.0;
    }

    return FaceHints(
      lengthToWidth: readDouble('length_to_width', 'lengthToWidth'),
      jawToCheek: readDouble('jaw_to_cheek', 'jawToCheek'),
    );
  }
}

/// Response model for `POST /ai/validate-face`.
class FaceCheckResult {
  final bool ok;
  final String? reason;
  final FaceHints? hints;

  const FaceCheckResult({
    required this.ok,
    this.reason,
    this.hints,
  });

  factory FaceCheckResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    final rawHints = data['hints'];
    return FaceCheckResult(
      ok: data['ok'] == true,
      reason: data['reason']?.toString(),
      hints: rawHints is Map
          ? FaceHints.fromJson(Map<String, dynamic>.from(rawHints))
          : null,
    );
  }
}

/// Response model for `POST /ai/try-on`.
class TryOnResult {
  final String style;
  final String mimeType;
  final String imageBase64;

  const TryOnResult({
    required this.style,
    required this.mimeType,
    required this.imageBase64,
  });

  factory TryOnResult.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    return TryOnResult(
      style: (data['style'] ?? '').toString(),
      mimeType: (data['mime_type'] ?? data['mimeType'] ?? 'image/jpeg').toString(),
      imageBase64:
          (data['image_base64'] ?? data['imageBase64'] ?? '').toString(),
    );
  }
}
