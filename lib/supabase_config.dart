class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static void ensureConfigured() {
    assert(
      isConfigured,
      'Supabase credentials not configured. Set SUPABASE_URL and SUPABASE_ANON_KEY via --dart-define.',
    );
  }
}
