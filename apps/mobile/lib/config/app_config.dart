/// Build-time app configuration. This is the ONLY place a domain or base
/// URL may appear in the mobile app's source — see
/// docs/product/domain-and-service-map.md. Everything else (privacy policy,
/// terms, support, status page URLs) is fetched at runtime from the API
/// Gateway's `GET /config/app-links` (see services/api-gateway's
/// AppLinksService) once the screens that need them are built — never
/// hardcoded here either.
///
/// `apiBaseUrl` cannot come from that endpoint, for the obvious reason: the
/// app needs to know where to send its very first request. It is supplied
/// at build time via `--dart-define`, one value per environment:
///
///   flutter run   --dart-define=API_BASE_URL=http://localhost:8080
///   flutter build --dart-define=API_BASE_URL=https://api-staging.greenshield.cyberabeer.com
///   flutter build --dart-define=API_BASE_URL=https://api.greenshield.cyberabeer.com
///
/// No default is baked in beyond an empty string, deliberately — a build
/// that forgets to pass `--dart-define` should fail loudly (see
/// [AppConfig.assertConfigured]) rather than silently pointing at a guessed
/// or hardcoded URL.
class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment("API_BASE_URL", defaultValue: "");

  /// Base URL for the real-Android-MVP analysis-api (services/analysis-api —
  /// a separate Python/FastAPI service, NOT routed through the NestJS API
  /// Gateway in this MVP slice; see services/analysis-api/README.md for why).
  /// Same "no hardcoded default, fail loudly" rule as [apiBaseUrl] — a
  /// staging/production build that forgets to pass this must refuse to
  /// silently fall back to localhost, per the real-MVP requirement that "no
  /// localhost endpoint may remain in staging builds".
  static const String analysisApiBaseUrl = String.fromEnvironment("ANALYSIS_API_BASE_URL", defaultValue: "");

  /// Call during app startup (e.g. before the first network call is made).
  /// Throws with a clear message rather than letting the app silently fail
  /// every request or fall back to a hardcoded host.
  static void assertConfigured() {
    if (apiBaseUrl.isEmpty) {
      throw StateError(
        "API_BASE_URL was not set at build time. Pass it via "
        "--dart-define=API_BASE_URL=<url> — see docs/product/domain-and-service-map.md "
        "for the value to use per environment. Refusing to guess a default.",
      );
    }
  }

  /// Called from staging/production entrypoints only — the demo flavor never
  /// calls a real backend, so it never needs this asserted.
  static void assertAnalysisApiConfigured() {
    if (analysisApiBaseUrl.isEmpty) {
      throw StateError(
        "ANALYSIS_API_BASE_URL was not set at build time for a non-demo flavor. "
        "Pass it via --dart-define=ANALYSIS_API_BASE_URL=<url>. Refusing to fall "
        "back to localhost or any hardcoded host in a staging/production build.",
      );
    }
    if (analysisApiBaseUrl.contains("localhost") || analysisApiBaseUrl.contains("127.0.0.1")) {
      throw StateError(
        "ANALYSIS_API_BASE_URL resolves to localhost/127.0.0.1, which is not allowed "
        "in a staging/production build. Pass the real deployed staging/production URL.",
      );
    }
  }
}
