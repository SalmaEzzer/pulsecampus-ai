class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://guoesddwifoisympzpnf.supabase.co',
  );

  static const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_RxOaEvbzzLFjXtivWLikrQ_URzzVF_E',
  );

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
