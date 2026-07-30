import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class CleanScreen extends StatelessWidget {
  const CleanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Duplicate photo/video/contact detection lands Sprints 6-7. Deletion
    // and merge actions must always route through a confirmation dialog —
    // never wire an auto-delete/auto-merge path here.
    return const SprintPlaceholder(
      titleAr: "تنظيف الصور وجهات الاتصال — قيد الإنشاء",
      titleEn: "Photo & Contact Cleaning — Under Construction",
      plannedSprint: "Sprint 6-7",
    );
  }
}
