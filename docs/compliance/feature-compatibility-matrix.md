# Feature Compatibility Matrix

**Status:** Sprint 1 draft. Supersedes the summary table in `docs/product/phase0-foundations.md` §3 with full feature-by-feature classification. Re-verify against current Apple/Google/Meta policy before each store submission.

Classification legend: **FS-A** = Fully supported on Android · **FS-I** = Fully supported on iOS · **EP** = Supported with explicit permission · **US** = Supported only through user sharing · **UC** = Supported only through user confirmation · **ED** = Educational/advisory · **NP** = Not currently technically permitted.

## Home

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| Mobile Safety Score display | FS-A | FS-I | Computed from on-device + backend signals per `docs/product/mobile-safety-score-model.md`; never a placeholder/random value |
| Storage-recoverable estimate | FS-A (EP: media) | FS-I (EP: PhotoKit) | Derived only from scans the user has actually run |
| Recommended next action | FS-A | FS-I | Rule-based, tied to actual detection state, not generic marketing copy |

## Clean

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| Exact duplicate photo (cryptographic hash) | FS-A (EP) | FS-I (EP) | On-device SHA-256 over pixel data, not file bytes, to survive re-encoding |
| Similar photo (perceptual hash) | FS-A (EP) | FS-I (EP) | On-device pHash/dHash; cloud model only if user opts in |
| Duplicate/similar video | FS-A (EP) | FS-I (EP) | Frame-sampled hashing |
| Blurry photo detection | FS-A (EP) | FS-I (EP) | Local variance-of-Laplacian heuristic |
| Large file / old screenshot / downloaded media review | FS-A (EP) | FS-I (EP) | Metadata-driven, on-device |
| WhatsApp media-folder scan | FS-A (EP, scoped storage rules apply) | NP as a folder scan; **US** via Photos/share-sheet | Android scoped storage still requires SAF/MediaStore access, not raw filesystem traversal |
| Deletion of any media | UC (both) | UC (both) | System delete confirmation UI required; never silent |
| Duplicate contact detection/merge | FS-A (EP) | FS-I (EP) | Preview-before-merge always shown |
| Contact backup before change | FS-A (EP) | FS-I (EP) | Local encrypted backup, restorable |
| Unused-app list with last-used date | FS-A (EP: Usage Access) | **NP** | No iOS API exposes other apps' usage; do not attempt workarounds |
| Unused-app uninstall | UC (system uninstall dialog) | N/A | Not applicable — see iOS storage guidance instead |
| iOS storage/app-review guidance | N/A | ED | "Offload Unused Apps" + Settings deep links + user-maintained checklist |

## Protect

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| User-selected file scan | FS-A (EP) | US (share sheet / Files import) | Routed to isolated sandbox worker, never executed client-side or in main API process |
| APK static analysis | FS-A | N/A | Android-only artifact type |
| Archive inspection with zip-bomb protection | FS-A | US (if user shares an archive) | Depth/size/time limits enforced server-side |
| Full OS/other-app malware scan | **NP** (Android can only inspect files it's given/exposed metadata, not other apps' private sandboxes) | **NP** | Neither platform permits arbitrary inspection of other apps' private storage; Android's advantage is package-metadata + user-shared-file scanning, not full-app introspection |
| Root-risk indicator | FS-A (heuristic, no root needed) | N/A | Indicative only, never definitive |
| Jailbreak-risk indicator | N/A | ED (heuristic, permitted techniques only) | Indicative only |
| Developer-options / USB-debugging warning | FS-A | N/A | Android-only system surface |
| Overlay-risk indicator | FS-A (EP) | N/A | Reads Android's own overlay-permission state |
| Accessibility-service risk review | FS-A (EP, read-only listing) | N/A | GreenShield reviews what's installed; never uses Accessibility Service itself for scanning |
| Device-administrator / MDM profile review | FS-A (EP) | EP (where MDM APIs expose profile presence) | Advisory framing |
| OS patch/update status | FS-A | FS-I | Reads public system version APIs only |
| Play Protect / App Store integrity guidance | ED | ED | Advisory links/checklist, not a re-implementation of Play Protect |
| Local malicious-domain DNS filtering | EP (VPNService) | EP, contingent on Apple entitlement approval | iOS path requires Network Extension/Content Filter entitlement; compliant fallback ships regardless |
| URL/QR/link safety check | FS-A | FS-I | Core cross-platform feature, identical UX |

## WhatsApp Security

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| Continuous/automatic linked-device monitoring | **NP** | **NP** | No official third-party API from Meta |
| Scheduled reminder to manually check Linked Devices | ED | ED | Notification + deep-link/instructions |
| User-entered trusted-device registry | FS-A | FS-I | Local, encrypted at rest |
| Screenshot-based linked-device review (OCR) | US | US | User-initiated upload only; on-device OCR where feasible |
| Unlinking guidance | ED | ED | Instructional only |
| Two-step verification / recovery-email / SIM advice | ED | ED | Links to WhatsApp's own settings |
| Suspicious link/QR/file shared from WhatsApp | US | US | Standard share-sheet intent |
| WhatsApp privacy-settings checklist | UC | UC | Self-reported by user; GreenShield cannot read WhatsApp's live settings |
| Incident-response scripted flows | ED | ED | No retaliation, hacking, or surveillance guidance ever included |
| Reading WhatsApp message content/encrypted data without sharing | **NP (and out of policy scope permanently)** | **NP (and out of policy scope permanently)** | Not to be revisited absent an official Meta-authorized API |

## Report

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| Manual submission (paste/upload/share/scan/manual entry) | FS-A | FS-I | Identical cross-platform |
| Risk-level + confidence-level result | FS-A | FS-I | Always shown separately; "Unable to determine" is a valid outcome |
| Country-aware reporting-destination guidance | FS-A | FS-I | Kuwait/GCC/international at MVP; destinations configurable, legally reviewed per country before enabling |
| Submission to third party (WhatsApp, carrier, authority, etc.) | UC | UC | Never sent without explicit per-submission confirmation |

## Profile & Settings

| Feature | Android | iOS | Classification notes |
|---|---|---|---|
| Biometric app-lock | FS-A | FS-I | Local authentication frameworks only |
| Privacy dashboard (data, retention, deletion, export) | FS-A | FS-I | Required by Privacy-by-Design section of the brief |
| Guest mode | FS-A | FS-I | No account required for local-only cleaning features |
| Account sign-in (Email/Apple/Google/Passkey) | FS-A | FS-I | Apple Sign-In required on iOS per App Store Guideline 4.8 wherever another third-party sign-in is offered |
| Account/data deletion | FS-A | FS-I | Required, not optional, per privacy-by-design commitments |
