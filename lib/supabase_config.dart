abstract final class SupabaseConfig {
  static const publicRedirectUrl = 'https://kmiyasato.github.io/Kenji-Pocket/';
  static const url = String.fromEnvironment('SUPABASE_URL');
  static const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const redirectUrl = String.fromEnvironment('SUPABASE_REDIRECT_URL');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static String get authRedirectUrl =>
      redirectUrl.isNotEmpty ? redirectUrl : publicRedirectUrl;
}
