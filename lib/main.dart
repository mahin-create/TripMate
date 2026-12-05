import 'package:flutter/material.dart';
import 'package:tripmate/app.dart';
import 'package:tripmate/core/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseConfig.initialize();

  runApp(const TripMateApp());
}
