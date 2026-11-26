import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_2/core/db/app_database.dart';

/// The live Supabase client (initialized in main()).
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

/// Resolved SharedPreferences. Overridden in main() with a ready instance so
/// theme and other settings can be read synchronously at first frame.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Local SQLite cache (singleton wrapper).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase.instance;
});
