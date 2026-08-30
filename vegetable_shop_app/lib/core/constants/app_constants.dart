/// App-wide constant values that don't belong to the design system.
class AppConstants {
  AppConstants._();

  static const String appName = 'Vegetable Shop';
  static const String appTagline = 'Fresh sabzi, fast billing.';

  /// Storage/preference keys.
  static const String prefsRecentPrinters = 'recent_printers';
  static const String prefsLastBillingTab = 'last_billing_tab';
  static const String prefsLanguage = 'language';

  /// Billing.
  static const int billsPerPage = 20;

  /// Sync.
  static const Duration syncInterval = Duration(minutes: 5);
  static const Duration connectivityGrace = Duration(seconds: 8);
  static const int syncMaxAttempts = 5;

  /// Billing number format, e.g. `000123`.
  static const String invoiceNumberFormat = '000000';
}
