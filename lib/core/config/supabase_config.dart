class SupabaseConfig {
  // Project URL from Supabase > Settings > API > Project URL
  static const String url = 'https://hllzmwzmphsllkbobdfn.supabase.co';

  // New publishable key (client-safe).
  static const String publishableKey =
      'sb_publishable_ybtm1dehZhosMUtxuOst7w_0Fsq7ST4';

  // Legacy anon JWT key — required by supabase_flutter initialize().
  static const String legacyAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhsbHptd3ptcGhzbGxrYm9iZGZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEyNDkyOTIsImV4cCI6MjA5NjgyNTI5Mn0.uagwmVs4a4aaWQmEe5Rhentl6m7MNUjSZ7KLaObC01M';

  // supabase_flutter expects the legacy anon JWT, not sb_publishable_ key.
  static String get clientKey => legacyAnonKey;

  // Deep link used in reset-password email. Must also be added in Supabase Auth URLs.
  static const String passwordResetRedirectUrl =
      'com.pergedomine.paytrack://reset-password';
}
