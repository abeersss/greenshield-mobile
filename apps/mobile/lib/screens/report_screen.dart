import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

const _categories = [
  Bi("Phishing link", "رابط تصيّد"),
  Bi("Scam SMS", "رسالة نصية احتيالية"),
  Bi("Scam email", "بريد إلكتروني احتيالي"),
  Bi("Malicious file", "ملف ضار"),
  Bi("WhatsApp account issue", "مشكلة في حساب واتساب"),
  Bi("Other", "أخرى"),
];

/// Bare form content — no Scaffold/AppBar of its own, since it's reused in
/// two places: embedded directly in [RootShell]'s Report tab (which
/// supplies the AppBar/DemoBanner via GsRootScaffold), and wrapped in its
/// own GsSubScaffold when pushed from a Scan Result screen's "Report this"
/// button (see the "/report" route in main.dart).
class ReportForm extends StatefulWidget {
  final ScanFinding? prefillFinding;
  const ReportForm({super.key, this.prefillFinding});

  @override
  State<ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<ReportForm> {
  final _detailsController = TextEditingController();
  Bi _category = _categories.first;

  @override
  void initState() {
    super.initState();
    if (widget.prefillFinding != null) {
      _detailsController.text = widget.prefillFinding!.title.en;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.t(const Bi(
            "Reporting only submits information when you explicitly confirm below — nothing is sent automatically. (Simulated: this demo doesn't send data anywhere real.)",
            "لا يتم إرسال أي معلومات إلا عند تأكيدك الصريح أدناه — لا يُرسل شيء تلقائيًا. (محاكاة: هذا العرض التجريبي لا يرسل أي بيانات إلى أي جهة حقيقية.)",
          )),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<Bi>(
          initialValue: _category,
          decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Category", "الفئة"))),
          items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(context.t(c)))).toList(),
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _detailsController,
          maxLines: 5,
          decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Details / link / message", "التفاصيل / الرابط / الرسالة"))),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          icon: const Icon(Icons.send_outlined),
          label: Text(context.t(const Bi("Submit report", "إرسال البلاغ"))),
          onPressed: () async {
            final confirmed = await showConfirmDialog(
              context,
              title: context.t(const Bi("Submit this report?", "هل تريد إرسال هذا البلاغ؟")),
              body: context.t(const Bi(
                "This will submit your report under the selected category (simulated — no real submission occurs in this demo).",
                "سيؤدي هذا إلى إرسال بلاغك ضمن الفئة المحددة (محاكاة — لا يتم أي إرسال حقيقي في هذا العرض التجريبي).",
              )),
              confirmLabel: context.t(const Bi("Submit", "إرسال")),
              cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
            );
            if (!confirmed || !context.mounted) return;
            showInfoDialog(
              context,
              title: context.t(const Bi("Report received (simulated)", "تم استلام البلاغ (محاكاة)")),
              body: context.t(const Bi(
                "Reference number GS-DEMO-10245. In a production build this would route to the appropriate destination (e.g. your carrier, the platform involved, or local authorities) based on category and country.",
                "الرقم المرجعي GS-DEMO-10245. في الإصدار الفعلي سيتم توجيه هذا إلى الجهة المناسبة (مثل مشغل الاتصالات أو المنصة المعنية أو الجهات المحلية المختصة) حسب الفئة والدولة.",
              )),
            );
          },
        ),
      ],
    );
  }
}

/// Report tab content (no own Scaffold — see [ReportForm] doc comment).
class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) => const ReportForm();
}
