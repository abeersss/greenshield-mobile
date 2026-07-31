import "config/flavor.dart";
import "main.dart" as app;

/// Entrypoint for the `staging` Android product flavor / `flutter run -t
/// lib/main_staging.dart --flavor staging`. Real device data + the real
/// staging analysis-api (see services/analysis-api and
/// lib/config/app_config.dart for API_BASE_URL). Must never construct a
/// Mock*Repository — see RepositoryProvider in lib/data/repositories.dart
/// and the enforcing test in test/flavor_test.dart.
void main() {
  FlavorConfig.setFlavor(Flavor.staging);
  app.bootstrap();
}
