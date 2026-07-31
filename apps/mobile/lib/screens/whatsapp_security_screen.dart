import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

class WhatsAppSecurityScreen extends StatefulWidget {
  const WhatsAppSecurityScreen({super.key});

  @override
  State<WhatsAppSecurityScreen> createState() => _WhatsAppSecurityScreenState();
}

class _WaStatus {
  final int deviceCount;
  final bool hasUnknownDevice;
  final bool twoStepEnabled;
  final bool backupEncrypted;
  const _WaStatus({required this.deviceCount, required this.hasUnknownDevice, required this.twoStepEnabled, required this.backupEncrypted});
}

class _WhatsAppSecurityScreenState extends State<WhatsAppSecurityScreen> {
  late Future<_WaStatus> _future;
  DemoScenario? _loadedFor;
  final _linkController = TextEditingController();
  bool _checkingLink = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scenario = context.appState.scenario;
    if (_loadedFor != scenario) {
      _loadedFor = scenario;
      _future = _load(scenario);
    }
  }

  Future<_WaStatus> _load(DemoScenario scenario) async {
    final results = await Future.wait([
      RepositoryProvider.whatsApp.getLinkedDevices(scenario),
      RepositoryProvider.whatsApp.getTwoStepVerificationEnabled(scenario),
      RepositoryProvider.whatsApp.getBackupEncryptionEnabled(scenario),
    ]);
    final devices = results[0] as List<LinkedDevice>;
    return _WaStatus(
      deviceCount: devices.length,
      hasUnknownDevice: devices.any((d) => !d.isTrusted),
      twoStepEnabled: results[1] as bool,
      backupEncrypted: results[2] as bool,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_WaStatus>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoadingList();
        final s = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SectionCard(
              child: Row(
                children: [
                  Icon(Icons.devices, color: s.hasUnknownDevice ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(context.t(const Bi("Time to check your WhatsApp Linked Devices", "حان وقت مراجعة أجهزة واتساب المرتبطة")), style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          context.t(Bi(
                            "${s.deviceCount} device(s) linked${s.hasUnknownDevice ? " — 1 unrecognized" : ""}",
                            "${s.deviceCount} جهاز مرتبط${s.hasUnknownDevice ? " — جهاز واحد غير معروف" : ""}",
                          )),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilledButton(
                onPressed: () => Navigator.of(context).pushNamed("/whatsapp/linked-devices"),
                child: Text(context.t(const Bi("Review linked devices", "مراجعة الأجهزة المرتبطة"))),
              ),
            ),
            const SizedBox(height: 12),
            SectionCard(
              title: context.t(const Bi("Account security status", "حالة أمان الحساب")),
              child: Column(
                children: [
                  _StatusRow(
                    label: context.t(const Bi("Two-step verification", "التحقق بخطوتين")),
                    enabled: s.twoStepEnabled,
                    onTap: () => showInfoDialog(
                      context,
                      title: context.t(const Bi("Two-step verification", "التحقق بخطوتين")),
                      body: context.t(const Bi(
                        "Two-step verification adds a PIN that's required if anyone ever tries to register your number on WhatsApp again. Enable it from WhatsApp > Settings > Account.",
                        "يضيف التحقق بخطوتين رمزًا سريًا يُطلب إذا حاول أي شخص تسجيل رقمك على واتساب مرة أخرى. فعّله من واتساب > الإعدادات > الحساب.",
                      )),
                    ),
                  ),
                  _StatusRow(
                    label: context.t(const Bi("Backup encryption", "تشفير النسخ الاحتياطي")),
                    enabled: s.backupEncrypted,
                    onTap: () => showInfoDialog(
                      context,
                      title: context.t(const Bi("Backup encryption", "تشفير النسخ الاحتياطي")),
                      body: context.t(const Bi(
                        "End-to-end encrypted backups mean not even WhatsApp can read your chat backup. Enable it from WhatsApp > Settings > Chats > Chat backup.",
                        "تعني النسخ الاحتياطية المشفرة من طرف إلى طرف أنه حتى واتساب لا يستطيع قراءة نسخة محادثاتك الاحتياطية. فعّلها من واتساب > الإعدادات > الدردشات > النسخ الاحتياطي.",
                      )),
                    ),
                  ),
                ],
              ),
            ),
            SectionCard(
              title: context.t(const Bi("Suspicious-link checker", "فاحص الروابط المشبوهة")),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _linkController,
                    decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Paste a link shared in a chat", "الصق رابطًا تمت مشاركته في محادثة"))),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      onPressed: _checkingLink
                          ? null
                          : () async {
                              if (_linkController.text.trim().isEmpty) return;
                              setState(() => _checkingLink = true);
                              final finding = await RepositoryProvider.whatsApp.checkSuspiciousLink(_linkController.text.trim(), context.appState.scenario);
                              if (!context.mounted) return;
                              setState(() => _checkingLink = false);
                              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
                            },
                      child: Text(context.t(const Bi("Check link", "تحقق من الرابط"))),
                    ),
                  ),
                ],
              ),
            ),
            SectionCard(
              title: context.t(const Bi("Guidance", "إرشادات")),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.vpn_key_outlined),
                    title: Text(context.t(const Bi("Verification-code scam guidance", "إرشادات حول احتيال رمز التحقق"))),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showInfoDialog(
                      context,
                      title: context.t(const Bi("Verification-code scam guidance", "إرشادات حول احتيال رمز التحقق")),
                      body: context.t(const Bi(
                        "WhatsApp will never ask you to share your 6-digit verification code with anyone — including someone claiming to be a friend, a contest, or WhatsApp support. If someone asks you to forward that code, it's a scam attempting to take over your account. Never share it, and warn the contact who asked (their account may already be compromised).",
                        "لن يطلب منك واتساب أبدًا مشاركة رمز التحقق المكون من 6 أرقام مع أي شخص — بما في ذلك من يدّعي أنه صديق أو مسابقة أو دعم واتساب. إذا طلب منك أحدهم إعادة توجيه هذا الرمز، فهذا محاولة احتيال للاستيلاء على حسابك. لا تشاركه أبدًا، وحذّر جهة الاتصال التي طلبته (قد يكون حسابها مخترقًا بالفعل).",
                      )),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.report_problem_outlined),
                    title: Text(context.t(const Bi("Hacked-account emergency guidance", "إرشادات طوارئ اختراق الحساب"))),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => showInfoDialog(
                      context,
                      title: context.t(const Bi("If your account is compromised", "إذا تم اختراق حسابك")),
                      body: context.t(const Bi(
                        "1) Reinstall WhatsApp and verify your number to regain control immediately.\n2) Enable two-step verification right away.\n3) Tell your contacts your account was compromised so they ignore recent suspicious messages.\n4) Review Linked Devices and remove anything you don't recognize.\n5) Report the account issue to WhatsApp Support from within the app.",
                        "١) أعد تثبيت واتساب وتحقق من رقمك لاستعادة السيطرة فورًا.\n٢) فعّل التحقق بخطوتين على الفور.\n٣) أبلغ جهات اتصالك بأن حسابك تعرّض للاختراق ليتجاهلوا الرسائل المشبوهة الأخيرة.\n٤) راجع الأجهزة المرتبطة وأزل أي جهاز لا تتعرف عليه.\n٥) أبلغ عن المشكلة لدعم واتساب من داخل التطبيق.",
                      )),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.list_alt),
                    title: Text(context.t(const Bi("Full security checklist", "قائمة الأمان الكاملة"))),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).pushNamed("/whatsapp/checklist"),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;
  const _StatusRow({required this.label, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = enabled ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: Chip(
        label: Text(enabled ? context.t(const Bi("Enabled", "مفعّل")) : context.t(const Bi("Disabled", "غير مفعّل"))),
        backgroundColor: color.withValues(alpha: 0.14),
        labelStyle: TextStyle(color: color),
      ),
      onTap: onTap,
    );
  }
}
