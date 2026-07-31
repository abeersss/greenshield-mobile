import "package:flutter/material.dart";
import "../config/flavor.dart";
import "../data/models.dart";
import "../state/app_state.dart";
import "../theme/app_theme.dart";

/// Reads the current [AppState] locale and resolves a [Bi] pair. This is
/// the app's only translation mechanism for prototype content — see
/// lib/data/models.dart's doc comment on [Bi] for why ARB/gen-l10n isn't
/// used for the Sprint 4 screens.
extension BiContext on BuildContext {
  String t(Bi text) => text.of(AppStateScope.of(this).locale.languageCode);
  AppState get appState => AppStateScope.of(this);
}

/// Persistent, non-dismissible banner shown on every screen so no demo
/// result can ever be mistaken for a real finding — requirement from the
/// product owner's prototype brief, exact wording specified in both
/// languages.
///
/// Renders nothing in the `staging`/`production` flavors — showing "Demo
/// Mode – Results are simulated" over a REAL result would be actively
/// misleading, which the real-Android-MVP milestone explicitly forbids.
class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!FlavorConfig.isDemo) return const SizedBox.shrink();
    final brightness = Theme.of(context).brightness;
    final color = StatusColors.caution(brightness);
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.science_outlined, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.t(const Bi(
                "Demo Mode – Results are simulated",
                "الوضع التجريبي – النتائج محاكاة",
              )),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small badge to stamp directly onto individual scan-result cards, in
/// addition to the page-level [DemoBanner] — belt and suspenders so a
/// screenshot of a single card, out of context, still reads as simulated.
class SimulatedTag extends StatelessWidget {
  const SimulatedTag({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final color = StatusColors.caution(brightness);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(6)),
      child: Text(
        context.t(const Bi("SIMULATION", "محاكاة")),
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4),
      ),
    );
  }
}

Color _riskColor(BuildContext context, RiskLevel risk) {
  final brightness = Theme.of(context).brightness;
  switch (risk) {
    case RiskLevel.safe:
    case RiskLevel.lowConcern:
      return StatusColors.safe(brightness);
    case RiskLevel.suspicious:
      return StatusColors.caution(brightness);
    case RiskLevel.high:
    case RiskLevel.confirmedMalicious:
      return StatusColors.danger(brightness);
    case RiskLevel.unableToDetermine:
      return Theme.of(context).colorScheme.outline;
  }
}

IconData _riskIcon(RiskLevel risk) {
  switch (risk) {
    case RiskLevel.safe:
      return Icons.verified_outlined;
    case RiskLevel.lowConcern:
      return Icons.info_outline;
    case RiskLevel.suspicious:
      return Icons.warning_amber_outlined;
    case RiskLevel.high:
    case RiskLevel.confirmedMalicious:
      return Icons.dangerous_outlined;
    case RiskLevel.unableToDetermine:
      return Icons.help_outline;
  }
}

Bi riskLabel(RiskLevel risk) {
  switch (risk) {
    case RiskLevel.safe:
      return const Bi("Safe", "آمن");
    case RiskLevel.lowConcern:
      return const Bi("Low concern", "قلق منخفض");
    case RiskLevel.suspicious:
      return const Bi("Suspicious", "مشبوه");
    case RiskLevel.high:
      return const Bi("High risk", "خطورة مرتفعة");
    case RiskLevel.confirmedMalicious:
      return const Bi("Confirmed malicious", "ضار مؤكد");
    case RiskLevel.unableToDetermine:
      return const Bi("Unable to determine", "تعذّر تحديد النتيجة");
  }
}

Bi confidenceLabel(ConfidenceLevel c) {
  switch (c) {
    case ConfidenceLevel.low:
      return const Bi("Low", "منخفضة");
    case ConfidenceLevel.medium:
      return const Bi("Medium", "متوسطة");
    case ConfidenceLevel.high:
      return const Bi("High", "مرتفعة");
  }
}

class RiskChip extends StatelessWidget {
  final RiskLevel risk;
  const RiskChip({super.key, required this.risk});

  @override
  Widget build(BuildContext context) {
    final color = _riskColor(context, risk);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_riskIcon(risk), size: 15, color: color),
          const SizedBox(width: 5),
          Text(context.t(riskLabel(risk)), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
        ],
      ),
    );
  }
}

class ConfidenceChip extends StatelessWidget {
  final ConfidenceLevel confidence;
  const ConfidenceChip({super.key, required this.confidence});

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(border: Border.all(color: outline), borderRadius: BorderRadius.circular(20)),
      child: Text(
        "${context.t(const Bi("Confidence", "الثقة"))}: ${context.t(confidenceLabel(confidence))}",
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

/// A single elevated block used throughout the prototype for grouped
/// content — evidence lists, breakdown rows, checklist sections, etc.
class SectionCard extends StatelessWidget {
  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SectionCard({super.key, this.title, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null) ...[
              Text(title!, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// Reusable confirmation dialog — returns true only if the user taps the
/// confirm action. Every destructive-looking button in the prototype
/// (delete, merge, uninstall) routes through this rather than acting
/// silently, per requirement 12 ("every button must open a result,
/// explanation, confirmation dialog, or demo screen").
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(cancelLabel)),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error) : null,
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}

Future<void> showInfoDialog(BuildContext context, {required String title, required String body}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: Text(body)),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(context.t(const Bi("Close", "إغلاق")))),
      ],
    ),
  );
}

void showUndoSnackBar(BuildContext context, {required String message, required String undoLabel, required VoidCallback onUndo}) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      action: SnackBarAction(label: undoLabel, onPressed: onUndo),
      duration: const Duration(seconds: 5),
    ),
  );
}

