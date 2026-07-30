import "package:flutter/material.dart";
import "../widgets/sprint_placeholder.dart";

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Guest mode, account sign-in, Privacy Dashboard, permission manager,
    // and accessibility settings land alongside the Authentication service
    // integration in Sprint 5.
    return const SprintPlaceholder(
      titleAr: "الملف الشخصي والإعدادات — قيد الإنشاء",
      titleEn: "Profile & Settings — Under Construction",
      plannedSprint: "Sprint 5",
    );
  }
}
