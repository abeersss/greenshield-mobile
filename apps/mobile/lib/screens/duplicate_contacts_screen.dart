import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../data/repository_exceptions.dart";
import "../widgets/common_widgets.dart";

class DuplicateContactsScreen extends StatefulWidget {
  const DuplicateContactsScreen({super.key});

  @override
  State<DuplicateContactsScreen> createState() => _DuplicateContactsScreenState();
}

class _DuplicateContactsScreenState extends State<DuplicateContactsScreen> {
  List<ContactPair>? _pairs;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pairs == null && _error == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final pairs = await RepositoryProvider.clean.getDuplicateContacts(context.appState.scenario);
      if (!mounted) return;
      setState(() => _pairs = pairs);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Widget _errorState() {
    if (_error is PermissionDeniedException) {
      return RepositoryErrorState(
        title: const Bi("Contacts access needed", "الوصول إلى جهات الاتصال مطلوب"),
        body: const Bi(
          "GreenShield needs permission to read your contacts to find duplicates. Nothing is changed until you confirm a merge.",
          "يحتاج GreenShield إلى إذن لقراءة جهات اتصالك للعثور على المكررات. لا يتم تغيير أي شيء حتى تؤكد الدمج.",
        ),
        onRetry: _load,
      );
    }
    return RepositoryErrorState(
      title: const Bi("Couldn't scan contacts", "تعذّر فحص جهات الاتصال"),
      body: const Bi(
        "Something went wrong while scanning your contacts. Please try again.",
        "حدث خطأ أثناء فحص جهات الاتصال. يرجى المحاولة مرة أخرى.",
      ),
      onRetry: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Duplicate contacts", "جهات اتصال مكررة")),
      body: _error != null
          ? _errorState()
          : _pairs == null
          ? const LoadingList()
          : _pairs!.isEmpty
              ? Center(child: Text(context.t(const Bi("No duplicate contacts found in this scenario", "لا توجد جهات اتصال مكررة في هذا السيناريو"))))
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [for (final pair in _pairs!) _ContactPairCard(pair: pair, onMerged: () => setState(() => _pairs!.remove(pair)))],
                ),
    );
  }
}

class _ContactPairCard extends StatelessWidget {
  final ContactPair pair;
  final VoidCallback onMerged;
  const _ContactPairCard({required this.pair, required this.onMerged});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _ContactColumn(name: pair.nameA, phone: pair.phoneA)),
              const Icon(Icons.compare_arrows, size: 20),
              Expanded(child: _ContactColumn(name: pair.nameB, phone: pair.phoneB)),
            ],
          ),
          const SizedBox(height: 10),
          Text(context.t(pair.mergePreviewNote), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: () => _showComparison(context), child: Text(context.t(const Bi("Compare", "مقارنة")))),
              const SizedBox(width: 4),
              FilledButton(onPressed: () => _merge(context), child: Text(context.t(const Bi("Merge", "دمج")))),
            ],
          ),
        ],
      ),
    );
  }

  void _showComparison(BuildContext context) {
    showInfoDialog(
      context,
      title: context.t(const Bi("Contact comparison", "مقارنة جهات الاتصال")),
      body: context.t(Bi(
        "A: ${pair.nameA} — ${pair.phoneA}\nB: ${pair.nameB} — ${pair.phoneB}\n\n${pair.mergePreviewNote.en}",
        "أ: ${pair.nameA} — ${pair.phoneA}\nب: ${pair.nameB} — ${pair.phoneB}\n\n${pair.mergePreviewNote.ar}",
      )),
    );
  }

  Future<void> _merge(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.t(const Bi("Merge these contacts?", "هل تريد دمج جهتي الاتصال؟")),
      body: context.t(const Bi(
        "A backup of both contacts is kept before merging (simulated). This action can be reviewed afterward.",
        "يتم الاحتفاظ بنسخة احتياطية من كلتا جهتي الاتصال قبل الدمج (محاكاة). يمكن مراجعة هذا الإجراء لاحقًا.",
      )),
      confirmLabel: context.t(const Bi("Merge", "دمج")),
      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
    );
    if (!confirmed) return;
    onMerged();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t(const Bi("Contacts merged (simulated, backup kept)", "تم دمج جهتي الاتصال (محاكاة، تم الاحتفاظ بنسخة احتياطية)")))),
      );
    }
  }
}

class _ContactColumn extends StatelessWidget {
  final String name;
  final String phone;
  const _ContactColumn({required this.name, required this.phone});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        Text(phone, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
