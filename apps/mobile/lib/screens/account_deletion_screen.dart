import "package:flutter/material.dart";
import "../data/models.dart";
import "../widgets/common_widgets.dart";

class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({super.key});

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final _confirmController = TextEditingController();
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _confirmController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Delete account", "حذف الحساب")),
      body: _done ? _buildDone(context) : _buildForm(context),
    );
  }

  Widget _buildForm(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Row(
            children: [
              Icon(Icons.warning_amber_outlined, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.t(const Bi(
                    "You're currently in Guest mode, so there's no account to delete yet. This screen shows how account deletion will work once sign-in is added.",
                    "أنت حاليًا في وضع الضيف، لذا لا يوجد حساب لحذفه بعد. توضح هذه الشاشة كيفية عمل حذف الحساب بمجرد إضافة تسجيل الدخول.",
                  )),
                ),
              ),
            ],
          ),
        ),
        SectionCard(
          title: context.t(const Bi("This would permanently remove:", "سيؤدي هذا إلى الحذف الدائم لـ:")),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("• ${context.t(const Bi("Your account profile and sign-in credentials", "ملف حسابك وبيانات تسجيل الدخول"))}"),
              Text("• ${context.t(const Bi("Saved scan history and safety score history", "سجل الفحوصات وسجل درجة الأمان المحفوظ"))}"),
              Text("• ${context.t(const Bi("Any Premium subscription record (cancel billing separately via the App/Play Store)", "أي سجل اشتراك مميز (يجب إلغاء الفوترة بشكل منفصل عبر متجر التطبيقات)"))}"),
            ],
          ),
        ),
        SectionCard(
          title: context.t(const Bi("Type DELETE to confirm", "اكتب DELETE للتأكيد")),
          child: TextField(controller: _confirmController, decoration: const InputDecoration(border: OutlineInputBorder())),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: _confirmController.text.trim().toUpperCase() == "DELETE"
                ? () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: context.t(const Bi("Delete account permanently?", "هل تريد حذف الحساب نهائيًا؟")),
                      body: context.t(const Bi("This cannot be undone (simulated — no real account exists in this demo).", "لا يمكن التراجع عن هذا (محاكاة — لا يوجد حساب حقيقي في هذا العرض التجريبي).")),
                      confirmLabel: context.t(const Bi("Delete permanently", "حذف نهائيًا")),
                      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
                      destructive: true,
                    );
                    if (confirmed) setState(() => _done = true);
                  }
                : null,
            child: Text(context.t(const Bi("Delete my account", "حذف حسابي"))),
          ),
        ),
      ],
    );
  }

  Widget _buildDone(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline, size: 56, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(context.t(const Bi("Account deletion simulated", "تمت محاكاة حذف الحساب")), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              context.t(const Bi("In production this would be processed immediately and confirmed by email.", "في الإصدار الفعلي ستتم معالجة هذا فورًا وتأكيده عبر البريد الإلكتروني.")),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst), child: Text(context.t(const Bi("Back to Home", "العودة إلى الرئيسية")))),
          ],
        ),
      ),
    );
  }
}
