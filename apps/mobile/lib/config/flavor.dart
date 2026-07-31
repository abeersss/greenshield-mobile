/// Build flavor for the real-Android-MVP milestone.
///
/// Three flavors, matching the Android product flavors in
/// android/app/build.gradle (see android-overlay/README.md for how those are
/// applied) and the three `main_*.dart` entrypoints:
///
///   demo        — offline mock data only (Sprint 4 prototype). The ONLY
///                 flavor allowed to construct a `Mock*Repository`.
///   staging     — real device data + real staging analysis-api. Must never
///                 contain simulated scan results (see RepositoryProvider).
///   production  — real device data + real production analysis-api.
///
/// Each `main_<flavor>.dart` entrypoint sets [FlavorConfig.current] before
/// calling `runApp`, so `flutter run -t lib/main_staging.dart` (paired with
/// the matching `--flavor staging` Android Gradle flavor) is enough to get a
/// correctly-wired staging build without also remembering a `--dart-define`.
enum Flavor { demo, staging, production }

class FlavorConfig {
  FlavorConfig._();

  // Compile-time default of "demo" (below) means a plain `flutter run`/
  // `flutter test` with no entrypoint override and no --dart-define still
  // resolves to something explicit rather than crashing — demo is the safe
  // default since it never touches real device data or a real backend.
  static Flavor _current = Flavor.values.byName(
    const String.fromEnvironment("FLAVOR", defaultValue: "demo"),
  );

  static Flavor get current => _current;

  /// Called only from main_staging.dart / main_production.dart / main_demo.dart,
  /// before runApp(). Not exposed as a general-purpose setter to discourage
  /// switching flavors at runtime from inside the app itself.
  static void setFlavor(Flavor flavor) => _current = flavor;

  static bool get isDemo => current == Flavor.demo;
  static bool get isStaging => current == Flavor.staging;
  static bool get isProduction => current == Flavor.production;

  /// The ONLY flag `RepositoryProvider` is allowed to check when deciding
  /// whether to construct a `Mock*Repository`. Staging and production must
  /// both be false here — enforced additionally by a unit test
  /// (test/flavor_test.dart) that fails the build if this ever drifts.
  static bool get usesMockData => isDemo;

  static String get label {
    switch (current) {
      case Flavor.demo:
        return "Demo";
      case Flavor.staging:
        return "Staging";
      case Flavor.production:
        return "Production";
    }
  }
}
