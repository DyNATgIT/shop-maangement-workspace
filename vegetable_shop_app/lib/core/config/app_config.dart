/// Build-time configuration.
///
/// Values can be injected at build time with `--dart-define`, e.g.
/// ```
/// flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// ```
class AppConfig {
  AppConfig._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://bthabwdutxntytevsled.supabase.co');

  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  /// Whether cloud sync is configured at build time.
  static bool get syncConfigured => supabaseAnonKey.isNotEmpty;
}
