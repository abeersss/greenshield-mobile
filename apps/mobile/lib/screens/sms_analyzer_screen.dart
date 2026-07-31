import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

class SmsAnalyzerScreen extends StatefulWidget {
  const SmsAnalyzerScreen({super.key});

  @override
  State<SmsAnalyzerScreen> createState() => _SmsAnalyzerScreenState();
}

class _SmsAnalyzerScreenState extends State<SmsAnalyzerScreen> {
  final _controller = TextEditingController(
    text: "Your parcel is held at customs. Pay a small fee within 2 hours to release it: http://bit.ly/xxxxx",
  );
  bool _loading = false;

  Future<void> _analyze() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final finding = await RepositoryProvider.protect.analyzeSms(_controller.text.trim(), context.appState.scenario);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("SMS scam analyzer", "محلل الرسائل النصية المشبوهة")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t(const Bi("Paste the text message below to check it for scam signals.", "الصق الرسالة النصية أدناه للتحقق من مؤشرات الاحتيال.")), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              maxLines: 4,
              decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Message text", "نص الرسالة"))),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _analyze,
              icon: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search),
              label: Text(context.t(const Bi("Analyze (simulated)", "تحليل (محاكاة)"))),
            ),
          ],
        ),
      ),
    );
  }
}
