import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class PrivacyDashboardScreen extends StatefulWidget {
  const PrivacyDashboardScreen({super.key});

  @override
  State<PrivacyDashboardScreen> createState() => _PrivacyDashboardScreenState();
}

class _PrivacyDashboardScreenState extends State<PrivacyDashboardScreen> {
  bool _cloudAnalysisEnabled = false;

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Privacy dashboard", "لوحة الخصوصية")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionCard(
            title: context.t(const Bi("What this demo processes on-device", "ما الذي يعالجه هذا العرض التجريبي على الجهاز")),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _dataRow(context, Icons.photo_library_outlined, const Bi("Photo metadata (filenames, sizes) — sample data only in this demo", "بيانات وصفية للصور (أسماء الملفات، الأحجام) — بيانات تجريبية فقط في هذا العرض")),
                _dataRow(context, Icons.contacts_outlined, const Bi("Contact names/numbers — sample data only in this demo", "أسماء وأرقام جهات الاتصال — بيانات تجريبية فقط في هذا العرض")),
                _dataRow(context, Icons.link, const Bi("Links, messages, and files you paste in for analysis", "الروابط والرسائل والملفات التي تُدخلها للتحليل")),
                _dataRow(context, Icons.devices_other, const Bi("WhatsApp linked-device list — sample data only in this demo", "قائمة أجهزة واتساب المرتبطة — بيانات تجريبية فقط في هذا العرض")),
              ],
            ),
          ),
          SectionCard(
            title: context.t(const Bi("Optional cloud analysis", "التحليل السحابي الاختياري")),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _cloudAnalysisEnabled,
              onChanged: (v) {
                setState(() => _cloudAnalysisEnabled = v);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(v
                    ? context.t(const Bi("Cloud analysis enabled (simulated — no backend exists yet)", "تم تفعيل التحليل السحابي (محاكاة — لا يوجد خادم فعلي بعد)"))
                    : context.t(const Bi("Cloud analysis disabled", "تم تعطيل التحليل السحابي")))));
              },
              title: Text(context.t(const Bi("Send scan inputs to the cloud for deeper analysis", "إرسال مدخلات الفحص إلى السحابة لتحليل أعمق"))),
              subtitle: Text(context.t(const Bi("Off by default. Everything works on-device without this.", "معطّل افتراضيًا. كل شيء يعمل على الجهاز بدون هذا الخيار."))),
            ),
          ),
          SectionCard(
            title: context.t(const Bi("Your data", "بياناتك")),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.download_outlined),
                  title: Text(context.t(const Bi("Download my data", "تنزيل بياناتي"))),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showInfoDialog(
                    context,
                    title: context.t(const Bi("Download my data", "تنزيل بياناتي")),
                    body: context.t(const Bi("Simulated — in production this would export your account data as a file.", "محاكاة — في الإصدار الفعلي سيُصدّر هذا بيانات حسابك كملف.")),
                  ),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
                  title: Text(context.t(const Bi("Delete my account & data", "حذف حسابي وبياناتي"))),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).pushNamed("/account-deletion"),
                ),
              ],
            ),
          ),
          SectionCard(
            title: context.t(const Bi("Legal", "الجوانب القانونية")),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                SelectableText("Privacy policy: https://cyberabeer.com/privacy"),
                SizedBox(height: 4),
                SelectableText("Terms: https://cyberabeer.com/terms"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _dataRow(BuildContext context, IconData icon, Bi text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(context.t(text))),
        ],
      ),
    );
  }
}
