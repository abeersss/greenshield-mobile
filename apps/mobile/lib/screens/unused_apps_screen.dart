import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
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
  int _minInactivityDays = 60;

  static const _periods = [30, 60, 90, 180];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_apps == null) _load();
  }

  Future<void> _load() async {
    final apps = await RepositoryProvider.clean.getUnusedApps(context.appState.scenario);
    if (!mounted) return;
    setState(() => _apps = apps);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = (_apps ?? []).where((a) => _daysFromLabel(a.lastUsedLabel) >= _minInactivityDays).toList();
    return GsSubScaffold(
      title: context.t(const Bi("Unused applications", "تطبيقات غير مستخدمة")),
      body: _apps == null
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
                        onChanged: (v) => setState(() => _minInactivityDays = v ?? _minInactivityDays),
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
                    final confirmed = await showConfirmDialog(
                      context,
                      title: context.t(Bi("Uninstall ${app.name}?", "إزالة تثبيت ${app.name}؟")),
                      body: context.t(const Bi(
                        "This is a simulated uninstall — no app is actually removed from this device.",
                        "هذه عملية إزالة تثبيت محاكاة — لا يتم إزالة أي تطبيق فعليًا من هذا الجهاز.",
                      )),
                      confirmLabel: context.t(const Bi("Uninstall", "إزالة التثبيت")),
                      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
                      destructive: true,
                    );
                    if (confirmed) {
                      onUninstalled();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.t(Bi("${app.name} uninstalled (simulated)", "تمت إزالة تثبيت ${app.name} (محاكاة)")))),
                        );
                      }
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
