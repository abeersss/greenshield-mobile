import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class _PermissionInfo {
  final IconData icon;
  final Bi title;
  final Bi body;
  const _PermissionInfo({required this.icon, required this.title, required this.body});
}

const _permissions = [
  _PermissionInfo(
    icon: Icons.photo_library_outlined,
    title: Bi("Photos", "الصور"),
    body: Bi(
      "GreenShield checks for duplicate and similar photos entirely on your device. Nothing is uploaded unless you turn on optional cloud analysis in Settings.",
      "يفحص جرين شيلد الصور المكررة والمتشابهة بالكامل على جهازك. لا يتم رفع أي شيء ما لم تُفعّل التحليل السحابي الاختياري من الإعدادات.",
    ),
  ),
  _PermissionInfo(
    icon: Icons.contacts_outlined,
    title: Bi("Contacts", "جهات الاتصال"),
    body: Bi(
      "Used only to compare contacts on your device and suggest merges for likely duplicates. Contacts are never uploaded automatically.",
      "تُستخدم فقط لمقارنة جهات الاتصال على جهازك واقتراح دمج المتشابه منها. لا يتم رفع جهات الاتصال تلقائيًا أبدًا.",
    ),
  ),
  _PermissionInfo(
    icon: Icons.apps_outlined,
    title: Bi("Usage access", "الوصول إلى بيانات الاستخدام"),
    body: Bi(
      "Lets GreenShield see which apps you haven't opened in a while, so it can suggest ones you may want to uninstall.",
      "يتيح لجرين شيلد معرفة التطبيقات التي لم تفتحها منذ فترة، لاقتراح إزالة ما قد لا تحتاجه.",
    ),
  ),
  _PermissionInfo(
    icon: Icons.notifications_outlined,
    title: Bi("Notifications", "الإشعارات"),
    body: Bi(
      "Used to alert you about safety-score changes and security reminders, like reviewing WhatsApp Linked Devices.",
      "تُستخدم لتنبيهك بتغيّرات درجة الأمان والتذكيرات الأمنية، مثل مراجعة أجهزة واتساب المرتبطة.",
    ),
  ),
];

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final Map<int, bool> _granted = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t(const Bi("Permissions", "الصلاحيات")))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              context.t(const Bi(
                "GreenShield explains why it needs each permission before asking. In this demo, tapping \"Allow\" only simulates granting it — no real system permission dialog is triggered.",
                "يشرح جرين شيلد سبب حاجته لكل صلاحية قبل طلبها. في هذا العرض التجريبي، الضغط على \"سماح\" يحاكي منح الصلاحية فقط — لا يظهر أي مربع حوار نظام حقيقي.",
              )),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < _permissions.length; i++) _permissionTile(i),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil("/home", (route) => false),
            child: Text(context.t(const Bi("Continue", "متابعة"))),
          ),
        ),
      ),
    );
  }

  Widget _permissionTile(int i) {
    final p = _permissions[i];
    final granted = _granted[i] ?? false;
    return Card(
      child: ListTile(
        leading: Icon(p.icon),
        title: Text(context.t(p.title)),
        subtitle: Text(
          granted ? context.t(const Bi("Allowed (simulated)", "تم السماح (محاكاة)")) : context.t(const Bi("Tap for details", "اضغط للتفاصيل")),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        trailing: Switch(
          value: granted,
          onChanged: (_) => _openExplainer(i),
        ),
        onTap: () => _openExplainer(i),
      ),
    );
  }

  Future<void> _openExplainer(int i) async {
    final p = _permissions[i];
    final confirmed = await showConfirmDialog(
      context,
      title: context.t(p.title),
      body: context.t(p.body),
      confirmLabel: context.t(const Bi("Allow (simulated)", "سماح (محاكاة)")),
      cancelLabel: context.t(const Bi("Not now", "ليس الآن")),
    );
    if (confirmed) {
      setState(() => _granted[i] = true);
    }
  }
}
