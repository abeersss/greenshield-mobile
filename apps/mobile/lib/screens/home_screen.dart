import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Mobile Safety Score dashboard lands in Sprint 6 per the roadmap, wired
    // to packages/security-core's scoring function
    // (see docs/product/mobile-safety-score-model.md). Never populate this
    // screen with a placeholder numeric score in the meantime.
    return const SprintPlaceholder(
      titleAr: "لوحة تحكم الأمان — قيد الإنشاء",
      titleEn: "Safety Dashboard — Under Construction",
      plannedSprint: "Sprint 6",
    );
  }
}
