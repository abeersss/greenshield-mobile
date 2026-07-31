import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.appState;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(context.t(const Bi("Guest mode", "وضع الضيف"))),
            subtitle: Text(context.t(const Bi("No account required to try this demo", "لا حاجة لحساب لتجربة هذا العرض التجريبي"))),
            trailing: OutlinedButton(
              onPressed: () => showInfoDialog(
                context,
                title: context.t(const Bi("Sign-in", "تسجيل الدخول")),
                body: context.t(const Bi(
                  "Account sign-in isn't wired up in this offline prototype yet — it arrives with the real backend integration. Guest mode works fully in the meantime.",
                  "لم يتم ربط تسجيل الدخول بعد في هذا النموذج التجريبي غير المتصل — سيتوفر مع ربط الخادم الفعلي. يعمل وضع الضيف بالكامل في هذه الأثناء.",
                )),
              ),
              child: Text(context.t(const Bi("Sign in", "تسجيل الدخول"))),
            ),
          ),
        ),
        const SizedBox(height: 8),
        _SettingsSection(
          title: context.t(const Bi("Preferences", "التفضيلات")),
          children: [
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(context.t(const Bi("Language", "اللغة"))),
              subtitle: Text(state.locale.languageCode == "ar" ? "العربية" : "English"),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => state.setLocale(state.locale.languageCode == "ar" ? const Locale("en") : const Locale("ar")),
            ),
            ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: Text(context.t(const Bi("Appearance", "المظهر"))),
              subtitle: Text(_themeLabel(context, state.themeMode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                builder: (ctx) => SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(leading: const Icon(Icons.light_mode), title: Text(context.t(const Bi("Light", "فاتح"))), onTap: () { state.setThemeMode(ThemeMode.light); Navigator.pop(ctx); }),
                      ListTile(leading: const Icon(Icons.dark_mode), title: Text(context.t(const Bi("Dark", "داكن"))), onTap: () { state.setThemeMode(ThemeMode.dark); Navigator.pop(ctx); }),
                      ListTile(leading: const Icon(Icons.brightness_auto), title: Text(context.t(const Bi("System", "النظام"))), onTap: () { state.setThemeMode(ThemeMode.system); Navigator.pop(ctx); }),
                    ],
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: Text(context.t(const Bi("Demo scenario", "سيناريو تجريبي"))),
              subtitle: Text(context.t(state.scenario.label)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pushNamed("/demo-scenarios"),
            ),
          ],
        ),
        _SettingsSection(
          title: context.t(const Bi("Privacy & security", "الخصوصية والأمان")),
          children: [
            ListTile(leading: const Icon(Icons.privacy_tip_outlined), title: Text(context.t(const Bi("Privacy dashboard", "لوحة الخصوصية"))), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).pushNamed("/privacy-dashboard")),
            ListTile(leading: const Icon(Icons.notifications_outlined), title: Text(context.t(const Bi("Notifications", "الإشعارات"))), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).pushNamed("/notifications")),
            ListTile(leading: const Icon(Icons.bar_chart_outlined), title: Text(context.t(const Bi("Safety score explained", "شرح درجة الأمان"))), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).pushNamed("/safety-score")),
          ],
        ),
        _SettingsSection(
          title: context.t(const Bi("Support", "الدعم")),
          children: [
            ListTile(leading: const Icon(Icons.help_outline), title: Text(context.t(const Bi("Help & support", "المساعدة والدعم"))), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).pushNamed("/help")),
            ListTile(leading: const Icon(Icons.delete_forever_outlined), title: Text(context.t(const Bi("Delete account", "حذف الحساب"))), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.of(context).pushNamed("/account-deletion")),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              context.t(const Bi("GreenShield — demo build 0.1.0-sprint4", "جرين شيلد — إصدار تجريبي 0.1.0-sprint4")),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ),
      ],
    );
  }

  String _themeLabel(BuildContext context, ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return context.t(const Bi("Light", "فاتح"));
      case ThemeMode.dark:
        return context.t(const Bi("Dark", "داكن"));
      case ThemeMode.system:
        return context.t(const Bi("System", "النظام"));
    }
  }
}

class _SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SettingsSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(title, style: Theme.of(context).textTheme.titleSmall)),
          Card(child: Column(children: children)),
        ],
      ),
    );
  }
}
