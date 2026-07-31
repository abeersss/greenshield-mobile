import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:flutter_web_plugins/url_strategy.dart";

import "config/app_config.dart";
import "config/flavor.dart";
import "data/models.dart";
import "state/app_state.dart";
import "theme/app_theme.dart";
import "widgets/common_widgets.dart";

import "screens/splash_screen.dart";
import "screens/language_select_screen.dart";
import "screens/onboarding_screen.dart";
import "screens/permissions_screen.dart";
import "screens/root_shell.dart";
import "screens/photo_groups_screen.dart";
import "screens/duplicate_contacts_screen.dart";
import "screens/unused_apps_screen.dart";
import "screens/url_scanner_screen.dart";
import "screens/qr_scanner_screen.dart";
import "screens/sms_analyzer_screen.dart";
import "screens/email_analyzer_screen.dart";
import "screens/shared_file_scan_screen.dart";
import "screens/linked_devices_screen.dart";
import "screens/whatsapp_checklist_screen.dart";
import "screens/report_screen.dart";
import "screens/safety_score_screen.dart";
import "screens/notifications_screen.dart";
import "screens/privacy_dashboard_screen.dart";
import "screens/help_support_screen.dart";
import "screens/account_deletion_screen.dart";
import "screens/demo_scenario_screen.dart";

void main() {
  // Back-compat / default entrypoint — resolves to the demo flavor unless a
  // --dart-define=FLAVOR=... was already passed. Real device/staging/CI runs
  // should target main_staging.dart or main_production.dart instead (see
  // those files and lib/config/flavor.dart), each of which calls
  // [bootstrap] after setting the flavor explicitly.
  bootstrap();
}

/// Shared startup path for every flavor entrypoint (main_demo.dart,
/// main_staging.dart, main_production.dart). Call [FlavorConfig.setFlavor]
/// BEFORE calling this, if overriding the --dart-define default.
void bootstrap() {
  // Fail loudly, before a single screen renders, if a non-demo flavor forgot
  // to pass a real backend URL — never silently fall back to localhost or
  // mock data in staging/production.
  if (!FlavorConfig.usesMockData) {
    AppConfig.assertAnalysisApiConfigured();
  }
  // Gives Flutter Web clean, bookmarkable paths (e.g. /clean/duplicate-photos
  // instead of /#/clean/duplicate-photos) — used to screenshot every screen
  // by URL. Safe to call unconditionally: it's a no-op on non-web targets.
  usePathUrlStrategy();
  runApp(const GreenShieldApp());
}

/// `initialRoute` defaults to the splash screen for real usage; tests pass a
/// different route to skip straight past the onboarding flow. Which
/// repositories get constructed (Mock* vs Real*) is decided entirely by
/// [FlavorConfig.usesMockData] inside `RepositoryProvider` — this widget
/// itself has no flavor-specific branching.
class GreenShieldApp extends StatefulWidget {
  final String initialRoute;
  final Locale initialLocale;
  const GreenShieldApp({super.key, this.initialRoute = "/splash", this.initialLocale = const Locale("en")});

  @override
  State<GreenShieldApp> createState() => _GreenShieldAppState();
}

class _GreenShieldAppState extends State<GreenShieldApp> {
  late final AppState _appState = AppState(locale: widget.initialLocale);

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: "GreenShield",
            debugShowCheckedModeBanner: false,
            locale: _appState.locale,
            supportedLocales: const [Locale("en"), Locale("ar")],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _appState.themeMode,
            initialRoute: widget.initialRoute,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    Widget page;
    switch (settings.name) {
      case "/splash":
        page = const SplashScreen();
        break;
      case "/language-select":
        page = const LanguageSelectScreen();
        break;
      case "/onboarding":
        page = const OnboardingScreen();
        break;
      case "/permissions":
        page = const PermissionsScreen();
        break;
      case "/home":
        page = const RootShell();
        break;
      case "/demo-scenarios":
        page = const DemoScenarioScreen();
        break;
      case "/clean/duplicate-photos":
        page = const PhotoGroupsScreen(similar: false);
        break;
      case "/clean/similar-photos":
        page = const PhotoGroupsScreen(similar: true);
        break;
      case "/clean/duplicate-contacts":
        page = const DuplicateContactsScreen();
        break;
      case "/clean/unused-apps":
        page = const UnusedAppsScreen();
        break;
      case "/protect/url-scanner":
        page = const UrlScannerScreen();
        break;
      case "/protect/qr-scanner":
        page = const QrScannerScreen();
        break;
      case "/protect/sms-analyzer":
        page = const SmsAnalyzerScreen();
        break;
      case "/protect/email-analyzer":
        page = const EmailAnalyzerScreen();
        break;
      case "/protect/shared-file-scan":
        page = const SharedFileScanScreen();
        break;
      case "/whatsapp/linked-devices":
        page = const LinkedDevicesScreen();
        break;
      case "/whatsapp/checklist":
        page = const WhatsAppChecklistScreen();
        break;
      case "/report":
        final finding = settings.arguments as ScanFinding?;
        page = _ReportRoutePage(finding: finding);
        break;
      case "/safety-score":
        page = const SafetyScoreScreen();
        break;
      case "/notifications":
        page = const NotificationsScreen();
        break;
      case "/privacy-dashboard":
        page = const PrivacyDashboardScreen();
        break;
      case "/help":
        page = const HelpSupportScreen();
        break;
      case "/account-deletion":
        page = const AccountDeletionScreen();
        break;
      default:
        page = const RootShell();
    }
    return MaterialPageRoute<void>(builder: (_) => page, settings: settings);
  }
}

/// Wraps [ReportForm] in its own [GsSubScaffold] for the standalone
/// "Report this" push from a scan result — separate from the bare
/// [ReportForm] used inside the Report tab (see report_screen.dart).
class _ReportRoutePage extends StatelessWidget {
  final ScanFinding? finding;
  const _ReportRoutePage({required this.finding});

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Report suspicious content", "الإبلاغ عن محتوى مشبوه")),
      body: ReportForm(prefillFinding: finding),
    );
  }
}
