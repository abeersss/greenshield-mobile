import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

class EmailAnalyzerScreen extends StatefulWidget {
  const EmailAnalyzerScreen({super.key});

  @override
  State<EmailAnalyzerScreen> createState() => _EmailAnalyzerScreenState();
}

class _EmailAnalyzerScreenState extends State<EmailAnalyzerScreen> {
  final _senderController = TextEditingController(text: "support-team@mail-secure123.com");
  final _bodyController = TextEditingController(
    text: "Your account will be suspended. Open the attached invoice.html to verify your details.",
  );
  bool _loading = false;

  Future<void> _analyze() async {
    setState(() => _loading = true);
    final finding = await RepositoryProvider.protect.analyzeEmail("${_senderController.text}\n${_bodyController.text}", context.appState.scenario);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Email scam analyzer", "محلل رسائل البريد المشبوهة")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t(const Bi("Paste the sender address and email body below.", "الصق عنوان المرسل ونص البريد الإلكتروني أدناه.")), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(controller: _senderController, decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Sender address", "عنوان المرسل")))),
            const SizedBox(height: 12),
            TextField(controller: _bodyController, maxLines: 5, decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Email body", "نص البريد الإلكتروني")))),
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
