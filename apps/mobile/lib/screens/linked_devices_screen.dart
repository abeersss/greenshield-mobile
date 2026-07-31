import "package:flutter/material.dart";
import "../data/models.dart";
import "../data/repositories.dart";
import "../widgets/common_widgets.dart";

class LinkedDevicesScreen extends StatefulWidget {
  const LinkedDevicesScreen({super.key});

  @override
  State<LinkedDevicesScreen> createState() => _LinkedDevicesScreenState();
}

class _LinkedDevicesScreenState extends State<LinkedDevicesScreen> {
  List<LinkedDevice>? _devices;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_devices == null) _load();
  }

  Future<void> _load() async {
    final devices = await RepositoryProvider.whatsApp.getLinkedDevices(context.appState.scenario);
    if (!mounted) return;
    setState(() => _devices = devices);
  }

  @override
  Widget build(BuildContext context) {
    return GsSubScaffold(
      title: context.t(const Bi("Linked devices", "الأجهزة المرتبطة")),
      body: _devices == null
          ? const LoadingList()
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(
                    context.t(const Bi(
                      "Confirm you recognize every device below. Remove anything you don't.",
                      "تأكد من أنك تتعرف على كل جهاز أدناه. أزل أي جهاز لا تتعرف عليه.",
                    )),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                for (final device in _devices!)
                  Card(
                    color: device.isTrusted ? null : Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.35),
                    child: ListTile(
                      leading: Icon(Icons.devices_other, color: device.isTrusted ? null : Theme.of(context).colorScheme.error),
                      title: Text(device.name),
                      subtitle: Text("${context.t(device.location)} · ${device.lastActiveLabel}"),
                      trailing: device.isTrusted
                          ? Chip(label: Text(context.t(const Bi("Trusted", "موثوق"))), visualDensity: VisualDensity.compact)
                          : OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
                              onPressed: () => _removeDevice(device),
                              child: Text(context.t(const Bi("Not me — remove", "ليس أنا — إزالة"))),
                            ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _removeDevice(LinkedDevice device) async {
    final confirmed = await showConfirmDialog(
      context,
      title: context.t(const Bi("Remove this device?", "هل تريد إزالة هذا الجهاز؟")),
      body: context.t(const Bi(
        "This will log the device out of WhatsApp Web/Desktop (simulated). Do this immediately if you don't recognize it, then enable two-step verification.",
        "سيؤدي هذا إلى تسجيل خروج الجهاز من واتساب ويب/سطح المكتب (محاكاة). قم بذلك فورًا إذا كنت لا تتعرف عليه، ثم فعّل التحقق بخطوتين.",
      )),
      confirmLabel: context.t(const Bi("Remove", "إزالة")),
      cancelLabel: context.t(const Bi("Cancel", "إلغاء")),
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _devices!.remove(device));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.t(const Bi("Device removed (simulated)", "تمت إزالة الجهاز (محاكاة)")))),
    );
  }
}
