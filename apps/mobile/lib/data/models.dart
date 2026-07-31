/// Shared data models used by BOTH the `demo` flavor's Mock* repositories
/// and the `staging`/`production` flavors' Real* repositories (see
/// lib/data/repositories.dart, lib/data/real_clean_repository.dart,
/// lib/data/real_protect_repository.dart).
///
/// A value built from these models is demo/simulated content ONLY when it
/// came from a `Mock*Repository` — every `ScanFinding` carries its own
/// `isSimulated` flag for exactly this reason (`true` from Mock*, `false`
/// from Real*). See docs/product/sprint-log.md's "Sprint 4 — offline demo
/// prototype" entry for the original demo-only design, and the
/// real-Android-MVP entry for how these same shapes now carry real data too.
library;

/// A tiny bilingual string pair. Used for MOCK DATA content only (contact
/// names, file names, sms bodies, etc.) — actual app-chrome strings (button
/// labels, section titles, dialog text) go through AppLocalizations/ARB as
/// usual. This keeps demo-data authoring lightweight while still satisfying
/// "Support English LTR and Arabic RTL" for everything the user reads.
class Bi {
  final String en;
  final String ar;
  const Bi(this.en, this.ar);

  String of(String languageCode) => languageCode == "ar" ? ar : en;
}

/// The eight preset situations the product owner asked for in the demo
/// scenario selector. Selecting one re-seeds every repository's mock data
/// so the whole app (Home score, Clean tab, Protect tab, WhatsApp Security)
/// reflects a single coherent story rather than unrelated random samples.
enum DemoScenario {
  allSafe,
  suspiciousPhishingLink,
  unknownWhatsAppDevice,
  duplicatePhotosFound,
  duplicateContactsFound,
  riskyUnusedApp,
  suspiciousSms,
  potentialMaliciousFile,
}

extension DemoScenarioLabel on DemoScenario {
  Bi get label {
    switch (this) {
      case DemoScenario.allSafe:
        return const Bi("Everything is safe", "كل شيء آمن");
      case DemoScenario.suspiciousPhishingLink:
        return const Bi("Suspicious phishing link", "رابط تصيّد مشبوه");
      case DemoScenario.unknownWhatsAppDevice:
        return const Bi("Unknown WhatsApp linked device", "جهاز واتساب مرتبط غير معروف");
      case DemoScenario.duplicatePhotosFound:
        return const Bi("Duplicate photos found", "تم العثور على صور مكررة");
      case DemoScenario.duplicateContactsFound:
        return const Bi("Duplicate contacts found", "تم العثور على جهات اتصال مكررة");
      case DemoScenario.riskyUnusedApp:
        return const Bi("Risky unused application", "تطبيق غير مستخدم عالي الخطورة");
      case DemoScenario.suspiciousSms:
        return const Bi("Suspicious SMS", "رسالة نصية مشبوهة");
      case DemoScenario.potentialMaliciousFile:
        return const Bi("Potential malicious file", "ملف يُحتمل أنه ضار");
    }
  }
}

enum RiskLevel { safe, lowConcern, suspicious, high, confirmedMalicious, unableToDetermine }

enum ConfidenceLevel { low, medium, high }

/// A single simulated verdict shown on the generic Scan Result screen and
/// elsewhere. `RiskLevel.confirmedMalicious` is NEVER produced by the mock
/// repositories in this prototype (requirement: "Do not generate fake real
/// antivirus claims") — the highest severity the demo data ever reaches is
/// `high`, always paired with `isSimulated: true` and evidence the user can
/// read for themselves rather than a bare verdict.
class ScanFinding {
  final String id;
  final Bi title;
  final RiskLevel risk;
  final ConfidenceLevel confidence;
  final List<Bi> evidence;
  final List<Bi> redirects;
  final List<Bi> domainSignals;
  final Bi recommendedAction;
  final bool isSimulated;

  const ScanFinding({
    required this.id,
    required this.title,
    required this.risk,
    required this.confidence,
    this.evidence = const [],
    this.redirects = const [],
    this.domainSignals = const [],
    required this.recommendedAction,
    this.isSimulated = true,
  });
}

class PhotoItem {
  final String id;
  final String label; // e.g. "IMG_2041.jpg" — filenames aren't translated
  final String sizeLabel;
  final bool isBest;
  const PhotoItem({required this.id, required this.label, required this.sizeLabel, this.isBest = false});
}

class PhotoGroup {
  final String id;
  final List<PhotoItem> photos;
  final String estimatedSavings;
  const PhotoGroup({required this.id, required this.photos, required this.estimatedSavings});
}

class ContactPair {
  final String id;
  final String nameA;
  final String phoneA;
  final String nameB;
  final String phoneB;
  final Bi mergePreviewNote;
  const ContactPair({
    required this.id,
    required this.nameA,
    required this.phoneA,
    required this.nameB,
    required this.phoneB,
    required this.mergePreviewNote,
  });
}

class UnusedApp {
  final String id;
  final String name;
  final String lastUsedLabel;
  final String storageLabel;
  final RiskLevel permissionRisk;
  final List<Bi> riskyPermissions;
  const UnusedApp({
    required this.id,
    required this.name,
    required this.lastUsedLabel,
    required this.storageLabel,
    required this.permissionRisk,
    this.riskyPermissions = const [],
  });
}

class LinkedDevice {
  final String id;
  final String name;
  final Bi location;
  final String lastActiveLabel;
  final bool isTrusted;
  const LinkedDevice({
    required this.id,
    required this.name,
    required this.location,
    required this.lastActiveLabel,
    required this.isTrusted,
  });
}

class NotificationItem {
  final String id;
  final Bi title;
  final Bi body;
  final String timeLabel;
  final RiskLevel severity;
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.severity,
  });
}

class SafetyScoreBreakdownItem {
  final Bi label;
  final int points;
  final int maxPoints;
  const SafetyScoreBreakdownItem({required this.label, required this.points, required this.maxPoints});
}
