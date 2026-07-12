abstract final class SupabaseConfig {
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const redirectUrl = String.fromEnvironment('SUPABASE_REDIRECT_URL');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
