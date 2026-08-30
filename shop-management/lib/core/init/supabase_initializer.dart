import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseInitializer {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://bthabwdutxntytevsled.supabase.co',
      anonKey: 'YOUR_SUPABASE_ANON_KEY_HERE',
    );
  }
}
