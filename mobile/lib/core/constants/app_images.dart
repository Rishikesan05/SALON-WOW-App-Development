/// Bundled luxury Salon WOW visual assets (100% offline-safe, zero broken URLs).
abstract class AppImages {
  static const String logo = 'assets/images/salon_wow_logo.png';
  static const String salonInterior = 'assets/images/salon_interior.jpg';
  static const String aiHairHero = 'assets/images/ai_hair_hero.jpg';
  static const String menHaircut = 'assets/images/service_men_haircut.jpg';
  static const String beardGrooming = 'assets/images/service_beard_grooming.jpg';
  static const String womenStyling = 'assets/images/service_women_styling.jpg';
  static const String spaTreatment = 'assets/images/service_spa_treatment.jpg';
  static const String stylistMale = 'assets/images/stylist_male.jpg';
  static const String stylistFemale = 'assets/images/stylist_female.jpg';

  /// Picks a matching high-resolution photo for a salon service by name/category.
  static String forService({
    required String name,
    String category = '',
  }) {
    final lower = name.toLowerCase();
    final cat = category.toLowerCase();
    if (lower.contains('beard') || lower.contains('shave')) {
      return beardGrooming;
    }
    if (lower.contains('spa') ||
        lower.contains('facial') ||
        lower.contains('massage') ||
        lower.contains('treatment') ||
        lower.contains('keratin') ||
        lower.contains('gloss')) {
      return spaTreatment;
    }
    if (lower.contains('women') ||
        lower.contains('blow') ||
        lower.contains('layer') ||
        lower.contains('color') ||
        lower.contains('colour') ||
        lower.contains('wave') ||
        lower.contains('bridal') ||
        cat == 'women') {
      return womenStyling;
    }
    if (lower.contains('men') ||
        lower.contains('fade') ||
        lower.contains('haircut') ||
        cat == 'men') {
      return menHaircut;
    }
    return spaTreatment;
  }

  /// Picks a matching portrait photo for a stylist by gender or name.
  static String forStylist(String? gender, {String? name}) {
    final g = (gender ?? '').trim().toUpperCase();
    final n = (name ?? '').toLowerCase();
    if (g == 'FEMALE' || n.contains('mrs') || n.contains('nimali')) {
      return stylistFemale;
    }
    return stylistMale;
  }

  /// Picks a matching promotional photo for a salon offer by title.
  static String forOffer(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('groom') ||
        lower.contains('men') ||
        lower.contains('beard')) {
      return beardGrooming;
    }
    if (lower.contains('style') ||
        lower.contains('blow') ||
        lower.contains('cut') ||
        lower.contains('bridal')) {
      return womenStyling;
    }
    return spaTreatment;
  }
}
