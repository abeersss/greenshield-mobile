import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class WhatsAppSecurityScreen extends StatelessWidget {
  const WhatsAppSecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // WhatsApp Security Center lands Sprint 9: manual linked-device review,
    // trusted-device registry, checklist, incident-assistant flows. This
    // screen must never claim or attempt continuous/automatic WhatsApp
    // monitoring — see docs/compliance/feature-compatibility-matrix.md.
    return const SprintPlaceholder(
      titleAr: "مركز أمان واتساب — قيد الإنشاء",
      titleEn: "WhatsApp Security Center — Under Construction",
      plannedSprint: "Sprint 9",
    );
  }
}
