import 'package:flutter_test/flutter_test.dart';
import 'package:salon_wow/features/offers/data/offer_models.dart';

void main() {
  group('OfferStatus', () {
    test('apiValue and label mapping', () {
      expect(OfferStatus.active.apiValue, 'ACTIVE');
      expect(OfferStatus.expired.apiValue, 'EXPIRED');
      expect(OfferStatus.active.label, 'Active');
      expect(OfferStatus.expired.label, 'Deactivated');
    });

    test('fromApiValue is case-insensitive and defaults to active', () {
      expect(OfferStatus.fromApiValue('expired'), OfferStatus.expired);
      expect(OfferStatus.fromApiValue(' ACTIVE '), OfferStatus.active);
      expect(OfferStatus.fromApiValue('nope'), OfferStatus.active);
      expect(OfferStatus.fromApiValue(null), OfferStatus.active);
    });
  });

  group('OfferTargetTier', () {
    test('apiValue and label mapping', () {
      expect(OfferTargetTier.all.apiValue, 'ALL');
      expect(OfferTargetTier.silver.apiValue, 'SILVER');
      expect(OfferTargetTier.gold.apiValue, 'GOLD');
      expect(OfferTargetTier.platinum.apiValue, 'PLATINUM');
      expect(OfferTargetTier.all.label, 'All Customers');
      expect(OfferTargetTier.silver.label, 'Silver Member');
      expect(OfferTargetTier.gold.label, 'Gold Member');
      expect(OfferTargetTier.platinum.label, 'Platinum VIP');
    });

    test('fromApiValue handles case and defaults to all', () {
      expect(OfferTargetTier.fromApiValue('gold'), OfferTargetTier.gold);
      expect(
        OfferTargetTier.fromApiValue(' PLATINUM '),
        OfferTargetTier.platinum,
      );
      expect(OfferTargetTier.fromApiValue('unknown'), OfferTargetTier.all);
      expect(OfferTargetTier.fromApiValue(null), OfferTargetTier.all);
    });
  });

  group('OfferStylist', () {
    test('fromJson parses stylist payload', () {
      final stylist = OfferStylist.fromJson({
        'stylist_id': 'st-1',
        'name': 'Elena Vance',
        'gender': 'FEMALE',
        'title': 'Master Stylist',
      });

      expect(stylist.stylistId, 'st-1');
      expect(stylist.name, 'Elena Vance');
      expect(stylist.gender, 'FEMALE');
      expect(stylist.title, 'Master Stylist');
    });

    test('fromJson defaults when fields are missing', () {
      final stylist = OfferStylist.fromJson(const {});
      expect(stylist.stylistId, '');
      expect(stylist.name, '');
      expect(stylist.gender, '');
      expect(stylist.title, '');
    });
  });

  group('Offer', () {
    test('fromJson parses full payload', () {
      final offer = Offer.fromJson({
        'offer_id': 'offer-1',
        'stylist_id': 'st-1',
        'title': 'Midweek Scalp & Style',
        'description': '  Organic detox ritual & blowout.  ',
        'cash_price': '4675.50',
        'points_cost': 500,
        'valid_until': '2027-10-15',
        'target_tier': 'SILVER',
        'status': 'ACTIVE',
        'stylist': {
          'stylist_id': 'st-1',
          'name': 'Elena Vance',
          'gender': 'FEMALE',
          'title': 'Master Stylist',
        },
      });

      expect(offer.offerId, 'offer-1');
      expect(offer.stylistId, 'st-1');
      expect(offer.title, 'Midweek Scalp & Style');
      expect(offer.description, 'Organic detox ritual & blowout.');
      expect(offer.cashPrice, 4675.50);
      expect(offer.pointsCost, 500);
      expect(offer.targetTier, OfferTargetTier.silver);
      expect(offer.status, OfferStatus.active);
      expect(offer.stylist?.name, 'Elena Vance');
      expect(offer.validUntil.year, 2027);
    });

    test('fromJson handles missing optional fields', () {
      final offer = Offer.fromJson({
        'offer_id': 'offer-2',
        'stylist_id': 'st-2',
        'title': 'New Guest Welcome',
        'cash_price': 0,
        'points_cost': 0,
        'valid_until': '2027-12-31',
        'target_tier': 'ALL',
        'status': 'EXPIRED',
      });

      expect(offer.description, isNull);
      expect(offer.stylist, isNull);
      expect(offer.status, OfferStatus.expired);
      expect(offer.cashPrice, 0);
    });

    test('fromJson treats blank description as null', () {
      final offer = Offer.fromJson({
        'offer_id': 'offer-3',
        'stylist_id': 'st-1',
        'title': 'Combo Bundle',
        'description': '   ',
        'cash_price': 5500,
        'points_cost': 600,
        'valid_until': '2027-09-30',
      });

      expect(offer.description, isNull);
    });
  });

  group('OffersQuery', () {
    test('toQueryParams omits null fields', () {
      const query = OffersQuery();
      expect(query.toQueryParams(), isEmpty);
    });

    test('toQueryParams emits all provided filters', () {
      const query = OffersQuery(
        status: OfferStatus.active,
        targetTier: OfferTargetTier.gold,
        includeExpired: true,
      );

      expect(query.toQueryParams(), {
        'status': 'ACTIVE',
        'target_tier': 'GOLD',
        'include_expired': 'true',
      });
    });

    test('equality and hashCode are value-based', () {
      const a = OffersQuery(
        status: OfferStatus.active,
        targetTier: OfferTargetTier.gold,
      );
      const b = OffersQuery(
        status: OfferStatus.active,
        targetTier: OfferTargetTier.gold,
      );
      const c = OffersQuery(
        status: OfferStatus.expired,
        targetTier: OfferTargetTier.gold,
      );

      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a, isNot(c));
    });
  });
}