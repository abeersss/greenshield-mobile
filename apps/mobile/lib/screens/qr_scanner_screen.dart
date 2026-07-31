import "package:flutter/material.dart";
import "package:mobile_scanner/mobile_scanner.dart";

import "../config/flavor.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

/// QR scanner. In the `demo` flavor this stays a simulated tap-to-scan flow
/// (no camera plugin is exercised, matching the original offline prototype).
/// In `staging`/`production` this is a REAL camera scan via `mobile_scanner`
/// (Google ML Kit barcode scanning under the hood on Android) — Workstream
/// 4. ML Kit decodes on-device, no network call is made for the decode
/// itself; the DECODED payload is then sent to [ProtectRepository] for URL
/// analysis, never auto-opened.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool _loading = false;

  Future<void> _simulateScan() async {
    setState(() => _loading = true);
    const payload = "https://bit.ly/gs-demo-qr";
    final finding = await RepositoryProvider.protect.scanQrPayload(payload, context.appState.scenario);
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("QR scanner", "فاحص رمز QR")),
      body: FlavorConfig.isDemo ? _DemoScanBody(loading: _loading, onSimulate: _simulateScan) : const _RealQrScannerBody(),
    );
  }
}

class _DemoScanBody extends StatelessWidget {
  final bool loading;
  final VoidCallback onSimulate;
  const _DemoScanBody({required this.loading, required this.onSimulate});

  @override
  Widget build(BuildContext context) {
    return Center(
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
              onPressed: loading ? null : onSimulate,
              icon: loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.qr_code_scanner),
              label: Text(context.t(const Bi("Simulate scan", "محاكاة المسح"))),
            ),
          ],
        ),
      ),
    );
  }
}

class _RealQrScannerBody extends StatefulWidget {
  const _RealQrScannerBody();

  @override
  State<_RealQrScannerBody> createState() => _RealQrScannerBodyState();
}

class _RealQrScannerBodyState extends State<_RealQrScannerBody> {
  final MobileScannerController _controller = MobileScannerController(detectionSpeed: DetectionSpeed.noDuplicates);
  bool _handledOneCode = false;
  bool _torchOn = false;
  MobileScannerException? _startError;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_handledOneCode) return;
    final raw = capture.barcodes.firstOrNull?.rawValue;
    if (raw == null || raw.isEmpty) return;
    _handledOneCode = true;
    await _controller.stop();
    if (!mounted) return;
    await _confirmAndAnalyze(raw);
    _handledOneCode = false;
    if (mounted) await _controller.start();
  }

  /// "Show the decoded value before any action" + "Do not automatically
  /// open a detected URL" — the user sees the raw decoded payload first and
  /// must tap to proceed to analysis; nothing is opened or submitted
  /// silently on scan.
  Future<void> _confirmAndAnalyze(String rawValue) async {
    final proceed = await showConfirmDialog(
      context,
      title: context.t(const Bi("QR code detected", "تم رصد رمز QR")),
      body: context.t(Bi(
        "Decoded value:\n$rawValue\n\nThis has NOT been opened. Analyze it for safety?",
        "القيمة المفكوكة:\n$rawValue\n\nلم يتم فتح هذا الرابط بعد. هل تريد تحليله للتأكد من أمانه؟",
      )),
      confirmLabel: context.t(const Bi("Analyze", "تحليل")),
      cancelLabel: context.t(const Bi("Discard", "تجاهل")),
    );
    if (!proceed || !mounted) return;
    final finding = await RepositoryProvider.protect.scanQrPayload(rawValue, context.appState.scenario);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    if (_startError != null) {
      return RepositoryErrorState(
        title: const Bi("Camera not available", "الكاميرا غير متاحة"),
        body: Bi(
          _startError!.errorCode == MobileScannerErrorCode.permissionDenied
              ? "Camera permission was denied. Grant camera access to scan QR codes."
              : "The camera could not be started (${_startError!.errorCode}).",
          _startError!.errorCode == MobileScannerErrorCode.permissionDenied
              ? "تم رفض إذن الكاميرا. امنح إذن الكاميرا لمسح رموز QR."
              : "تعذّر تشغيل الكاميرا (${_startError!.errorCode}).",
        ),
        onRetry: () => setState(() => _startError = null),
      );
    }
    return Stack(
      children: [
        MobileScanner(
          controller: _controller,
          onDetect: _onDetect,
          // MobileScannerErrorBuilder (mobile_scanner 5.2.3) is
          // Widget Function(BuildContext, MobileScannerException, Widget?)
          // — three parameters, not two. Confirmed against the real
          // package source at that exact pinned version (this sandbox has
          // no pub.dev access to check a dependency's API any other way);
          // a real `flutter analyze` run in CI caught the two-parameter
          // mismatch this file previously had.
          errorBuilder: (context, error, child) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _startError = error);
            });
            return const SizedBox.shrink();
          },
        ),
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FloatingActionButton(
                heroTag: "torch",
                onPressed: () async {
                  await _controller.toggleTorch();
                  setState(() => _torchOn = !_torchOn);
                },
                child: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
              ),
              const SizedBox(width: 16),
              FloatingActionButton(
                heroTag: "switchCamera",
                onPressed: () => _controller.switchCamera(),
                child: const Icon(Icons.cameraswitch),
              ),
            ],
          ),
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                context.t(const Bi(
                  "Point the camera at a QR code. Nothing is opened automatically.",
                  "وجّه الكاميرا نحو رمز QR. لن يتم فتح أي شيء تلقائيًا.",
                )),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
