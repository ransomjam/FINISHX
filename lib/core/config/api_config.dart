/// Central API configuration for FinishX mobile client.
///
/// Override at build time with:
/// `flutter build apk --release --dart-define=FINISHX_API_URL=https://your-api.onrender.com/api/v1`
abstract final class ApiConfig {
  static const String baseUrl = String.fromEnvironment(
    'FINISHX_API_URL',
    defaultValue: 'https://finishx-api.onrender.com/api/v1',
  );

  static const Duration connectTimeout = Duration(seconds: 12);
  static const Duration requestTimeout = Duration(seconds: 20);
}
