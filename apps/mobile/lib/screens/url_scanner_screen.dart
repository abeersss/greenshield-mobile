import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

class UrlScannerScreen extends StatefulWidget {
  const UrlScannerScreen({super.key});

  @override
  State<UrlScannerScreen> createState() => _UrlScannerScreenState();
}

class _UrlScannerScreenState extends State<UrlScannerScreen> {
  final _controller = TextEditingController(text: "http://secure-verify-account.tk/login");
  bool _loading = false;

  Future<void> _scan() async {
    if (_controller.text.trim().isEmpty) return;
    setState(() => _loading = true);
    final finding = await RepositoryProvider.protect.scanUrl(_controller.text.trim(), context.appState.scenario);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("URL scanner", "فاحص الروابط")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t(const Bi("Paste a link below to check it for phishing and scam signals.", "الصق رابطًا أدناه للتحقق من مؤشرات التصيّد والاحتيال.")), style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            TextField(
              controller: _controller,
              decoration: InputDecoration(border: const OutlineInputBorder(), labelText: context.t(const Bi("Link (URL)", "الرابط"))),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _scan,
              icon: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search),
              label: Text(context.t(const Bi("Scan (simulated)", "فحص (محاكاة)"))),
            ),
          ],
        ),
      ),
    );
  }
}
