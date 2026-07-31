import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class ProtectScreen extends StatelessWidget {
  const ProtectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          context.t(const Bi(
            "Check links, codes, and files before you trust them.",
            "تحقق من الروابط والرموز والملفات قبل الوثوق بها.",
          )),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 12),
        _ProtectTile(icon: Icons.link, title: context.t(const Bi("URL scanner", "فاحص الروابط")), subtitle: context.t(const Bi("Paste a link to check it", "الصق رابطًا للتحقق منه")), route: "/protect/url-scanner"),
        _ProtectTile(icon: Icons.qr_code_scanner, title: context.t(const Bi("QR scanner", "فاحص رمز QR")), subtitle: context.t(const Bi("Simulate scanning a QR code", "محاكاة مسح رمز QR")), route: "/protect/qr-scanner"),
        _ProtectTile(icon: Icons.sms_outlined, title: context.t(const Bi("SMS scam analyzer", "محلل الرسائل النصية المشبوهة")), subtitle: context.t(const Bi("Paste a text message to analyze", "الصق رسالة نصية لتحليلها")), route: "/protect/sms-analyzer"),
        _ProtectTile(icon: Icons.email_outlined, title: context.t(const Bi("Email scam analyzer", "محلل رسائل البريد المشبوهة")), subtitle: context.t(const Bi("Paste an email to analyze", "الصق بريدًا إلكترونيًا لتحليله")), route: "/protect/email-analyzer"),
        _ProtectTile(icon: Icons.folder_shared_outlined, title: context.t(const Bi("Shared-file scan", "فحص الملفات المشتركة")), subtitle: context.t(const Bi("Check files shared with you", "تحقق من الملفات المشاركة معك")), route: "/protect/shared-file-scan"),
      ],
    );
  }
}

class _ProtectTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
  const _ProtectTile({required this.icon, required this.title, required this.subtitle, required this.route});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed(route),
      ),
    );
  }
}
