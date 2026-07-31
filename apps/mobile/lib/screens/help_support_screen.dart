import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class _FaqItem {
  final Bi q;
  final Bi a;
  const _FaqItem(this.q, this.a);
}

const _faqs = [
  _FaqItem(
    Bi("Is this a real antivirus scan?", "هل هذا فحص حماية حقيقي؟"),
    Bi("No. This build is an offline prototype — every scan result is simulated sample data, clearly marked DEMO/SIMULATION throughout the app.", "لا. هذا الإصدار نموذج تجريبي غير متصل — كل نتيجة فحص هي بيانات تجريبية محاكاة، ومُعلَّمة بوضوح بعلامة \"تجريبي/محاكاة\" في جميع أنحاء التطبيق."),
  ),
  _FaqItem(
    Bi("Does this app need an internet connection?", "هل يحتاج التطبيق إلى اتصال بالإنترنت؟"),
    Bi("No — everything in this demo runs from local mock data. A real backend will be added later without changing the app's screens.", "لا — كل شيء في هذا العرض التجريبي يعمل من بيانات محاكاة محلية. سيُضاف خادم فعلي لاحقًا دون تغيير شاشات التطبيق."),
  ),
  _FaqItem(
    Bi("Can I change the language or theme?", "هل يمكنني تغيير اللغة أو المظهر؟"),
    Bi("Yes — use the language and theme icons in the top bar, or Profile & Settings.", "نعم — استخدم أيقونتي اللغة والمظهر في الشريط العلوي، أو من الملف الشخصي والإعدادات."),
  ),
];

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Help & support", "المساعدة والدعم")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionCard(
            title: context.t(const Bi("Frequently asked questions", "الأسئلة الشائعة")),
            child: Column(
              children: [for (final f in _faqs) ExpansionTile(title: Text(context.t(f.q)), children: [Padding(padding: const EdgeInsets.all(12), child: Align(alignment: AlignmentDirectional.centerStart, child: Text(context.t(f.a))))])],
            ),
          ),
          SectionCard(
            title: context.t(const Bi("Contact us", "تواصل معنا")),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SelectableText("support@cyberabeer.com"),
                const SizedBox(height: 8),
                Text(context.t(const Bi("Support portal: support.cyberabeer.com (content in progress)", "بوابة الدعم: support.cyberabeer.com (المحتوى قيد الإعداد)")), style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          SectionCard(
            title: context.t(const Bi("Report a security issue", "الإبلاغ عن مشكلة أمنية")),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SelectableText("security@cyberabeer.com"),
                const SizedBox(height: 8),
                OutlinedButton(onPressed: () => Navigator.of(context).pushNamed("/report"), child: Text(context.t(const Bi("Open in-app report form", "فتح نموذج البلاغ داخل التطبيق")))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
