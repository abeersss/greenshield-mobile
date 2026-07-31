import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../data/repository_exceptions.dart";
import "../widgets/common_widgets.dart";

/// Shared implementation behind both the "Duplicate photos" and "Similar
/// photos" screens — same interaction pattern (groups → best-photo
/// recommendation → storage estimate → selection → delete confirmation →
/// undo), different data source and copy.
class PhotoGroupsScreen extends StatefulWidget {
  final bool similar;
  const PhotoGroupsScreen({super.key, required this.similar});

  @override
  State<PhotoGroupsScreen> createState() => _PhotoGroupsScreenState();
}

class _PhotoGroupsScreenState extends State<PhotoGroupsScreen> {
  List<PhotoGroup>? _groups;
  Object? _error;
  final Map<String, Set<String>> _selected = {}; // groupId -> set of photoIds selected for deletion

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_groups == null && _error == null) _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    final scenario = context.appState.scenario;
    try {
      final groups = widget.similar
          ? await RepositoryProvider.clean.getSimilarPhotoGroups(scenario)
          : await RepositoryProvider.clean.getDuplicatePhotoGroups(scenario);
      if (!mounted) return;
      setState(() {
        _groups = groups;
        for (final g in groups) {
          _selected[g.id] = g.photos.where((p) => !p.isBest).map((p) => p.id).toSet();
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    }
  }

  Widget _errorState() {
    final error = _error;
    if (error is PermissionDeniedException) {
      return RepositoryErrorState(
        title: const Bi("Photo access needed", "الوصول إلى الصور مطلوب"),
        body: const Bi(
          "GreenShield needs permission to see your photos to find duplicates. No photo ever leaves this device.",
          "يحتاج GreenShield إلى إذن للوصول إلى صورك للعثور على المكررات. لا تغادر أي صورة هذا الجهاز أبدًا.",
        ),
        onRetry: _load,
      );
    }
    if (error is LimitedAccessException) {
      return RepositoryErrorState(
        title: const Bi("Limited photo access", "وصول محدود للصور"),
        body: const Bi(
          "Only some photos were selected for GreenShield to access. Results below only cover those.",
          "تم اختيار بعض الصور فقط لمنح GreenShield الوصول إليها. تغطي النتائج أدناه تلك الصور فقط.",
        ),
        onRetry: _load,
      );
    }
    return RepositoryErrorState(
      title: const Bi("Couldn't scan photos", "تعذّر فحص الصور"),
      body: const Bi(
        "Something went wrong while scanning your photo library. Please try again.",
        "حدث خطأ أثناء فحص مكتبة الصور. يرجى المحاولة مرة أخرى.",
      ),
      onRetry: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.similar ? context.t(const Bi("Similar photos", "صور متشابهة")) : context.t(const Bi("Duplicate photos", "الصور المكررة"));
    return GsSubScaffold(
      title: title,
      actions: const [],
      body: _error != null
          ? _errorState()
          : _groups == null
          ? const LoadingList()
          : _groups!.isEmpty
              ? _EmptyState(similar: widget.similar)
              : ListView(
                  padding: const EdgeInsets.all(12),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      child: Text(
                        context.t(const Bi(
                          "Photos are compared entirely on this device (simulated). The recommended photo in each group is pre-selected to keep.",
                          "تتم مقارنة الصور بالكامل على هذا الجهاز (محاكاة). الصورة الموصى بها في كل مجموعة مُحددة مسبقًا للاحتفاظ بها.",
                        )),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    for (final group in _groups!) _GroupCard(
                          group: group,
                          selected: _selected[group.id] ?? {},
                          onToggle: (photoId) => setState(() {
                            final s = _selected[group.id] ?? {};
                            if (s.contains(photoId)) {
                              s.remove(photoId);
                            } else {
                              s.add(photoId);
                            }
                            _selected[group.id] = s;
                          }),
                          onDelete: () => _confirmDelete(group),
                        ),
                  ],
                ),
    );
  }

  Future<void> _confirmDelete(PhotoGroup group) async {
    final selectedIds = _selected[group.id] ?? {};
    if (selectedIds.isEmpty) {
      showInfoDialog(context,
          title: context.t(const Bi("Nothing selected", "لم يتم تحديد شيء")),
          body: context.t(const Bi("Select at least one photo to delete in this group.", "حدد صورة واحدة على الأقل للحذف في هذه المجموعة.")));
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: context.t(const Bi("Delete these items?", "هل تريد حذف هذه العناصر؟")),
      body: context.t(Bi(
        "${selectedIds.length} photo(s) will be deleted. This action can be undone from Recently Deleted for a limited time. Nothing is deleted automatically without your confirmation. (Simulated — no real files are touched.)",
        "سيتم حذف ${selectedIds.length} صورة. يمكن التراجع عن هذا الإجراء من \"المحذوفات مؤخراً\" لفترة محدودة. لا يتم حذف أي شيء تلقائياً دون تأكيدك. (محاكاة — لا يتم لمس أي ملفات حقيقية.)",
      )),
      confirmLabel: context.t(const Bi("Delete", "حذف")),
      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    final removedIndex = _groups!.indexOf(group);
    setState(() => _groups!.remove(group));
    showUndoSnackBar(
      context,
      message: context.t(Bi("${selectedIds.length} photo(s) deleted (simulated)", "تم حذف ${selectedIds.length} صورة (محاكاة)")),
      undoLabel: context.t(const Bi("Undo", "تراجع")),
      onUndo: () {
        if (!mounted) return;
        setState(() => _groups!.insert(removedIndex.clamp(0, _groups!.length), group));
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  final PhotoGroup group;
  final Set<String> selected;
  final ValueChanged<String> onToggle;
  final VoidCallback onDelete;
  const _GroupCard({required this.group, required this.selected, required this.onToggle, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(context.t(Bi("Group of ${group.photos.length}", "مجموعة من ${group.photos.length}")), style: Theme.of(context).textTheme.titleSmall)),
              Chip(label: Text(context.t(Bi("Save ~${group.estimatedSavings}", "توفير ~${group.estimatedSavings}"))), visualDensity: VisualDensity.compact),
            ],
          ),
          const SizedBox(height: 8),
          for (final photo in group.photos)
            CheckboxListTile(
              value: selected.contains(photo.id),
              onChanged: photo.isBest ? null : (_) => onToggle(photo.id),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              secondary: Icon(Icons.image_outlined, color: photo.isBest ? Theme.of(context).colorScheme.primary : null),
              title: Text(photo.label, style: TextStyle(fontWeight: photo.isBest ? FontWeight.bold : FontWeight.normal)),
              subtitle: Text(photo.isBest
                  ? context.t(Bi("${photo.sizeLabel} · Recommended to keep", "${photo.sizeLabel} · موصى بالاحتفاظ بها"))
                  : photo.sizeLabel),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline),
              label: Text(context.t(const Bi("Delete selected", "حذف المحدد"))),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool similar;
  const _EmptyState({required this.similar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle_outline, size: 48),
            const SizedBox(height: 12),
            Text(
              similar
                  ? context.t(const Bi("No similar photos found in this scenario", "لا توجد صور متشابهة في هذا السيناريو"))
                  : context.t(const Bi("No duplicate photos found in this scenario", "لا توجد صور مكررة في هذا السيناريو")),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed("/demo-scenarios"),
              child: Text(context.t(const Bi("Try another demo scenario", "جرّب سيناريو تجريبيًا آخر"))),
            ),
          ],
        ),
      ),
    );
  }
}
