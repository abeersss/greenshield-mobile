import "package:flutter/services.dart";

import "models.dart";
import "repositories.dart";
import "repository_exceptions.dart";

/// Real implementation of [CleanRepository]. Every method calls into native
/// Android Kotlin via a platform channel — no Dart-side simulation, no
/// hard-coded results. See:
///   android-overlay/app/src/main/kotlin/.../PhotoDuplicateScanner.kt
///   android-overlay/app/src/main/kotlin/.../ContactsScanner.kt
///   android-overlay/app/src/main/kotlin/.../UsageStatsAdviser.kt
/// and android-overlay/README.md for how those native files are applied on
/// top of the Flutter-generated android/ project in CI.
///
/// The `scenario` parameter on every method is a vestige of the
/// [CleanRepository] interface shared with the demo flavor's mock
/// implementation — Real* implementations ignore it entirely. Removing it
/// from the interface is a documented follow-up (would require touching
/// every screen's call site) rather than done as a rename here.
class RealCleanRepository implements CleanRepository {
  static const _mediaChannel = MethodChannel("com.greenshield.mobile/media");
  static const _contactsChannel = MethodChannel("com.greenshield.mobile/contacts");
  static const _usageChannel = MethodChannel("com.greenshield.mobile/usage");

  @override
  Future<List<PhotoGroup>> getDuplicatePhotoGroups(DemoScenario scenario) => _scanPhotos("scanExactDuplicates");

  @override
  Future<List<PhotoGroup>> getSimilarPhotoGroups(DemoScenario scenario) => _scanPhotos("scanSimilarPhotos");

  Future<List<PhotoGroup>> _scanPhotos(String method) async {
    try {
      final raw = await _mediaChannel.invokeMethod<List<dynamic>>(method);
      return (raw ?? const [])
          .cast<Map<dynamic, dynamic>>()
          .map((g) => PhotoGroup(
                id: g["id"] as String,
                estimatedSavings: g["estimatedSavings"] as String,
                photos: (g["photos"] as List<dynamic>)
                    .cast<Map<dynamic, dynamic>>()
                    .map((p) => PhotoItem(
                          id: p["id"] as String,
                          label: p["label"] as String,
                          sizeLabel: p["sizeLabel"] as String,
                          isBest: p["isBest"] as bool? ?? false,
                        ))
                    .toList(),
              ))
          .toList();
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, "Photos & Media (READ_MEDIA_IMAGES)");
    } on MissingPluginException {
      throw const NativeFeatureUnavailableException(
        "Native photo scanning is only implemented for Android. This platform build has no MediaStore access.",
      );
    }
  }

  /// Call after the user confirms a delete in the UI — never invoked
  /// automatically. Triggers Android's supported delete-confirmation
  /// workflow (MediaStore.createDeleteRequest / a per-item intent, depending
  /// on Android version — see PhotoDuplicateScanner.kt) and returns the
  /// recalculated groups afterward, per "recalculate results after
  /// deletion".
  Future<List<PhotoGroup>> confirmDeleteAndRescan(List<String> photoIds, {required bool similar}) async {
    try {
      await _mediaChannel.invokeMethod("deletePhotos", {"photoIds": photoIds});
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, "Photos & Media (delete request)");
    }
    return _scanPhotos(similar ? "scanSimilarPhotos" : "scanExactDuplicates");
  }

  @override
  Future<List<ContactPair>> getDuplicateContacts(DemoScenario scenario) async {
    try {
      final raw = await _contactsChannel.invokeMethod<List<dynamic>>("scanDuplicateContacts");
      return (raw ?? const [])
          .cast<Map<dynamic, dynamic>>()
          .map((c) => ContactPair(
                id: c["id"] as String,
                nameA: c["nameA"] as String,
                phoneA: c["phoneA"] as String,
                nameB: c["nameB"] as String,
                phoneB: c["phoneB"] as String,
                mergePreviewNote: Bi(c["mergeNoteEn"] as String, c["mergeNoteAr"] as String),
              ))
          .toList();
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, "Contacts (READ_CONTACTS)");
    } on MissingPluginException {
      throw const NativeFeatureUnavailableException(
        "Native contact scanning is only implemented for Android. This platform build has no Contacts Provider access.",
      );
    }
  }

  /// Only called after explicit user confirmation of a specific merge
  /// candidate, per "never merge automatically". Requests WRITE_CONTACTS at
  /// this point, not before.
  Future<void> confirmMerge(String contactPairId) async {
    try {
      await _contactsChannel.invokeMethod("confirmMerge", {"pairId": contactPairId});
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, "Contacts (WRITE_CONTACTS)");
    }
  }

  @override
  Future<List<UnusedApp>> getUnusedApps(DemoScenario scenario, {int inactivityDays = 30}) => _getUnusedApps(inactivityDays);

  Future<List<UnusedApp>> _getUnusedApps(int inactivityDays) async {
    try {
      final hasAccess = await _usageChannel.invokeMethod<bool>("hasUsageAccess") ?? false;
      if (!hasAccess) {
        throw const PermissionDeniedException("Usage Access (special access setting, not a runtime permission)");
      }
      final raw = await _usageChannel.invokeMethod<List<dynamic>>("getUnusedApps", {"inactivityDays": inactivityDays});
      return (raw ?? const [])
          .cast<Map<dynamic, dynamic>>()
          .map((a) => UnusedApp(
                id: a["packageName"] as String,
                name: a["appName"] as String,
                lastUsedLabel: a["lastUsedLabel"] as String,
                storageLabel: a["storageLabel"] as String,
                permissionRisk: RiskLevel.values.byName(a["permissionRisk"] as String? ?? "safe"),
                riskyPermissions: (a["riskyPermissions"] as List<dynamic>? ?? const [])
                    .cast<Map<dynamic, dynamic>>()
                    .map((p) => Bi(p["en"] as String, p["ar"] as String))
                    .toList(),
              ))
          .toList();
    } on PlatformException catch (e) {
      throw _mapPlatformException(e, "Usage Access");
    } on MissingPluginException {
      throw const NativeFeatureUnavailableException(
        "Native usage-stats access is only implemented for Android. This platform build cannot query UsageStatsManager.",
      );
    }
  }

  /// Opens Android's real Usage Access settings screen
  /// (Settings.ACTION_USAGE_ACCESS_SETTINGS) — the special-access flow this
  /// feature must explain to the user rather than treat as an ordinary
  /// runtime permission prompt.
  Future<void> openUsageAccessSettings() => _usageChannel.invokeMethod("openUsageAccessSettings");

  /// Opens Android's real per-app uninstall screen for [packageName] —
  /// "launch the official Android uninstall screen", never a silent
  /// uninstall.
  Future<void> launchUninstall(String packageName) =>
      _usageChannel.invokeMethod("launchUninstall", {"packageName": packageName});

  Exception _mapPlatformException(PlatformException e, String permissionLabel) {
    if (e.code == "PERMISSION_DENIED") {
      return PermissionDeniedException(permissionLabel);
    }
    if (e.code == "LIMITED_ACCESS") {
      return LimitedAccessException(e.message ?? "Only limited access was granted.");
    }
    return NativeFeatureUnavailableException("${e.code}: ${e.message ?? 'unknown native error'}");
  }
}
