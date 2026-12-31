class AppEnv {
  static const String apiBaseUrl = String.fromEnvironment(
    'PIXHUB_API_BASE_URL',
    defaultValue: 'https://www.pixelancesharda.in',
  );

  static const String supabaseUrlOverride = String.fromEnvironment(
    'PIXHUB_SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKeyOverride = String.fromEnvironment(
    'PIXHUB_SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  /// Injected automatically by GitHub Actions:
  /// `--dart-define=PIXHUB_GITHUB_REPO=${{ github.repository }}`
  static const String githubRepo = String.fromEnvironment(
    'PIXHUB_GITHUB_REPO',
    defaultValue: '',
  );
}
