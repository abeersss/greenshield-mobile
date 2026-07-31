import "package:flutter_test/flutter_test.dart";
import "package:greenshield_mobile/config/flavor.dart";

void main() {
  // This test exists specifically so a future edit that accidentally makes
  // usesMockData return true for staging/production fails CI immediately,
  // rather than shipping a staging build with simulated results — the exact
  // failure mode the real-Android-MVP milestone explicitly forbids.
  test("only the demo flavor uses mock data", () {
    FlavorConfig.setFlavor(Flavor.demo);
    expect(FlavorConfig.usesMockData, isTrue);

    FlavorConfig.setFlavor(Flavor.staging);
    expect(FlavorConfig.usesMockData, isFalse);

    FlavorConfig.setFlavor(Flavor.production);
    expect(FlavorConfig.usesMockData, isFalse);

    // Restore default so later tests in the same process aren't affected by
    // this test's ordering.
    FlavorConfig.setFlavor(Flavor.demo);
  });

  test("flavor label is human-readable for each flavor", () {
    FlavorConfig.setFlavor(Flavor.demo);
    expect(FlavorConfig.label, "Demo");
    FlavorConfig.setFlavor(Flavor.staging);
    expect(FlavorConfig.label, "Staging");
    FlavorConfig.setFlavor(Flavor.production);
    expect(FlavorConfig.label, "Production");
    FlavorConfig.setFlavor(Flavor.demo);
  });
}
