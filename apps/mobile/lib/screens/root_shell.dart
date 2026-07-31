import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";
import "home_screen.dart";
import "clean_screen.dart";
import "protect_screen.dart";
import "whatsapp_security_screen.dart";
import "report_screen.dart";
import "profile_screen.dart";

/// Hosts the six primary tabs behind one shared [GsRootScaffold] so tab
/// switches are cheap state changes, not full route pushes (which would
/// otherwise stack the demo banner / app bar repeatedly).
class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  static const _titles = [
    Bi("GreenShield", "جرين شيلد"),
    Bi("Clean", "تنظيف"),
    Bi("Protect", "حماية"),
    Bi("WhatsApp Security", "أمان واتساب"),
    Bi("Report", "بلاغ"),
    Bi("Profile & Settings", "الملف الشخصي والإعدادات"),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = const [
      HomeScreen(),
      CleanScreen(),
      ProtectScreen(),
      WhatsAppSecurityScreen(),
      ReportScreen(),
      ProfileScreen(),
    ];
    return GsRootScaffold(
      currentIndex: _index,
      onTabSelected: (i) => setState(() => _index = i),
      title: context.t(_titles[_index]),
      body: IndexedStack(index: _index, children: screens),
    );
  }
}
