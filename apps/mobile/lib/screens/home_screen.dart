import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeDashboardData {
  final int score;
  final int duplicatePhotoGroups;
  final int duplicateContacts;
  final int riskyUnusedApps;
  final bool whatsAppHasUnknownDevice;
  const _HomeDashboardData({
    required this.score,
    required this.duplicatePhotoGroups,
    required this.duplicateContacts,
    required this.riskyUnusedApps,
    required this.whatsAppHasUnknownDevice,
  });
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeDashboardData> _future;
  DemoScenario? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scenario = context.appState.scenario;
    if (_loadedFor != scenario) {
      _loadedFor = scenario;
      _future = _load(scenario);
    }
  }

  Future<_HomeDashboardData> _load(DemoScenario scenario) async {
    final results = await Future.wait([
      RepositoryProvider.safetyScore.getScore(scenario),
      RepositoryProvider.clean.getDuplicatePhotoGroups(scenario),
      RepositoryProvider.clean.getDuplicateContacts(scenario),
      RepositoryProvider.clean.getUnusedApps(scenario),
      RepositoryProvider.whatsApp.getLinkedDevices(scenario),
    ]);
    final unusedApps = results[3] as List<UnusedApp>;
    final devices = results[4] as List<LinkedDevice>;
    return _HomeDashboardData(
      score: results[0] as int,
      duplicatePhotoGroups: (results[1] as List<PhotoGroup>).length,
      duplicateContacts: (results[2] as List<ContactPair>).length,
      riskyUnusedApps: unusedApps.where((a) => a.permissionRisk == RiskLevel.high || a.permissionRisk == RiskLevel.suspicious).length,
      whatsAppHasUnknownDevice: devices.any((d) => !d.isTrusted),
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => setState(() => _future = _load(context.appState.scenario)),
      child: FutureBuilder<_HomeDashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const LoadingList();
          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ScoreCard(score: data.score),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.notifications_outlined),
                      label: Text(context.t(const Bi("Notifications", "الإشعارات"))),
                      onPressed: () => Navigator.of(context).pushNamed("/notifications"),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.privacy_tip_outlined),
                      label: Text(context.t(const Bi("Privacy", "الخصوصية"))),
                      onPressed: () => Navigator.of(context).pushNamed("/privacy-dashboard"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(context.t(const Bi("Recommended actions", "إجراءات موصى بها")), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (data.duplicatePhotoGroups > 0)
                _ActionTile(
                  icon: Icons.photo_library_outlined,
                  title: context.t(const Bi("Duplicate photos found", "تم العثور على صور مكررة")),
                  subtitle: context.t(Bi("${data.duplicatePhotoGroups} groups can free up space", "${data.duplicatePhotoGroups} مجموعات يمكن أن تحرر مساحة")),
                  onTap: () => Navigator.of(context).pushNamed("/clean/duplicate-photos"),
                ),
              if (data.duplicateContacts > 0)
                _ActionTile(
                  icon: Icons.contacts_outlined,
                  title: context.t(const Bi("Duplicate contacts found", "تم العثور على جهات اتصال مكررة")),
                  subtitle: context.t(Bi("${data.duplicateContacts} likely duplicates", "${data.duplicateContacts} تكرارات محتملة")),
                  onTap: () => Navigator.of(context).pushNamed("/clean/duplicate-contacts"),
                ),
              if (data.riskyUnusedApps > 0)
                _ActionTile(
                  icon: Icons.apps_outlined,
                  title: context.t(const Bi("Risky unused app detected", "تم رصد تطبيق غير مستخدم عالي الخطورة")),
                  subtitle: context.t(const Bi("Review permissions before uninstalling", "راجع الصلاحيات قبل إزالة التثبيت")),
                  onTap: () => Navigator.of(context).pushNamed("/clean/unused-apps"),
                ),
              if (data.whatsAppHasUnknownDevice)
                _ActionTile(
                  icon: Icons.devices_other,
                  title: context.t(const Bi("Unknown WhatsApp device linked", "جهاز واتساب مرتبط غير معروف")),
                  subtitle: context.t(const Bi("Review your Linked Devices now", "راجع الأجهزة المرتبطة الآن")),
                  onTap: () => Navigator.of(context).pushNamed("/whatsapp/linked-devices"),
                ),
              if (data.duplicatePhotoGroups == 0 && data.duplicateContacts == 0 && data.riskyUnusedApps == 0 && !data.whatsAppHasUnknownDevice)
                _ActionTile(
                  icon: Icons.check_circle_outline,
                  title: context.t(const Bi("Nothing needs your attention", "لا شيء يتطلب انتباهك")),
                  subtitle: context.t(const Bi("Try a different demo scenario to see other results", "جرّب سيناريو تجريبيًا مختلفًا لرؤية نتائج أخرى")),
                  onTap: () => Navigator.of(context).pushNamed("/demo-scenarios"),
                ),
              const SizedBox(height: 16),
              Text(context.t(const Bi("Quick actions", "إجراءات سريعة")), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.4,
                children: [
                  _QuickAction(icon: Icons.link, label: context.t(const Bi("Scan a link", "فحص رابط")), onTap: () => Navigator.of(context).pushNamed("/protect/url-scanner")),
                  _QuickAction(icon: Icons.qr_code_scanner, label: context.t(const Bi("Scan a QR code", "فحص رمز QR")), onTap: () => Navigator.of(context).pushNamed("/protect/qr-scanner")),
                  _QuickAction(icon: Icons.sms_outlined, label: context.t(const Bi("Analyze SMS", "تحليل رسالة")), onTap: () => Navigator.of(context).pushNamed("/protect/sms-analyzer")),
                  _QuickAction(icon: Icons.devices, label: context.t(const Bi("Linked devices", "الأجهزة المرتبطة")), onTap: () => Navigator.of(context).pushNamed("/whatsapp/linked-devices")),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  final int score;
  const _ScoreCard({required this.score});

  @override
  Widget build(BuildContext context) {
    final Bi statusText;
    if (score >= 90) {
      statusText = const Bi("Your phone looks protected", "يبدو أن هاتفك محمي");
    } else if (score >= 70) {
      statusText = const Bi("Please review these items soon", "يرجى مراجعة هذه العناصر قريباً");
    } else {
      statusText = const Bi("Your phone needs attention", "هاتفك يحتاج إلى بعض الاهتمام");
    }
    final color = score >= 90
        ? Theme.of(context).colorScheme.primary
        : score >= 70
            ? Colors.orange.shade700
            : Theme.of(context).colorScheme.error;
    return SectionCard(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed("/safety-score"),
        child: Row(
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(value: score / 100, strokeWidth: 7, color: color, backgroundColor: color.withValues(alpha: 0.15)),
                  Text("$score", style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t(const Bi("Simulated Safety Score", "درجة الأمان (محاكاة)")), style: Theme.of(context).textTheme.bodySmall),
                  Text(context.t(statusText), style: Theme.of(context).textTheme.titleMedium),
                  Row(children: [const SimulatedTag(), const SizedBox(width: 8), Text(context.t(const Bi("Tap for details", "اضغط للتفاصيل")), style: Theme.of(context).textTheme.bodySmall)]),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label, overflow: TextOverflow.ellipsis));
  }
}
