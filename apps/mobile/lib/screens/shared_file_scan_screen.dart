import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";
import "scan_result_screen.dart";

/// No real file picker/IO is wired up (would need a native plugin and
/// storage permission handling out of scope for this offline prototype).
/// Instead this screen lists sample "recently shared" files — the same
/// list a real WhatsApp shared-files view would show — and scans whichever
/// one the user taps through the real [ProtectRepository] flow.
class SharedFileScanScreen extends StatefulWidget {
  const SharedFileScanScreen({super.key});

  @override
  State<SharedFileScanScreen> createState() => _SharedFileScanScreenState();
}

class _SampleFile {
  final String name;
  final String sizeLabel;
  final IconData icon;
  const _SampleFile(this.name, this.sizeLabel, this.icon);
}

const _sampleFiles = [
  _SampleFile("Invoice_July2026.pdf", "220 KB", Icons.picture_as_pdf_outlined),
  _SampleFile("Family_Photo.jpg.apk", "4.1 MB", Icons.insert_drive_file_outlined),
  _SampleFile("Meeting_Notes.docx", "58 KB", Icons.description_outlined),
];

class _SharedFileScanScreenState extends State<SharedFileScanScreen> {
  String? _scanningFile;

  Future<void> _scan(_SampleFile file) async {
    setState(() => _scanningFile = file.name);
    final finding = await RepositoryProvider.protect.scanSharedFile(file.name, context.appState.scenario);
    if (!mounted) return;
    setState(() => _scanningFile = null);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ScanResultScreen(finding: finding)));
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Shared-file scan", "فحص الملفات المشتركة")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              context.t(const Bi("Files recently shared with you (demo sample):", "الملفات التي تمت مشاركتها معك مؤخرًا (عينة تجريبية):")),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final file in _sampleFiles)
            Card(
              child: ListTile(
                leading: Icon(file.icon),
                title: Text(file.name),
                subtitle: Text(file.sizeLabel),
                trailing: _scanningFile == file.name
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : OutlinedButton(onPressed: () => _scan(file), child: Text(context.t(const Bi("Scan", "فحص")))),
              ),
            ),
        ],
      ),
    );
  }
}
