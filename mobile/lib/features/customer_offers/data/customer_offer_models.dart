enum OfferTier {
  all,
  silver,
  gold,
  platinum;

  static OfferTier fromApi(String? value) {
    switch ((value ?? '').toLowerCase()) {
      case 'silver':
        return OfferTier.silver;
      case 'gold':
        return OfferTier.gold;
      case 'platinum':
        return OfferTier.platinum;
      default:
        return OfferTier.all;
    }
  }

  String get label =>
      name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}

class CustomerOffer {
  final String id;
  final String title;
  final String description;
  final String serviceName;
  final OfferTier tier;
  final num discountPercent;
  final num cashPrice;
  final int wowPoints;
  final DateTime? validUntil;

  const CustomerOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.serviceName,
    required this.tier,
    required this.discountPercent,
    required this.cashPrice,
    required this.wowPoints,
    this.validUntil,
  });

  factory CustomerOffer.fromJson(Map<String, dynamic> json) {
    final nested = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;
    num readNum(String key) {
      final value = nested[key];
      return value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
    }

    return CustomerOffer(
      id: (nested['id'] ?? nested['offer_id'] ?? '').toString(),
      title: (nested['title'] ?? nested['name'] ?? '').toString(),
      description: (nested['description'] ?? '').toString(),
      serviceName:
          (nested['service_name'] ?? nested['serviceName'] ?? '').toString(),
      tier: OfferTier.fromApi(
        nested['tier']?.toString() ?? nested['eligible_tier']?.toString(),
      ),
      discountPercent: readNum('discount_percent'),
      cashPrice: readNum('cash_price'),
      wowPoints: readNum('wow_points').toInt(),
      validUntil: DateTime.tryParse(
        (nested['valid_until'] ??
                nested['validUntil'] ??
                nested['expires_at'] ??
                '')
            .toString(),
      ),
    );
  }
}

class CustomerOffersException implements Exception {
  final String message;
  const CustomerOffersException(this.message);

  @override
  String toString() => message;
}
