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

/// UI filter categories from the Figma Offers screen.
enum CustomerOfferCategory {
  packages('Packages'),
  seasonal('Seasonal'),
  discounts('Discounts');

  final String label;

  const CustomerOfferCategory(this.label);
}

class CustomerOfferStylist {
  final String stylistId;
  final String name;
  final String gender;
  final String title;

  const CustomerOfferStylist({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
  });

  factory CustomerOfferStylist.fromJson(Map<String, dynamic> json) {
    return CustomerOfferStylist(
      stylistId: (json['stylist_id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      gender: (json['gender'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
    );
  }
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
  final CustomerOfferStylist? stylist;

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
    this.stylist,
  });

  factory CustomerOffer.fromJson(Map<String, dynamic> json) {
    final nested = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    num readNum(String key) {
      final value = nested[key];
      return value is num ? value : num.tryParse(value?.toString() ?? '') ?? 0;
    }

    final rawStylist = nested['stylist'];

    return CustomerOffer(
      id: (nested['id'] ?? nested['offer_id'] ?? '').toString(),
      title: (nested['title'] ?? nested['name'] ?? '').toString(),
      description: (nested['description'] ?? '').toString(),
      serviceName:
          (nested['service_name'] ?? nested['serviceName'] ?? '').toString(),
      tier: OfferTier.fromApi(
        nested['tier']?.toString() ??
            nested['target_tier']?.toString() ??
            nested['eligible_tier']?.toString(),
      ),
      discountPercent: readNum('discount_percent'),
      cashPrice: readNum('cash_price'),
      wowPoints: (nested['wow_points'] != null
              ? readNum('wow_points')
              : readNum('points_cost'))
          .toInt(),
      validUntil: DateTime.tryParse(
        (nested['valid_until'] ??
                nested['validUntil'] ??
                nested['expires_at'] ??
                '')
            .toString(),
      ),
      stylist: rawStylist is Map
          ? CustomerOfferStylist.fromJson(
              Map<String, dynamic>.from(rawStylist),
            )
          : null,
    );
  }

  /// Best-effort Figma category classification based on title and description.
  /// Seasonal keywords are checked before bundle keywords so offers like
  /// "Midweek Scalp & Style · Organic detox ritual" are treated as Seasonal.
  CustomerOfferCategory get category {
    final combined = '$title $description'.toLowerCase();

    if (combined.contains('christmas') ||
        combined.contains('new year') ||
        combined.contains('festive') ||
        combined.contains('season') ||
        combined.contains('autumn') ||
        combined.contains('winter') ||
        combined.contains('summer') ||
        combined.contains('spring') ||
        combined.contains('midweek') ||
        combined.contains('mid-week') ||
        combined.contains('weekend')) {
      return CustomerOfferCategory.seasonal;
    }

    if (combined.contains('package') ||
        combined.contains('bundle') ||
        combined.contains('combo') ||
        combined.contains('2-in-1') ||
        combined.contains('ritual')) {
      return CustomerOfferCategory.packages;
    }

    return CustomerOfferCategory.discounts;
  }

  /// Computed pre-discount price (rounded to 2 decimals).
  double get originalPrice {
    final percent = discountPercent.toDouble();
    final finalPrice = cashPrice.toDouble();
    if (percent <= 0 || percent >= 100) return finalPrice;
    return double.parse((finalPrice / (1 - percent / 100)).toStringAsFixed(2));
  }

  /// Amount the customer saves vs. the original price.
  double get savingsAmount {
    final diff = originalPrice - cashPrice.toDouble();
    return diff > 0 ? double.parse(diff.toStringAsFixed(2)) : 0;
  }
}

class CustomerOffersException implements Exception {
  final String message;
  const CustomerOffersException(this.message);

  @override
  String toString() => message;
}

/// `Valid till 15 Oct 2027` / `Valid till today` / `Expired` / `No expiry`.
String formatOfferValidUntil(DateTime? validUntil, {DateTime? now}) {
  if (validUntil == null) return 'No expiry';
  final current = (now ?? DateTime.now()).toLocal();
  final target = validUntil.toLocal();
  final diffDays = target.difference(current).inDays;
  if (diffDays < 0) return 'Expired';
  if (diffDays == 0) return 'Valid till today';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return 'Valid till ${target.day} ${months[target.month - 1]} ${target.year}';
}

/// Whole days remaining until expiry, or null when there is no expiry.
int? offerDaysRemaining(DateTime? validUntil, {DateTime? now}) {
  if (validUntil == null) return null;
  final current = (now ?? DateTime.now()).toLocal();
  final target = validUntil.toLocal();
  final diff = target.difference(current).inDays;
  return diff < 0 ? 0 : diff;
}