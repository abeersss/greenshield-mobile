import "config/flavor.dart";
import "main.dart" as app;

/// Entrypoint for the `demo` Android product flavor / `flutter run -t
/// lib/main_demo.dart`. Offline mock-data prototype — see
/// docs/product/sprint-log.md Sprint 4. The ONLY flavor allowed to use
/// `Mock*Repository` classes (enforced by `FlavorConfig.usesMockData` and
/// test/flavor_test.dart).
void main() {
  FlavorConfig.setFlavor(Flavor.demo);
  app.bootstrap();
}
