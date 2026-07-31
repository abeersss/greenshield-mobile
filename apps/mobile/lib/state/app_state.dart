import "package:flutter/material.dart";
import "../data/models.dart";

/// App-wide mutable state for the offline demo prototype: current language,
/// theme mode, and the selected demo scenario. This is intentionally the
/// ONLY global mutable state in the app — no backend session, no auth
/// token, no persistence — matching "local mock data only" and "do not
/// require Firebase / any paid account" from the prototype brief.
///
/// Nothing here is saved between app launches (no shared_preferences etc.);
/// every relaunch starts from the splash screen with English/light-or-system
/// defaults and the "Everything is safe" scenario. That's a deliberate scope
/// cut for this prototype, called out in the sprint log rather than hidden.
class AppState extends ChangeNotifier {
  Locale _locale;
  ThemeMode _themeMode;
  DemoScenario _scenario;
  bool _onboardingSeen;

  AppState({
    Locale locale = const Locale("en"),
    ThemeMode themeMode = ThemeMode.system,
    DemoScenario scenario = DemoScenario.allSafe,
  })  : _locale = locale,
        _themeMode = themeMode,
        _scenario = scenario,
        _onboardingSeen = false;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  DemoScenario get scenario => _scenario;
  bool get onboardingSeen => _onboardingSeen;

  void setLocale(Locale value) {
    if (_locale == value) return;
    _locale = value;
    notifyListeners();
  }

  void toggleLocale() => setLocale(_locale.languageCode == "ar" ? const Locale("en") : const Locale("ar"));

  void setThemeMode(ThemeMode value) {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
  }

  void setScenario(DemoScenario value) {
    if (_scenario == value) return;
    _scenario = value;
    notifyListeners();
  }

  void markOnboardingSeen() {
    if (_onboardingSeen) return;
    _onboardingSeen = true;
    notifyListeners();
  }
}

/// Makes an [AppState] available to the whole widget tree and rebuilds
/// dependents whenever it changes (locale switch, theme switch, scenario
/// switch) — a small hand-rolled substitute for a state-management package
/// so the prototype has zero non-SDK dependencies for its core plumbing.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState super.notifier, required super.child});

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, "No AppStateScope found in context");
    return scope!.notifier!;
  }
}
