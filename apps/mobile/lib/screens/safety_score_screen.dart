import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";

class SafetyScoreScreen extends StatefulWidget {
  const SafetyScoreScreen({super.key});

  @override
  State<SafetyScoreScreen> createState() => _SafetyScoreScreenState();
}

class _SafetyScoreScreenState extends State<SafetyScoreScreen> {
  int? _score;
  List<SafetyScoreBreakdownItem>? _breakdown;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_score == null) _load();
  }

  Future<void> _load() async {
    final scenario = context.appState.scenario;
    final results = await Future.wait([
      RepositoryProvider.safetyScore.getScore(scenario),
      RepositoryProvider.safetyScore.getBreakdown(scenario),
    ]);
    if (!mounted) return;
    setState(() {
      _score = results[0] as int;
      _breakdown = results[1] as List<SafetyScoreBreakdownItem>;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Safety score explained", "شرح درجة الأمان")),
      body: _score == null
          ? const LoadingList()
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                SectionCard(
                  child: Column(
                    children: [
                      Row(children: [const SimulatedTag(), const Spacer()]),
                      const SizedBox(height: 8),
                      Text("$_score / 100", style: Theme.of(context).textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        context.t(const Bi(
                          "This score is a simulated summary of everything below — it does not come from scanning a real device.",
                          "هذه الدرجة ملخص محاكاة لكل ما هو أدناه — لا تأتي من فحص جهاز حقيقي.",
                        )),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: context.t(const Bi("Breakdown", "التفاصيل")),
                  child: Column(
                    children: [
                      for (final item in _breakdown!)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [Text(context.t(item.label)), Text("${item.points}/${item.maxPoints}")],
                              ),
                              const SizedBox(height: 4),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(value: item.points / item.maxPoints, minHeight: 6),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                SectionCard(
                  title: context.t(const Bi("How this would work in production", "كيف سيعمل هذا في الإصدار الفعلي")),
                  child: Text(
                    context.t(const Bi(
                      "Real scoring would combine on-device checks (duplicate/unused-app hygiene) with link/message/file analysis results and WhatsApp account security status — see docs/product/mobile-safety-score-model.md for the full model.",
                      "سيجمع الحساب الفعلي بين فحوصات الجهاز (نظافة التطبيقات المكررة/غير المستخدمة) ونتائج تحليل الروابط/الرسائل/الملفات وحالة أمان حساب واتساب — راجع نموذج درجة الأمان للتفاصيل الكاملة.",
                    )),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
    );
  }
}
