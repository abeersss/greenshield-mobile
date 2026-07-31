import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

/// A SIMULATED QR scanner — this prototype does not open a real camera
/// (that needs a native camera plugin, out of scope for a Firebase-free,
/// zero-cost Flutter Web + mock-data build). Tapping "Simulate scan" feeds
/// a canned payload through the same [ProtectRepository] a real scan would
/// use, so the repository/result-screen wiring is real even though camera
/// input is not.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _loading = false;

  Future<void> _simulateScan() async {
    setState(() => _loading = true);
    final payload = "https://bit.ly/gs-demo-qr";
    final finding = await RepositoryProvider.protect.scanQrPayload(payload, context.appState.scenario);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("QR scanner", "فاحص رمز QR")),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(border: Border.all(color: Theme.of(context).colorScheme.outline, width: 2), borderRadius: BorderRadius.circular(16)),
                child: const Icon(Icons.qr_code_2, size: 96),
              ),
              const SizedBox(height: 12),
              Text(
                context.t(const Bi(
                  "No real camera is used in this demo. Tap below to simulate scanning a QR code.",
                  "لا تُستخدم كاميرا حقيقية في هذا العرض التجريبي. اضغط أدناه لمحاكاة مسح رمز QR.",
                )),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _loading ? null : _simulateScan,
                icon: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.qr_code_scanner),
                label: Text(context.t(const Bi("Simulate scan", "محاكاة المسح"))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
