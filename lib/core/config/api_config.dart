/// Central API configuration for FinishX mobile client.
///
/// Override at build time with:
/// `flutter build apk --release --dart-define=FINISHX_API_URL=https://your-api.onrender.com/api/v1 --dart-define=GOOGLE_WEB_CLIENT_ID=...`
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'FINISHX_API_URL',
    defaultValue: 'https://finishx-api.onrender.com/api/v1',
  );

  /// Optional Google OAuth 2.0 Web Client ID (used as `serverClientId` so
  /// Android returns a backend-verifiable `idToken`).
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration requestTimeout = Duration(seconds: 20);
}