/// Shared app bar actions available from every main-tab screen: language
/// switcher, theme switcher, and the demo scenario selector. Kept as a
/// standalone list-builder so the small sub-screens (which use their own
/// simple AppBar with a back button) can include the same actions too.
List<Widget> gsAppBarActions(BuildContext context) {
  final state = context.appState;
  return [
    IconButton(
      tooltip: context.t(const Bi("Language", "اللغة")),
      icon: const Icon(Icons.language),
      onPressed: () async {
        final chosen = await showModalBottomSheet<Locale>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.check, color: Colors.transparent),
                  title: const Text("English"),
                  onTap: () => Navigator.of(ctx).pop(const Locale("en")),
                ),
                ListTile(
                  leading: const Icon(Icons.check, color: Colors.transparent),
                  title: const Text("العربية"),
                  onTap: () => Navigator.of(ctx).pop(const Locale("ar")),
                ),
              ],
            ),
          ),
        );
        if (chosen != null) state.setLocale(chosen);
      },
    ),
    IconButton(
      tooltip: context.t(const Bi("Theme", "المظهر")),
      icon: Icon(state.themeMode == ThemeMode.dark
          ? Icons.dark_mode
          : state.themeMode == ThemeMode.light
              ? Icons.light_mode
              : Icons.brightness_auto),
      onPressed: () async {
        final chosen = await showModalBottomSheet<ThemeMode>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(leading: const Icon(Icons.light_mode), title: Text(context.t(const Bi("Light", "فاتح"))), onTap: () => Navigator.of(ctx).pop(ThemeMode.light)),
                ListTile(leading: const Icon(Icons.dark_mode), title: Text(context.t(const Bi("Dark", "داكن"))), onTap: () => Navigator.of(ctx).pop(ThemeMode.dark)),
                ListTile(leading: const Icon(Icons.brightness_auto), title: Text(context.t(const Bi("System", "النظام"))), onTap: () => Navigator.of(ctx).pop(ThemeMode.system)),
              ],
            ),
          ),
        );
        if (chosen != null) state.setThemeMode(chosen);
      },
    ),
    IconButton(
      tooltip: context.t(const Bi("Demo scenario", "سيناريو تجريبي")),
      icon: const Icon(Icons.science_outlined),
      onPressed: () => Navigator.of(context).pushNamed("/demo-scenarios"),
    ),
  ];
}

/// Shared scaffold for the six primary tabs — one AppBar/DemoBanner/bottom
/// navigation instance reused across Home, Clean, Protect, WhatsApp
/// Security, Report, and Profile so switching tabs never re-triggers the
/// splash/onboarding flow.
class GsRootScaffold extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final Widget body;
  final String title;

  const GsRootScaffold({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.body,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: Image.asset("assets/branding/greenshield_logo.png", semanticLabel: "GreenShield logo"),
        ),
        title: Text(title),
        actions: gsAppBarActions(context),
      ),
      body: Column(
        children: [
          const DemoBanner(),
          Expanded(child: body),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onTabSelected,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.shield_outlined), selectedIcon: const Icon(Icons.shield), label: context.t(const Bi("Home", "الرئيسية"))),
          NavigationDestination(icon: const Icon(Icons.cleaning_services_outlined), selectedIcon: const Icon(Icons.cleaning_services), label: context.t(const Bi("Clean", "تنظيف"))),
          NavigationDestination(icon: const Icon(Icons.security_outlined), selectedIcon: const Icon(Icons.security), label: context.t(const Bi("Protect", "حماية"))),
          NavigationDestination(icon: const Icon(Icons.chat_outlined), selectedIcon: const Icon(Icons.chat), label: context.t(const Bi("WhatsApp", "واتساب"))),
          NavigationDestination(icon: const Icon(Icons.flag_outlined), selectedIcon: const Icon(Icons.flag), label: context.t(const Bi("Report", "بلاغ"))),
          NavigationDestination(icon: const Icon(Icons.person_outline), selectedIcon: const Icon(Icons.person), label: context.t(const Bi("Profile", "الملف الشخصي"))),
        ],
      ),
    );
  }
}

/// Scaffold for every screen pushed on top of the six tabs (sub-screens,
/// scan results, settings pages) — simple back button + title, still shows
/// the demo banner so it's never possible to navigate away from that
/// reminder.
class GsSubScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomBar;

  const GsSubScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.bottomBar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: Column(
        children: [
          const DemoBanner(),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar,
    );
  }
}

class LoadingList extends StatelessWidget {
  const LoadingList({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()));
}

/// Shown by a Real* repository's caller when the repository throws
/// [PermissionDeniedException], [LimitedAccessException],
/// [NativeFeatureUnavailableException], or a plain network/platform error —
/// so "handle permission denial and limited access" (real-Android-MVP
/// Definition of Real, #4) is an actual visible state, not a silent crash.
class RepositoryErrorState extends StatelessWidget {
  final Bi title;
  final Bi body;
  final Bi? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onRetry;
  const RepositoryErrorState({
    super.key,
    required this.title,
    required this.body,
    required this.onRetry,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.info_outline, size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(context.t(title), style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(context.t(body), style: Theme.of(context).textTheme.bodyMedium, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                if (actionLabel != null && onAction != null)
                  FilledButton(onPressed: onAction, child: Text(context.t(actionLabel!))),
                OutlinedButton(
                  onPressed: onRetry,
                  child: Text(context.t(const Bi("Try again", "حاول مرة أخرى"))),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
