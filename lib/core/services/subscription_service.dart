import 'package:shared_preferences/shared_preferences.dart';

/// ---------------------------------------------------------------------------
/// How it works:
///   1. User pays via PayPal (your PayPal.me link)
///   2. You generate a code using LicenseCodeGenerator.generate(email)
///      and email it to them
///   3. User enters email + code in the app → Pro unlocked permanently
///   4. No store, no server, no API key required
/// ---------------------------------------------------------------------------

class LicenseConstants {
  /// Your PayPal.me links — update to your actual PayPal username
  static const String paypalMonthlyUrl = 'https://paypal.me/YourName/3.99';
  static const String paypalYearlyUrl  = 'https://paypal.me/YourName/29.99';

  static const String _proKey  = 'is_pro_user';
  static const String _codeKey = 'license_code';

  /// Secret salt — CHANGE THIS to your own random string, keep it private
  static const String _salt = 'mcd_clarity_2024_xK9#pL2';
}

/// Offline license code generator & validator.
/// Codes are a deterministic hash of (email + salt) so no server is needed.
///
/// To generate a code for a paying customer, run on your own machine:
///   print(LicenseCodeGenerator.generate('customer@email.com'));
/// Then email them the code.
class LicenseCodeGenerator {
  static String generate(String email) {
    final input = '${email.toLowerCase().trim()}${LicenseConstants._salt}';
    int hash = 5381;
    for (final char in input.codeUnits) {
      hash = ((hash << 5) + hash) + char;
      hash = hash & 0xFFFFFFFF;
    }
    final hex = hash.toRadixString(16).toUpperCase().padLeft(8, '0');
    return '${hex.substring(0, 4)}-${hex.substring(4, 8)}-MCD1';
  }

  static bool validate(String email, String code) {
    return generate(email) == code.trim().toUpperCase();
  }
}

// ─── Result type ─────────────────────────────────────────────────────────────

class LicenseResult {
  final bool success;
  final String? errorMessage;
  const LicenseResult._({required this.success, this.errorMessage});
  factory LicenseResult.success() => const LicenseResult._(success: true);
  factory LicenseResult.error(String msg) =>
      LicenseResult._(success: false, errorMessage: msg);
}

// ─── Service ─────────────────────────────────────────────────────────────────

class SubscriptionService {
  SubscriptionService._();
  static final SubscriptionService instance = SubscriptionService._();

  bool _isPro = false;
  void Function(bool isPro)? onProStatusChanged;

  Future<void> initialize() async {
    _isPro = await _loadCached();
  }

  bool get isPro => _isPro;
  Future<bool> isProUser() async => _isPro;

  /// Validate email + code and unlock Pro permanently on this device
  Future<LicenseResult> activateLicense(String email, String code) async {
    if (email.trim().isEmpty) {
      return LicenseResult.error('Please enter your email address.');
    }
    if (code.trim().isEmpty) {
      return LicenseResult.error('Please enter your license code.');
    }
    if (!LicenseCodeGenerator.validate(email, code)) {
      return LicenseResult.error(
          'Invalid code. Make sure you use the same email as your PayPal payment.');
    }
    await _setPro(true, code);
    return LicenseResult.success();
  }

  /// DEV ONLY — instantly unlock Pro without payment.
  /// Set kDevBypassEnabled = false and remove this before publishing.
  Future<void> devUnlock() async {
    await _setPro(true, 'DEV-BYPASS');
  }

  /// DEV ONLY — revert back to free user to test locked state.
  Future<void> devLock() async {
    _isPro = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(LicenseConstants._proKey, false);
    await prefs.remove(LicenseConstants._codeKey);
    onProStatusChanged?.call(false);
  }

  /// Re-check saved license (e.g. after reinstall if user backed up app data)
  Future<bool> restoreLicense() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(LicenseConstants._codeKey);
    if (saved != null && saved.isNotEmpty) {
      _isPro = true;
      onProStatusChanged?.call(true);
      return true;
    }
    return false;
  }

  Future<void> _setPro(bool isPro, [String? code]) async {
    _isPro = isPro;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(LicenseConstants._proKey, isPro);
    if (code != null) await prefs.setString(LicenseConstants._codeKey, code);
    onProStatusChanged?.call(isPro);
  }

  Future<bool> _loadCached() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(LicenseConstants._proKey) ?? false;
  }
}