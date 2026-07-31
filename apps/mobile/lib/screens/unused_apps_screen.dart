import "package:flutter/material.dart";
import "../config/flavor.dart";
import "../data/models.dart";
import "../data/real_clean_repository.dart";
import "../data/repositories.dart";
import "../data/repository_exceptions.dart";
import "../widgets/common_widgets.dart";

int _daysFromLabel(String label) {
  final match = RegExp(r"(\d+)").firstMatch(label);
  return match != null ? int.parse(match.group(1)!) : 0;
}

class UnusedAppsScreen extends StatefulWidget {
  const UnusedAppsScreen({super.key});

  @override
  State<UnusedAppsScreen> createState() => _UnusedAppsScreenState();
}

class _UnusedAppsScreenState extends State<UnusedAppsScreen> {
  List<UnusedApp>? _apps;
  Object? _error;
  int _minInactivityDays = 60;

  static const _periods = [7, 30, 60, 90, 180];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_apps == null && _error == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      // Real* implementations query Android's UsageStatsManager for exactly
      // this window; Mock* ignores the parameter (same fixed demo dataset
      // regardless), so this call is uniform across flavors.
      final apps = await RepositoryProvider.clean.getUnusedApps(
        context.appState.scenario,
        inactivityDays: _minInactivityDays,
      );
      if (!mounted) return;
      setState(() => _apps = apps);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Future<void> _openUsageAccessSettings() async {
    if (RepositoryProvider.clean is RealCleanRepository) {
      await (RepositoryProvider.clean as RealCleanRepository).openUsageAccessSettings();
    }
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = (_apps ?? []).where((a) => _daysFromLabel(a.lastUsedLabel) >= _minInactivityDays).toList();
    return GsSubScaffold(
      title: context.t(const Bi("Unused applications", "تطبيقات غير مستخدمة")),
      body: _error != null
          ? _errorState(_error!)
          : _apps == null
          ? const LoadingList()
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Text(context.t(const Bi("Show apps unused for at least:", "عرض التطبيقات غير المستخدمة منذ:"))),
                      const SizedBox(width: 8),
                      DropdownButton<int>(
                        value: _minInactivityDays,
                        items: _periods
                            .map((d) => DropdownMenuItem(value: d, child: Text(context.t(Bi("$d days", "$d يومًا")))))
                            .toList(),
                        onChanged: (v) {
                          setState(() {
                            _minInactivityDays = v ?? _minInactivityDays;
                            _apps = null;
                          });
                          _load();
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? Center(child: Text(context.t(const Bi("No apps match this inactivity period", "لا توجد تطبيقات تطابق فترة عدم الاستخدام هذه"))))
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          children: [for (final app in filtered) _AppCard(app: app, onUninstalled: () => setState(() => _apps!.remove(app)))],
                        ),
                ),
              ],
            ),
    );
  }

  Widget _errorState(Object error) {
    if (error is PermissionDeniedException) {
      return RepositoryErrorState(
        title: const Bi("Usage Access needed", "الوصول إلى بيانات الاستخدام مطلوب"),
        body: const Bi(
          "Usage Access is a special Android setting (not a normal permission prompt) that lets GreenShield see which apps you use. Enable it to see unused-app suggestions.",
          "الوصول إلى بيانات الاستخدام إعداد خاص في أندرويد (وليس إذنًا عاديًا) يتيح لتطبيق GreenShield معرفة التطبيقات التي تستخدمها. فعّله لعرض اقتراحات التطبيقات غير المستخدمة.",
        ),
        actionLabel: const Bi("Open Settings", "فتح الإعدادات"),
        onAction: _openUsageAccessSettings,
        onRetry: _load,
      );
    }
    if (error is NativeFeatureUnavailableException) {
      return RepositoryErrorState(
        title: const Bi("Not available on this build", "غير متاح في هذا الإصدار"),
        body: Bi(error.detail, error.detail),
        onRetry: _load,
      );
    }
    return RepositoryErrorState(
      title: const Bi("Couldn't load app usage", "تعذّر تحميل بيانات استخدام التطبيقات"),
      body: const Bi(
        "Something went wrong while reading usage statistics. Please try again.",
        "حدث خطأ أثناء قراءة إحصاءات الاستخدام. يرجى المحاولة مرة أخرى.",
      ),
      onRetry: _load,
    );
  }
}

