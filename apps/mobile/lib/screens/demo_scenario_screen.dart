import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class DemoScenarioScreen extends StatelessWidget {
  const DemoScenarioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.appState;
    return GsSubScaffold(
      title: context.t(const Bi("Demo scenario selector", "اختيار سيناريو تجريبي")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Text(
              context.t(const Bi(
                "Pick a scenario to re-populate every screen (Home, Clean, Protect, WhatsApp Security) with a matching set of simulated results.",
                "اختر سيناريو لإعادة تعبئة كل الشاشات (الرئيسية، تنظيف، حماية، أمان واتساب) بمجموعة نتائج محاكاة مطابقة.",
              )),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final scenario in DemoScenario.values)
            Card(
              child: RadioListTile<DemoScenario>(
                value: scenario,
                groupValue: state.scenario,
                title: Text(context.t(scenario.label)),
                onChanged: (value) {
                  if (value == null) return;
                  state.setScenario(value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.t(Bi("Scenario set: ${scenario.label.en}", "تم ضبط السيناريو: ${scenario.label.ar}")))),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
