import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";

class CleanScreen extends StatefulWidget {
  const CleanScreen({super.key});

  @override
  State<CleanScreen> createState() => _CleanScreenState();
}

class _CleanCounts {
  final int duplicatePhotos;
  final int similarPhotos;
  final int duplicateContacts;
  final int unusedApps;
  const _CleanCounts({required this.duplicatePhotos, required this.similarPhotos, required this.duplicateContacts, required this.unusedApps});
}

class _CleanScreenState extends State<CleanScreen> {
  late Future<_CleanCounts> _future;
  DemoScenario? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scenario = context.appState.scenario;
    if (_loadedFor != scenario) {
      _loadedFor = scenario;
      _future = _load(scenario);
    }
  }

  Future<_CleanCounts> _load(DemoScenario scenario) async {
    final r = await Future.wait([
      RepositoryProvider.clean.getDuplicatePhotoGroups(scenario),
      RepositoryProvider.clean.getSimilarPhotoGroups(scenario),
      RepositoryProvider.clean.getDuplicateContacts(scenario),
      RepositoryProvider.clean.getUnusedApps(scenario),
    ]);
    return _CleanCounts(
      duplicatePhotos: (r[0] as List<PhotoGroup>).length,
      similarPhotos: (r[1] as List<PhotoGroup>).length,
      duplicateContacts: (r[2] as List<ContactPair>).length,
      unusedApps: (r[3] as List<UnusedApp>).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_CleanCounts>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoadingList();
        final c = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _CleanTile(icon: Icons.photo_library_outlined, title: context.t(const Bi("Duplicate photos", "الصور المكررة")), count: c.duplicatePhotos, route: "/clean/duplicate-photos"),
            _CleanTile(icon: Icons.image_search, title: context.t(const Bi("Similar photos", "صور متشابهة")), count: c.similarPhotos, route: "/clean/similar-photos"),
            _CleanTile(icon: Icons.contacts_outlined, title: context.t(const Bi("Duplicate contacts", "جهات اتصال مكررة")), count: c.duplicateContacts, route: "/clean/duplicate-contacts"),
            _CleanTile(icon: Icons.apps_outlined, title: context.t(const Bi("Unused applications", "تطبيقات غير مستخدمة")), count: c.unusedApps, route: "/clean/unused-apps"),
          ],
        );
      },
    );
  }
}

class _CleanTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final int count;
  final String route;
  const _CleanTile({required this.icon, required this.title, required this.count, required this.route});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(child: Icon(icon)),
        title: Text(title),
        subtitle: Text(count == 0 ? context.t(const Bi("Nothing found", "لم يتم العثور على شيء")) : context.t(Bi("$count found", "$count عنصر"))),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed(route),
      ),
    );
  }
}
