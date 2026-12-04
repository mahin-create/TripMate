import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> initialize() async {
    const supabaseUrl = 'https://xheewjiokgthhdmlette.supabase.co';

    const supabaseKey = 'sb_publishable_ltA9Je9S1-dMjFa0v1wUwA_9E1c28Df';

    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
