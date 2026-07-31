import "config/flavor.dart";
import "main.dart" as app;

/// Entrypoint for the `production` Android product flavor. Real device data
/// + the real production analysis-api. Not used for any release until
/// staging has passed the physical-device validation and security review in
/// docs/product/sprint-log.md's execution-order Sprint 4/5.
void main() {
  FlavorConfig.setFlavor(Flavor.production);
  app.bootstrap();
}
