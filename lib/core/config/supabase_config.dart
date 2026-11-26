/// Supabase connection settings.
///
/// Two ways to provide these values:
///  1. Quick/local: edit the defaultValue strings below with your Project URL
///     and publishable key from Supabase dashboard → Project Settings → API.
///  2. Safer: pass them at run/build time:
///     flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///                 --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
///
/// The publishable key is safe to ship in a client app — Row-Level Security
/// (see supabase_schema.sql) is what actually protects the data. Never put the
/// secret key here.
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://mqmqrepexrnyidcthbyf.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_WVLMXUdkKecxsyW8JrKJAg_QX40ksqP',
  );

  static bool get isConfigured =>
      url != 'YOUR_SUPABASE_URL' && publishableKey.isNotEmpty;
}
