import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Report submission flows (paste/upload/share/scan/manual) with
    // country-aware destination guidance land Sprint 10. Submission to any
    // third party always requires explicit per-submission confirmation.
    return const SprintPlaceholder(
      titleAr: "الإبلاغ عن محتوى مشبوه — قيد الإنشاء",
      titleEn: "Report Suspicious Content — Under Construction",
      plannedSprint: "Sprint 10",
    );
  }
}
