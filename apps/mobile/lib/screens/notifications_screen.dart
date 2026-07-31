import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<NotificationItem>? _items;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_items == null) _load();
  }

  Future<void> _load() async {
    final items = await RepositoryProvider.notifications.getNotifications(context.appState.scenario);
    if (!mounted) return;
    setState(() => _items = items);
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Notifications", "الإشعارات")),
      body: _items == null
          ? const LoadingList()
          : _items!.isEmpty
              ? Center(child: Text(context.t(const Bi("No notifications", "لا توجد إشعارات"))))
              : ListView(
                  padding: const EdgeInsets.all(8),
                  children: [
                    for (final n in _items!)
                      Card(
                        child: ListTile(
                          leading: RiskChip(risk: n.severity),
                          title: Text(context.t(n.title)),
                          subtitle: Text(context.t(n.body)),
                          trailing: Text(n.timeLabel, style: Theme.of(context).textTheme.bodySmall),
                          onTap: () => showInfoDialog(context, title: context.t(n.title), body: "${context.t(n.body)}\n\n${n.timeLabel}"),
                        ),
                      ),
                  ],
                ),
    );
  }
}
