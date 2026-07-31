import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class _ChecklistItem {
  final Bi title;
  final Bi detail;
  const _ChecklistItem({required this.title, required this.detail});
}

const _items = [
  _ChecklistItem(
    title: Bi("Review Linked Devices", "مراجعة الأجهزة المرتبطة"),
    detail: Bi("Open WhatsApp > Settings > Linked Devices and confirm you recognize every device listed.", "افتح واتساب > الإعدادات > الأجهزة المرتبطة وتأكد من التعرف على كل جهاز مُدرج."),
  ),
  _ChecklistItem(
    title: Bi("Enable two-step verification", "تفعيل التحقق بخطوتين"),
    detail: Bi("Settings > Account > Two-step verification. Adds a PIN required to re-register your number.", "الإعدادات > الحساب > التحقق بخطوتين. يضيف رمزًا سريًا مطلوبًا لإعادة تسجيل رقمك."),
  ),
  _ChecklistItem(
    title: Bi("Turn on end-to-end encrypted backup", "تفعيل النسخ الاحتياطي المشفر من طرف إلى طرف"),
    detail: Bi("Settings > Chats > Chat backup > End-to-end encrypted backup.", "الإعدادات > الدردشات > النسخ الاحتياطي > النسخ الاحتياطي المشفر من طرف إلى طرف."),
  ),
  _ChecklistItem(
    title: Bi("Never share your verification code", "لا تشارك رمز التحقق أبدًا"),
    detail: Bi("WhatsApp never asks you to share it — not even with friends or \"support.\"", "لا يطلب واتساب منك مشاركته أبدًا — ولا حتى مع الأصدقاء أو \"الدعم الفني\"."),
  ),
  _ChecklistItem(
    title: Bi("Set who can see your profile photo and status", "حدد من يمكنه رؤية صورة ملفك الشخصي وحالتك"),
    detail: Bi("Settings > Privacy — consider limiting to My Contacts.", "الإعدادات > الخصوصية — يُفضّل تقييد ذلك على جهات اتصالي فقط."),
  ),
  _ChecklistItem(
    title: Bi("Report and block unknown numbers that message you", "الإبلاغ عن الأرقام غير المعروفة التي تراسلك وحظرها"),
    detail: Bi("Use WhatsApp's built-in Report > Block flow rather than replying.", "استخدم خاصية الإبلاغ > الحظر المدمجة في واتساب بدلًا من الرد."),
  ),
];

class WhatsAppChecklistScreen extends StatefulWidget {
  const WhatsAppChecklistScreen({super.key});

  @override
  State<WhatsAppChecklistScreen> createState() => _WhatsAppChecklistScreenState();
}

class _WhatsAppChecklistScreenState extends State<WhatsAppChecklistScreen> {
  final Set<int> _done = {};

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("WhatsApp security checklist", "قائمة أمان واتساب")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: LinearProgressIndicator(value: _done.length / _items.length),
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _items.length; i++)
            CheckboxListTile(
              value: _done.contains(i),
              onChanged: (_) => setState(() => _done.contains(i) ? _done.remove(i) : _done.add(i)),
              title: Text(context.t(_items[i].title)),
              subtitle: Text(context.t(_items[i].detail), style: Theme.of(context).textTheme.bodySmall),
              controlAffinity: ListTileControlAffinity.leading,
            ),
        ],
      ),
    );
  }
}
