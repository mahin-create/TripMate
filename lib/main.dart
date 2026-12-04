import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tripmate/app.dart';
import 'package:tripmate/core/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();

  final session = Supabase.instance.client.auth.currentSession;

  debugPrint('ACCESS TOKEN: ${session?.accessToken}');
  debugPrint('USER ID: ${session?.user.id}');

  runApp(const TripMateApp());
}
