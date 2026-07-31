import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

/// The generic "Scan Result" screen — every scanner in the Protect tab and
/// the WhatsApp suspicious-link checker route here with a [ScanFinding].
/// Always shows risk level, confidence, evidence, redirects, domain
/// signals, and a recommended action, with a [SimulatedTag] and the page
/// title itself making clear this is demo output — requirement 5/6 from
/// the prototype brief (never a bare, unexplained verdict; never framed as
/// a real antivirus claim).
class ScanResultScreen extends StatelessWidget {
  final ScanFinding finding;
  const ScanResultScreen({super.key, required this.finding});

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Scan result", "نتيجة الفحص")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (finding.isSimulated) Row(children: [const SimulatedTag(), const Spacer()]),
                const SizedBox(height: 8),
                Text(context.t(finding.title), style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(spacing: 8, runSpacing: 8, children: [RiskChip(risk: finding.risk), ConfidenceChip(confidence: finding.confidence)]),
              ],
            ),
          ),
          if (finding.evidence.isNotEmpty)
            SectionCard(
              title: context.t(const Bi("Evidence", "الأدلة")),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final e in finding.evidence) _BulletLine(text: context.t(e))],
              ),
            ),
          if (finding.redirects.isNotEmpty)
            SectionCard(
              title: context.t(const Bi("Redirects", "عمليات إعادة التوجيه")),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final r in finding.redirects) _BulletLine(icon: Icons.arrow_forward, text: context.t(r))],
              ),
            ),
          if (finding.domainSignals.isNotEmpty)
            SectionCard(
              title: context.t(const Bi("Domain signals", "مؤشرات النطاق")),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final d in finding.domainSignals) _BulletLine(icon: Icons.dns_outlined, text: context.t(d))],
              ),
            ),
          SectionCard(
            title: context.t(const Bi("Recommended action", "الإجراء الموصى به")),
            child: Text(context.t(finding.recommendedAction)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.flag_outlined),
                    label: Text(context.t(const Bi("Report this", "الإبلاغ عن هذا"))),
                    onPressed: () => Navigator.of(context).pushNamed("/report", arguments: finding),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst || r.settings.name == "/home"),
                    child: Text(context.t(const Bi("Done", "تم"))),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BulletLine extends StatelessWidget {
  final String text;
  final IconData icon;
  const _BulletLine({required this.text, this.icon = Icons.fiber_manual_record});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 3), child: Icon(icon, size: icon == Icons.fiber_manual_record ? 8 : 16)),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
