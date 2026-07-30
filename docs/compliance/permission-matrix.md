# Permission Matrix (Full)

**Status:** Sprint 1 — supersedes the Phase 0 summary. Every permission request in the app must trace to a row here. Progressive requesting only: no permission is requested at onboarding; each is requested the first time the specific feature is activated, preceded by an in-app explainer screen.

## Android

| Permission (exact) | Purpose | Essential/Optional | Requested when | Data accessed | Storage duration (device) | Leaves device? | Store-policy risk | Rejection risk | Alternative without permission |
|---|---|---|---|---|---|---|---|---|---|
| `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` (API 33+) / `READ_EXTERNAL_STORAGE` (legacy) | Duplicate/similar photo & video detection | Optional | First "Clean" tab use | Image/video bytes, EXIF metadata (on-device only) | Hashes cached locally until re-scan; originals never copied off-device | No (unless cloud-analysis opt-in) | Low, with clear purpose string | Low | Manual "how to find duplicates yourself" guide |
| `READ_CONTACTS`, `WRITE_CONTACTS` | Duplicate-contact detection/merge | Optional | First contact-cleanup use | Name/phone/email fields | Local encrypted backup retained until user clears it | No | Low | Medium if purpose string is generic | Manual dedup checklist |
| `PACKAGE_USAGE_STATS` (special "Usage Access" — granted via Settings, not a runtime dialog) | Identify unused apps by last-used date | Optional | First "unused apps" review | App usage timestamps, foreground duration | Not persisted beyond current session view | No | Medium — Play sensitive-permission review | Medium | Storage-only view, no usage sort |
| `QUERY_ALL_PACKAGES` | Full installed-app visibility for review/adviser | Optional, gated | Only if Play's core-use-case declaration (anti-malware/device-search category) is approved | Package names + metadata only | Not persisted | No | High — requires Play Console declaration, reviewed every release | High if use case is judged non-essential | Targeted `<queries>` manifest entries scoped to relevant package categories/intents |
| `CAMERA` | QR-code scanning | Optional | Tapping "Scan QR" | Live camera frames, processed in-memory, not saved | Not stored | No | Low | Low | Manual link paste |
| Storage Access Framework / `MANAGE_EXTERNAL_STORAGE` (avoided) | Scan a user-selected file | Optional | "Scan a file" action | Only the specific file chosen | Quarantined copy auto-expires per retention schedule if sent for analysis | Only if scanned server-side, disclosed | Low (SAF) / would be High (`MANAGE_EXTERNAL_STORAGE` — not requested) | N/A | SAF picker only; broad storage permission deliberately not requested |
| `POST_NOTIFICATIONS` (API 33+) | Security alerts, linked-device reminders | Optional | After first relevant feature use | Notification content only | N/A | No | Low | Low | In-app status only |
| `USE_BIOMETRIC` / `USE_FINGERPRINT` | App-lock for GreenShield | Optional | Settings > App Lock | Auth result only (biometric data stays in Android's secure hardware) | N/A | No | Low | Low | PIN fallback |
| `BIND_VPN_SERVICE` (via `VpnService` API) | Local malicious-domain DNS filtering | Optional | Enabling "Network Protection" | DNS queries; domain-only lookups against threat-intel list | Not persisted beyond session unless user enables history | Domain only, for reputation lookup, disclosed | Medium — sensitive trust prompt | Medium | Static link-checking without a running VPN |
| `BIND_ACCESSIBILITY_SERVICE` | **Not requested for scanning.** Only reads the system's exposed list of *other* apps holding this permission, via `AccessibilityManager` public API, for risk review | Optional | Opening the Accessibility risk-review card | List of accessibility-service-holding packages | Not persisted | No | Medium — Play requires very clear justification for any accessibility-adjacent behavior in the listing copy | Medium if copy is ambiguous | Skip the check; show generic advisory text instead |
| `DEVICE_ADMIN` (read-only query via `DevicePolicyManager`) | Device-administrator/MDM profile review | Optional | Opening the device-posture checklist | Presence/type of active device-admin policies | Not persisted | No | Low | Low | Skip the check |

## iOS

| Permission (exact API) | Purpose | Essential/Optional | Requested when | Data accessed | Storage duration (device) | Leaves device? | Store-policy risk | Rejection risk | Alternative without permission |
|---|---|---|---|---|---|---|---|---|---|
| `PHPhotoLibrary` (incl. Limited Library access) | Duplicate/similar photo & video detection | Optional | First "Clean" tab use | Selected photo/video assets (or full library if user grants full access) | Hashes cached locally | No (unless cloud-analysis opt-in) | Low, with `NSPhotoLibraryUsageDescription` clearly written | Low | N/A — feature requires this permission |
| `CNContactStore` (Contacts framework) | Duplicate-contact detection/merge | Optional | First contact-cleanup use | Name/phone/email fields | Local encrypted backup | No | Low | Low | Manual dedup checklist |
| N/A — no iOS API exists | Unused-app usage detection | — | — | — | — | — | — | — | Not requested; replaced entirely by "Offload Unused Apps" guidance and a user-maintained checklist |
| `AVCaptureDevice` (Camera) | QR-code scanning | Optional | Tapping "Scan QR" | Live camera frames, in-memory only | Not stored | No | Low | Low | Manual link paste |
| `UIDocumentPickerViewController` / Share Extension | Scan a user-shared/imported file | Optional | User shares into GreenShield or picks a file | Only the specific file | Quarantined, auto-expiring if analyzed server-side | Only if scanned server-side, disclosed | Low | Low | N/A — inherently user-initiated |
| `UNUserNotificationCenter` | Security alerts, linked-device reminders | Optional | After first relevant feature use | Notification content only | N/A | No | Low | Low | In-app-only status |
| `LAContext` (Face ID / Touch ID) | App-lock for GreenShield | Optional | Settings > App Lock | Auth result only | N/A | No | Low | Low | Passcode fallback |
| `NEFilterManager` / Content Filter provider (Network Extension entitlement) | Malicious-domain DNS/network protection | Optional, contingent on Apple entitlement approval | Enabling "Network Protection" | DNS/traffic metadata per Apple's filter API | Not persisted beyond session unless history enabled | Domain only, for reputation lookup, disclosed | High — special entitlement request to Apple, not guaranteed | High if entitlement denied | Manual Wi-Fi-safety checklist, link-only checking without an active filter |
| MDM profile presence (via `DeviceManagementClient` where available, else advisory only) | Device-posture/config-profile guidance | Optional | Opening device-posture checklist | Profile presence only, where exposed | Not persisted | No | Low | Low | Advisory checklist without programmatic check |
| Apple Sign-In (`AuthenticationServices`) | Account creation alternative | Required *if* Google/Email sign-in is also offered (App Store Guideline 4.8) | Sign-in screen | Apple-provided identifier/email (or private relay) | Per account-data retention schedule | Yes, to our auth service, disclosed in Privacy Policy | Low if implemented correctly | High if omitted while offering other third-party sign-in | N/A — required by policy once other options are offered |

## Cross-cutting rules

- No permission is bundled into a single "accept all" onboarding step.
- Every purpose string (`NSUsageDescription` on iOS, permission rationale dialogs on Android) is reviewed by the App Store Compliance Specialist and Google Play Policy Specialist before each release, not just at first submission.
- Denial or later revocation of any permission must degrade the specific feature gracefully (documented per-feature in the Feature Compatibility Matrix), never crash or block unrelated features.
- No permission listed above is a proxy for a capability this document elsewhere marks **NP** (Not currently technically permitted) — for example, `QUERY_ALL_PACKAGES` does not and cannot make WhatsApp linked-device monitoring possible.
