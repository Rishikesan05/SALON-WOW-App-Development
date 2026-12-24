/// Shared input validators that mirror the backend `RegisterDto` /
/// `ResetPasswordDto` rules so the app can fail fast before calling the API.
abstract class Validators {
  static final RegExp _gmail = RegExp(r'^[^@\s]+@gmail\.com$', caseSensitive: false);
  static final RegExp _anyEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Backend only accepts `@gmail.com` addresses.
  static bool isGmail(String value) => _gmail.hasMatch(value.trim());

  static bool isEmail(String value) => _anyEmail.hasMatch(value.trim());

  /// Converts `77 123 4567`, `077 123 4567`, `+94 77 123 4567` or
  /// `94771234567` to the backend format `+94771234567`.
  /// Returns `null` when the value is not a valid Sri Lankan mobile number.
  static String? normalizeLkPhone(String raw) {
    var digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('94') && digits.length == 11) {
      digits = digits.substring(2);
    } else if (digits.startsWith('0') && digits.length == 10) {
      digits = digits.substring(1);
    }
    if (digits.length != 9) return null;
    return '+94$digits';
  }

  /// Email stays as typed (lower-cased); phone numbers are normalised to +94.
  static String normalizeIdentifier(String raw) {
    final value = raw.trim();
    if (value.contains('@')) return value.toLowerCase();
    return normalizeLkPhone(value) ?? value;
  }

  /// Formats `+94771234567` as `+94 77 123 4567` for display.
  static String formatLkPhone(String e164) {
    if (!RegExp(r'^\+94\d{9}$').hasMatch(e164)) return e164;
    final d = e164.substring(3);
    return '+94 ${d.substring(0, 2)} ${d.substring(2, 5)} ${d.substring(5)}';
  }

  static bool hasMinLength(String password, [int min = 8]) =>
      password.length >= min;

  static bool hasNumberOrSymbol(String password) =>
      RegExp(r'[0-9]|[^A-Za-z0-9\s]').hasMatch(password);

  static bool isStrongPassword(String password) =>
      hasMinLength(password) && hasNumberOrSymbol(password);
}
