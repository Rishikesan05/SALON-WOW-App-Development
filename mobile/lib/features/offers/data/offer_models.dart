/// Offer status values from Prisma `OfferStatus`.
enum OfferStatus {
  active('ACTIVE', 'Active'),
  expired('EXPIRED', 'Deactivated');

  final String apiValue;
  final String label;

  const OfferStatus(this.apiValue, this.label);

  static OfferStatus fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in OfferStatus.values) {
      if (value.apiValue == normalized) return value;
    }
    return OfferStatus.active;
  }
}

/// Offer target tier values from Prisma `OfferTargetTier`.
enum OfferTargetTier {
  all('ALL', 'All Customers'),
  silver('SILVER', 'Silver Member'),
  gold('GOLD', 'Gold Member'),
  platinum('PLATINUM', 'Platinum VIP');

  final String apiValue;
  final String label;

  const OfferTargetTier(this.apiValue, this.label);

  static OfferTargetTier fromApiValue(String? raw) {
    final normalized = (raw ?? '').trim().toUpperCase();
    for (final value in OfferTargetTier.values) {
      if (value.apiValue == normalized) return value;
    }
    return OfferTargetTier.all;
  }
}

/// Stylist summary embedded in `/offers` responses.
class OfferStylist {
  final String stylistId;
  final String name;
  final String gender;
  final String title;

  const OfferStylist({
    required this.stylistId,
    required this.name,
    required this.gender,
    required this.title,
  });

  factory OfferStylist.fromJson(Map<String, dynamic> json) {
    return OfferStylist(
      stylistId: '${json['stylist_id'] ?? ''}',
      name: '${json['name'] ?? ''}',
      gender: '${json['gender'] ?? ''}',
      title: '${json['title'] ?? ''}',
    );
  }
}

/// Offer returned by `GET /offers` and `GET /offers/:id`.
class Offer {
  final String offerId;
  final String stylistId;
  final String title;
  final String? description;
  final double cashPrice;
  final int pointsCost;
  final DateTime validUntil;
  final OfferTargetTier targetTier;
  final OfferStatus status;
  final OfferStylist? stylist;

  const Offer({
    required this.offerId,
    required this.stylistId,
    required this.title,
    this.description,
    required this.cashPrice,
    required this.pointsCost,
    required this.validUntil,
    this.targetTier = OfferTargetTier.all,
    this.status = OfferStatus.active,
    this.stylist,
  });

  factory Offer.fromJson(Map<String, dynamic> json) {
    final rawStylist = json['stylist'];
    final rawDescription = json['description'];

    DateTime parseDate(dynamic value) {
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    return Offer(
      offerId: '${json['offer_id'] ?? ''}',
      stylistId: '${json['stylist_id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      description: rawDescription is String && rawDescription.trim().isNotEmpty
          ? rawDescription.trim()
          : null,
      cashPrice: _parseDouble(json['cash_price']),
      pointsCost: _parseInt(json['points_cost']),
      validUntil: parseDate(json['valid_until']),
      targetTier: OfferTargetTier.fromApiValue(json['target_tier'] as String?),
      status: OfferStatus.fromApiValue(json['status'] as String?),
      stylist: rawStylist is Map
          ? OfferStylist.fromJson(Map<String, dynamic>.from(rawStylist))
          : null,
    );
  }
}

/// Optional query parameters matching backend `OffersQueryDto`.
class OffersQuery {
  final OfferStatus? status;
  final OfferTargetTier? targetTier;
  final bool? includeExpired;

  const OffersQuery({
    this.status,
    this.targetTier,
    this.includeExpired,
  });

  Map<String, dynamic> toQueryParams() {
    final params = <String, dynamic>{};
    if (status != null) params['status'] = status!.apiValue;
    if (targetTier != null) params['target_tier'] = targetTier!.apiValue;
    if (includeExpired == true) params['include_expired'] = 'true';
    return params;
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is OffersQuery &&
            other.status == status &&
            other.targetTier == targetTier &&
            other.includeExpired == includeExpired);
  }

  @override
  int get hashCode => Object.hash(status, targetTier, includeExpired);
}

enum OffersFailureType {
  notFound,
  validation,
  network,
  invalidResponse,
  unknown,
}

class OffersException implements Exception {
  final OffersFailureType type;
  final String message;

  const OffersException(this.type, this.message);

  @override
  String toString() => 'OffersException($type): $message';
}

double _parseDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim()) ?? 0.0;
  return 0.0;
}

int _parseInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? 0;
  return 0;
}