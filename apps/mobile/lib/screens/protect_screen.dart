import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class ProtectScreen extends StatelessWidget {
  const ProtectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // URL/QR/file safety checking lands Sprint 8, wired to
    // services/url-analysis and services/file-analysis via the API Gateway.
    return const SprintPlaceholder(
      titleAr: "فحص الروابط والملفات — قيد الإنشاء",
      titleEn: "Link & File Safety Check — Under Construction",
      plannedSprint: "Sprint 8",
    );
  }
}