class _AppCard extends StatelessWidget {
  final UnusedApp app;
  final VoidCallback onUninstalled;
  const _AppCard({required this.app, required this.onUninstalled});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.name, style: Theme.of(context).textTheme.titleSmall),
                    Text(
                      context.t(Bi("Last used ${app.lastUsedLabel} · ${app.storageLabel}", "آخر استخدام قبل ${app.lastUsedLabel} · ${app.storageLabel}")),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              RiskChip(risk: app.permissionRisk),
            ],
          ),
          if (app.riskyPermissions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final perm in app.riskyPermissions) Chip(label: Text(context.t(perm)), visualDensity: VisualDensity.compact)],
            ),
          ],
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => showInfoDialog(
                    context,
                    title: app.name,
                    body: context.t(_recommendation(app.permissionRisk)),
                  ),
                  child: Text(context.t(const Bi("Why flagged?", "لماذا تم رصده؟"))),
                ),
                TextButton(
                  onPressed: () async {
                    final isReal = !FlavorConfig.isDemo;
                    final confirmed = await showConfirmDialog(
                      context,
                      title: context.t(Bi("Uninstall ${app.name}?", "إزالة تثبيت ${app.name}؟")),
                      body: isReal
                          ? context.t(const Bi(
                              "This opens Android's own uninstall screen for this app. GreenShield never uninstalls anything silently.",
                              "سيؤدي هذا إلى فتح شاشة إزالة التثبيت الخاصة بنظام أندرويد لهذا التطبيق. لا يقوم GreenShield بإزالة أي شيء تلقائيًا أو بصمت.",
                            ))
                          : context.t(const Bi(
                              "This is a simulated uninstall — no app is actually removed from this device.",
                              "هذه عملية إزالة تثبيت محاكاة — لا يتم إزالة أي تطبيق فعليًا من هذا الجهاز.",
                            )),
                      confirmLabel: context.t(const Bi("Uninstall", "إزالة التثبيت")),
                      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
                      destructive: true,
                    );
                    if (!confirmed) return;
                    if (isReal && RepositoryProvider.clean is RealCleanRepository) {
                      // Launches Android's own uninstall screen — GreenShield
                      // never uninstalls anything itself. The list is NOT
                      // optimistically updated here since we don't get a
                      // callback confirming the user actually completed the
                      // uninstall; "Try again" / re-opening this screen
                      // re-queries UsageStatsManager for the real result.
                      await (RepositoryProvider.clean as RealCleanRepository).launchUninstall(app.id);
                      return;
                    }
                    onUninstalled();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.t(Bi("${app.name} uninstalled (simulated)", "تمت إزالة تثبيت ${app.name} (محاكاة)")))),
                      );
                    }
                  },
                  child: Text(context.t(const Bi("Uninstall", "إزالة التثبيت"))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Bi _recommendation(RiskLevel risk) {
    switch (risk) {
      case RiskLevel.high:
        return const Bi(
          "This app hasn't been opened in a long time and holds high-risk permissions (like Accessibility Service or drawing over other apps). Uninstalling is recommended.",
          "لم يتم فتح هذا التطبيق منذ فترة طويلة ويحمل صلاحيات عالية الخطورة (مثل خدمة إمكانية الوصول أو الرسم فوق التطبيقات الأخرى). يُنصح بإزالة تثبيته.",
        );
      case RiskLevel.suspicious:
        return const Bi(
          "This app requests permissions unrelated to its stated purpose and hasn't been used in a while. Consider reviewing or removing it.",
          "يطلب هذا التطبيق صلاحيات لا علاقة لها بغرضه المعلن ولم يُستخدم منذ فترة. يُنصح بمراجعته أو إزالته.",
        );
      default:
        return const Bi(
          "This app is simply unused for a while and taking up storage — no unusual permissions detected.",
          "هذا التطبيق غير مستخدم منذ فترة ويشغل مساحة تخزين فقط — لم يتم رصد صلاحيات غير معتادة.",
        );
    }
  }
}
