/// Real repositories throw these instead of letting a raw
/// PlatformException/network error reach a screen unhandled. Every Real*
/// repository method must map its failure modes onto one of these so every
/// screen can show a real "permission denied" / "access limited" / "network
/// error" state — never a silent crash and never a fabricated empty-looking
/// success.
library;

/// The user has not granted (or has since revoked) the permission/special
/// access this feature needs — e.g. READ_MEDIA_IMAGES, READ_CONTACTS, or
/// Usage Access. [settingsAction] describes what tapping "Open Settings"
/// should do, when applicable.
class PermissionDeniedException implements Exception {
  final String permissionLabel;
  const PermissionDeniedException(this.permissionLabel);
  @override
  String toString() => "PermissionDeniedException($permissionLabel)";
}

/// Android granted only "limited" access (the Photo Picker / partial media
/// access flow) rather than full library access. Not an error — screens
/// should explain this rather than treat it as a failure.
class LimitedAccessException implements Exception {
  final String detail;
  const LimitedAccessException(this.detail);
  @override
  String toString() => "LimitedAccessException($detail)";
}

/// The platform channel itself failed (native crash, unexpected native
/// error, or the channel isn't implemented on this platform build at all —
/// e.g. running on Flutter Web, which has no MediaStore/ContactsProvider).
class NativeFeatureUnavailableException implements Exception {
  final String detail;
  const NativeFeatureUnavailableException(this.detail);
  @override
  String toString() => "NativeFeatureUnavailableException($detail)";
}
