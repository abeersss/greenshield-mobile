# GreenShield Mobile — Phase 0 Foundations

**Brand family:** Green Trust AI
**Product owner:** Dr. Abeer Saleh Alshammari
**Tagline (EN):** Clean Your Phone. Protect Your Digital Life.
**Tagline (AR):** نظّف هاتفك واحمِ حياتك الرقمية
**Document status:** Living document — Phase 0 (Feasibility & Compliance)
**Prepared by:** GreenShield Product Laboratory (CPO, Mobile Security Architect, Android/iOS Engineering, Flutter Architecture, Backend/Cloud, Malware Analysis, Threat Intelligence, Privacy Engineering, Secure SDLC, App Store/Play Compliance, UX, Localization, QA, DevSecOps, Pen Testing, Legal/Data-Protection, Product Marketing)
**Last updated:** 2026-07-30

> Note on currency of policy claims: Apple, Google, and Meta/WhatsApp policies change periodically. Every compliance claim in this document is our best current understanding and is flagged in the living Compliance Register for re-verification by the App Store Compliance Specialist and Google Play Policy Specialist immediately before each submission. No feature described here should be treated as store-approved until that re-check happens.

---

## 1. Executive Product Summary

GreenShield Mobile is a bilingual (Arabic-first, English-supported) mobile trust-and-safety application for consumers, built by Green Trust AI under the direction of Dr. Abeer Saleh Alshammari. It combines four pillars that are genuinely deliverable within Apple, Google, and WhatsApp platform rules:

1. **Device cleaning** — duplicate photo/video detection, duplicate contact detection, and (Android-only) unused-app review, all with mandatory user confirmation before any change.
2. **Scam, phishing, and file-safety checking** — on request analysis of links, QR codes, and user-shared files, backed by a licensed, replaceable threat-intelligence layer.
3. **WhatsApp security guidance** — a compliant WhatsApp Security Center built entirely on user-initiated checks, official in-app settings guidance, and optional user-submitted screenshots — never on hidden access to WhatsApp's protocol, database, or linked-device list.
4. **Security literacy** — an Arabic/English AI assistant that explains findings in plain language, strictly separating what was *detected* from what the AI *explains* from what the AI *recommends*.

The product is deliberately honest about platform asymmetry. Android supports a materially deeper security feature set (file scanning, usage stats, package visibility within Play policy limits). iOS enforces app sandboxing that makes "full-device antivirus" technically impossible for any third-party app — GreenShield will never claim otherwise, and iOS messaging is framed as "Mobile Security Check" rather than "virus scan." This asymmetry is treated as a core design constraint, not a marketing inconvenience, and is surfaced to users transparently in-app.

GreenShield's competitive position is trust: a calm, non-alarmist, explainable, Arabic-first product that tells users exactly what was found, how confident the system is, and what to do next — never a black-box score or a frightening false positive.

## 2. Assumptions

These are working assumptions made to allow Phase 0 to proceed without blocking on the product owner. Each is flagged for confirmation; none is irreversible before Phase 1 code-freeze.

| # | Assumption | Rationale | Confirm by |
|---|---|---|---|
| A1 | Primary launch markets are Kuwait and GCC, with English secondary market worldwide | Matches Arabic-first brief and named reporting authorities | Phase 0 exit |
| A2 | Initial platforms are Android phones/tablets and iPhone/iPad; no separate tablet-specific redesign in MVP beyond responsive layout | Brief requires "iPad where technically appropriate" | Phase 1 design |
| A3 | Backend is a new cloud-hosted service, not integrated into any existing Green Trust AI infrastructure | No existing infra referenced in brief | Architecture sign-off |
| A4 | Company is a newly registered legal entity capable of executing Apple Developer Program and Google Play Developer accounts under Dr. Abeer Saleh Alshammari's name or a Green Trust AI corporate entity | Needed for store listing and merchant-of-record decisions | Legal review (flagged — see Risk R1) |
| A5 | No existing threat-intelligence vendor contract exists; Phase 1 will start with one commercially-licensed feed plus community-license fallback (documented in §8) | Brief mandates licensing review before integration | Vendor selection sprint |
| A6 | The product will not process children's personal data directly (no dedicated "kids mode" account type in MVP); "Family" tier is adult-managed with parental guidance content only, not child accounts | Reduces COPPA/child-data exposure; can expand later with dedicated legal review | Legal review |
| A7 | Arabic dialect scope for MVP is Modern Standard Arabic plus Gulf/Kuwaiti scam-terminology glossary; other dialects added post-MVP | Matches brief's AI assistant requirement | Localization sign-off |
| A8 | English is a full, first-class second language, not a fallback — all screens ship bilingual at MVP, not English-only-then-translated | Brief requires both LTR and RTL fully designed | UX sign-off |
| A9 | No physical office / no existing brand guidelines beyond name, tagline, and family name provided; visual identity (logo, color tokens) will be proposed by UI/UX and is provisional pending owner approval | Nothing else specified | Design review |
| A10 | "GreenShield Mobile" is a working name; formal trademark clearance has not been performed and must precede public launch | Legal/brand risk | Legal review (Risk R2) |

## 3. Android vs iOS Feasibility Matrix

Every feature is tagged with one of: **Fully supported (Android)**, **Fully supported (iOS)**, **Supported with explicit permission**, **Supported only through user sharing**, **Supported only through user confirmation**, **Educational/advisory**, **Not currently technically permitted**.

| Feature area | Android | iOS | Notes |
|---|---|---|---|
| Duplicate/similar photo detection | Fully supported, with explicit Photos permission | Supported with explicit permission (PhotoKit, incl. Limited Library) | Both on-device by default; both require user grant before any scan |
| Duplicate video detection | Fully supported, with explicit permission | Supported with explicit permission | Same as above |
| Blurry/large-file/old-screenshot review | Fully supported, with explicit permission | Supported with explicit permission | On-device heuristics |
| Photo/video deletion | Supported only through user confirmation | Supported only through user confirmation | Never automatic on either OS; iOS additionally requires the system delete confirmation sheet |
| Duplicate contact detection/merge | Fully supported, with explicit Contacts permission | Supported with explicit permission (Contacts framework) | Merge always previewed and confirmed |
| Unused-app usage stats | Fully supported, with explicit permission (Usage Access, user-granted in Settings) | Not currently technically permitted | iOS has no API exposing other apps' last-used dates to third parties |
| Unused-app listing / uninstall trigger | Supported with explicit permission (Usage Access + package-visibility rules); uninstall itself always via system uninstall dialog, user-confirmed | Not currently technically permitted | iOS cannot enumerate installed third-party apps; replaced with "Offload Unused Apps" / Settings-guidance flow (educational/advisory) |
| User-selected file scanning (share sheet) | Fully supported, with explicit permission | Supported only through user sharing | Both scan only what the user actively shares/imports |
| APK static analysis | Fully supported (Android-only capability; N/A on iOS) | Not applicable (no APK concept on iOS) | — |
| Full background/system-wide malware scanning | Fully supported *within Android's own constraints* (cannot scan other apps' private sandboxes either, but can scan shared/user files and installed-package metadata) | **Not currently technically permitted** | iOS sandboxing prevents any third-party inspection of the OS or other apps; GreenShield will never claim "iPhone virus scan" |
| Root/jailbreak-risk indication | Fully supported (indirect signal detection, no root required) | Educational/advisory (indirect signals only, no jailbreak detection guarantees, never requires jailbreak) | Detection is heuristic, not definitive, on both platforms |
| DNS/network-level malicious-domain protection | Fully supported, with explicit permission (Android VPNService API, local-only) | Supported with explicit permission (Apple Network Extension / Content Filter entitlement — subject to Apple approval) | iOS requires a special Apple-granted entitlement; not guaranteed at submission time — flagged in Compliance Register |
| URL / QR / file link-safety checking (paste, share, scan) | Fully supported | Fully supported | Identical experience both platforms; core cross-platform feature |
| WhatsApp linked-device continuous monitoring | Not currently technically permitted | Not currently technically permitted | No official third-party API exists; replaced with reminders + optional user-submitted screenshot OCR (user sharing) |
| WhatsApp message/content scanning without user action | Not currently technically permitted | Not currently technically permitted | Would require reading WhatsApp's encrypted local storage or private APIs — explicitly prohibited by brief and by WhatsApp Terms |
| WhatsApp shared link/file/QR analysis | Fully supported, via share sheet | Supported only through user sharing | User must actively share content into GreenShield |
| Accessibility-service risk review (review of what's installed, not use of Accessibility for scanning) | Fully supported (reads system-exposed accessibility-service list) | Not applicable (no equivalent system surface) | Never uses Accessibility Service itself for surveillance |
| Device-administrator / MDM profile review | Fully supported (DevicePolicyManager, read-only) | Supported with explicit permission (Configuration Profile presence check via MDM APIs where available) | Advisory framing on both |
| Biometric app-lock for GreenShield itself | Fully supported | Fully supported | Local authentication frameworks on both OSes |
| Breach/credential-risk alerts (email/phone lookup) | Fully supported, with explicit permission | Fully supported, with explicit permission | Depends on licensed breach-data provider, not device capability |
| Push security notifications | Fully supported | Fully supported | Standard notification permission |
| Cloud-assisted analysis of photos/files | Supported only through user confirmation (opt-in) | Supported only through user confirmation (opt-in) | Off by default; local-only mode always available |

## 4. WhatsApp Capability and Limitation Matrix

| Capability requested in brief | Status | Implementation approach |
|---|---|---|
| Continuous/automatic linked-device monitoring | Not currently technically permitted | Scheduled reminder notifications to manually check WhatsApp > Settings > Linked Devices; deep-link where OS allows, otherwise instructions |
| User-entered trusted-device registry | Fully supported | Local, encrypted-at-rest list the user maintains themselves inside GreenShield |
| Screenshot-based linked-device review | Supported only through user sharing | User voluntarily uploads a screenshot; on-device OCR extracts device name/last-active text; compared against the user's own trusted list; nothing sent off-device unless the user opts into cloud analysis |
| Unlinking guidance for unfamiliar devices | Educational/advisory | Step-by-step in-app instructions; GreenShield cannot unlink devices itself |
| Two-step verification / recovery email / SIM-security advice | Educational/advisory | Checklist with links to WhatsApp's own settings |
| Suspicious link/QR/file shared from WhatsApp | Supported only through user sharing | Standard share-sheet intent into GreenShield's URL/file analysis engine |
| WhatsApp privacy-settings checklist (last seen, groups, profile photo, etc.) | User-confirmed | GreenShield cannot read WhatsApp's live settings state (no API); the checklist walks the user through checking each one and lets them self-report status |
| WhatsApp security-notification setting check | User-confirmed | Same as above — advisory walkthrough, not automatic verification |
| Incident-response flows (hacked account, verification-code theft, impersonation, harassment, stolen phone, etc.) | Educational/advisory | Scripted, calm containment guidance; explicitly excludes any retaliatory, hacking, or surveillance advice |
| Reading WhatsApp message content, encrypted chat data, or contact-level activity without user sharing | **Not currently technically permitted — and out of scope by policy, not just technology** | Never implemented, regardless of future technical feasibility, unless Meta ships an official, authorized, consented API for this purpose |

## 5. MVP Scope (Phase 1)

- Bilingual (Arabic RTL / English LTR) app shell with the six-tab navigation: Home, Clean, Protect, WhatsApp Security, Report, Profile & Settings.
- Home dashboard with the documented, explainable Mobile Safety Score (see §11 System Architecture excerpt below and the dedicated Scoring Model doc to follow in Sprint 2).
- Duplicate/similar photo detection (on-device hashing + perceptual hashing), duplicate video detection, duplicate-contact detection and merge — all confirmation-gated, no auto-delete.
- Android unused-app adviser using user-granted Usage Access; iOS storage-guidance equivalent (Offload Unused Apps + Settings deep links).
- URL, QR-code, and share-sheet file/link safety checking backed by one licensed threat-intelligence provider behind a provider-abstraction layer.
- WhatsApp Security Center: manual linked-device review workflow, trusted-device registry, security checklist (user-confirmed), and the incident-assistant scripted flows.
- Report tab: manual submission of URL/SMS/email/WhatsApp message/phone number/QR/screenshot/file with Kuwait/GCC/international reporting-destination guidance.
- Local security checklist (device update status, biometric lock, basic permission review).
- Guest mode (no account required for local cleaning features) plus Email/Apple/Google sign-in for cloud-backed features.
- Free tier fully functional per the Subscription Model; Premium paywall present but store billing wired in Phase 2.
- Arabic/English AI assistant limited, in MVP, to explaining *already-computed* detection results (no free-form open verdicts).

## 6. Out-of-Scope List (MVP and beyond, unless later re-approved)

- Full iOS device/malware scanning of any kind, or any claim resembling "iPhone virus scan."
- Any continuous, automatic, or background reading of WhatsApp's linked-device list, message content, or encrypted storage.
- Root, jailbreak, or use of private/undocumented Apple or Android APIs.
- Accessibility Service usage for anything other than GreenShield's own accessibility compliance (never for scanning or surveillance).
- Automatic deletion of any photo, video, contact, message, or application without explicit per-item user confirmation.
- QUERY_ALL_PACKAGES on Android unless Google Play's core-functionality exception for security/anti-malware apps is confirmed applicable at submission time and the declaration form is approved (tracked in Compliance Register, not assumed).
- Use of free/community threat-intelligence feeds in ways that violate their non-commercial license terms.
- Selling, ad-targeting with, or third-party sharing of contacts, photos, or message content.
- Training AI/ML models on private user content without separate, explicit, revocable opt-in.
- Full web administration portal (Phase 1 ships a stub/read-only internal ops view only; full portal is Phase 2+).
- Small-business/multi-tenant features (explicitly Phase 4+ per brief).
- Any feature requiring an Apple entitlement (e.g., Network Extension/Content Filter) is scoped for Phase 2 and is contingent on Apple's approval — a compliant fallback (advisory Wi-Fi/DNS guidance) ships in MVP regardless of that outcome.

## 7. Permission Matrix

| Permission | Platform | Purpose | Essential/Optional | When requested | Data accessed | Leaves device? | Store-policy risk | Alternative without permission |
|---|---|---|---|---|---|---|---|---|
| Photos/Media (READ_MEDIA_IMAGES/VIDEO or PhotoKit) | Both | Duplicate/similar photo & video detection | Optional (Clean module) | On first "Clean" tab use | Image/video files, hashes computed on-device | No, unless user opts into cloud analysis | Low if purpose string is clear | Manual guidance only, no scanning |
| Contacts | Both | Duplicate-contact detection/merge | Optional (Clean module) | On first contact-cleanup use | Name, phone, email fields | No | Low | Manual dedup checklist only |
| Usage Access (PACKAGE_USAGE_STATS) | Android | Identify unused apps | Optional (Clean module) | On first "unused apps" use, via Settings deep link | App usage timestamps, foreground time | No | Medium — sensitive permission, requires justification in Play Console | Storage-only view without last-used sorting |
| QUERY_ALL_PACKAGES | Android | List installed apps for review | Optional, gated on policy confirmation | Only if declared use-case (anti-malware/device-search) is approved by Google | Package names, metadata | No | High — requires Play declaration form; must be re-justified each review cycle | Use targeted `<queries>` intent filters for only relevant package categories |
| Camera | Both | QR-code scanning | Optional (Report/WhatsApp Security) | On tapping "Scan QR" | Live camera frames, processed on-device, not stored | No | Low | Manual link paste |
| Storage/Files (SAF / Files picker) | Both | Scan a user-selected file | Optional (Protect module) | On "Scan a file" action | File selected by user only | No, unless cloud scan opted in | Low | N/A — action is inherently user-initiated |
| Notifications | Both | Security alerts, reminders (e.g., linked-device check) | Optional | After first relevant feature use | None beyond notification content | No | Low | In-app-only status, no push |
| Biometric/Face/Touch ID | Both | App-lock for GreenShield itself | Optional | In Settings > App Lock | Authentication result only (no biometric data leaves secure enclave) | No | Low | PIN-code fallback |
| Network/VPNService | Android | Local malicious-domain DNS filtering | Optional (Protect module) | On enabling "Network Protection" | DNS queries only, filtered against threat-intel list | Only the domain being queried, if configured for cloud-backed reputation lookups (disclosed) | Medium — VPN permission is a trust-sensitive prompt | Static safe-browsing-style link checks without a running VPN |
| Network Extension / Content Filter entitlement | iOS | Malicious-domain protection | Optional, contingent on Apple entitlement approval | On enabling "Network Protection" | DNS/traffic metadata per Apple's Content Filter API | Only for reputation lookups, disclosed | High — requires special Apple entitlement, not guaranteed | Manual Wi-Fi-safety checklist and link-only checking |
| Screen Recording/Screenshots access | N/A | Not requested | — | — | — | — | — | Linked-device review uses user-initiated upload of an existing screenshot from the Photos/Files picker, not screen capture |

Full detail (including exact API names per platform version and rejection-risk narrative) is tracked in the standalone Permission Matrix document to be produced in Sprint 1; this table is the Phase 0 summary.

## 8. High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        Client Layer                          │
│  Flutter shared app shell (nav, localization, design system) │
│  ┌───────────────────┐        ┌───────────────────┐          │
│  │ Android native     │        │ iOS native          │        │
│  │ modules (Kotlin)   │        │ modules (Swift)     │        │
│  │ - Usage Access     │        │ - PhotoKit           │       │
│  │ - Package mgmt     │        │ - Contacts           │       │
│  │ - VPNService        │        │ - Network Extension  │       │
│  │ - MediaStore/SAF    │        │ - Local Auth          │      │
│  └─────────┬───────────┘        └─────────┬───────────┘        │
│            └────────────┬────────────────┘                    │
│                Platform Channels (typed, versioned)            │
└──────────────────────────┬────────────────────────────────────┘
                           │ TLS 1.2+, cert pinning
┌──────────────────────────▼────────────────────────────────────┐
│                       API Gateway                              │
│         AuthN/Z, rate limiting, request validation              │
└───┬─────────┬─────────┬─────────┬─────────┬─────────┬─────────┘
    │         │         │         │         │         │
┌───▼──┐ ┌───▼───┐ ┌───▼────┐ ┌──▼──────┐ ┌▼────────┐ ┌▼────────┐
│Auth  │ │URL-   │ │File-   │ │Threat-  │ │Notify-  │ │Subscript│
│Svc   │ │Analysis│ │Analysis│ │Intel    │ │ications │ │ion Svc  │
│      │ │Svc     │ │Svc     │ │Svc      │ │Svc      │ │         │
└──────┘ └────────┘ └───┬────┘ └────┬────┘ └─────────┘ └─────────┘
                        │            │
              ┌─────────▼──┐   ┌─────▼─────────────┐
              │ Sandboxed   │   │ Provider-abstraction│
              │ Analysis    │   │ layer over licensed  │
              │ Workers     │   │ threat feeds (swappable)│
              │ (ephemeral, │   └──────────────────────┘
              │ no network, │
              │ resource-   │
              │ capped)     │
              └─────────────┘
              Audit & Monitoring Service (cross-cutting)
              Administrative Threat-Review Portal (internal, read-mostly in MVP)
```

Design principles baked into this architecture: local-first processing on the client wherever privacy-sensitive (photos, contacts never leave the device by default); a hard boundary between the API process and any file-analysis workload (never executed in the main process); a provider-abstraction layer so no single threat-intelligence vendor is load-bearing; and an audit/monitoring service that logs security-relevant events without ever logging message bodies, image content, or contact details.

## 9. Proposed Technology Stack

**Client:** Flutter (Dart) for shared UI, navigation, localization (ARB-based, full RTL/LTR mirroring), and orchestration logic; Kotlin for Android-specific security/usage/storage/VPNService modules; Swift for iOS-specific PhotoKit/Contacts/Network Extension/Local Authentication modules, connected via versioned platform channels (Pigeon-generated for type safety).

**Backend — recommended: TypeScript + NestJS**, compared against three alternatives:

| Option | Pros | Cons | Verdict |
|---|---|---|---|
| TypeScript + NestJS | Strong typing shared conceptually with a future admin-portal web frontend; mature dependency-injection/module system maps cleanly onto the service list in §8; large ecosystem for auth, queues, validation; easy to enforce ASVS-aligned guardrails via decorators/pipes | Node runtime requires careful handling of CPU-heavy work (must offload file analysis to workers regardless of framework) | **Selected** — best fit for team velocity, modularity, and the mandatory isolated-analysis-worker pattern |
| Python + FastAPI | Excellent for ML/AI assistant integration and data-science-heavy threat scoring; fast to prototype | Weaker large-team type discipline without extra tooling; two-language backend (Python + something else for workers) adds operational complexity | Good secondary choice for the AI-assistant/threat-scoring service specifically, not the whole backend |
| Go | Best raw performance and concurrency for the sandboxed analysis workers; small binaries, low memory footprint | Slower feature-development velocity for typical CRUD/business-logic services; smaller talent pool for a small initial team | **Adopted specifically for the sandboxed file-analysis workers**, not the API layer |
| Managed serverless (e.g., functions + managed queues) | Fast to stand up, scales automatically, less ops burden early on | Cold-start latency, vendor lock-in risk, harder to enforce the strict network/CPU/memory isolation the brief requires for malware analysis | Reconsider for notification/subscription services in Phase 2; not for file-analysis workers |

**Resulting hybrid decision:** NestJS (TypeScript) for API gateway, auth, URL-analysis orchestration, threat-intelligence abstraction, notifications, and subscriptions; Go for the ephemeral sandboxed file-analysis workers; Python/FastAPI as an optional future microservice for AI-assistant/NLP scam-language classification, called by NestJS over an internal API.

**Data stores:** PostgreSQL (primary relational data — accounts, subscriptions, audit logs, threat-intel cache), object storage with short-lived signed URLs and automatic expiry for quarantined file uploads, Redis for rate-limiting/session/queue state.

**Infrastructure:** Terraform-managed cloud infrastructure, containerized services, CI/CD with security gates (SAST, dependency/SCA scanning, secret scanning, SBOM generation, signed builds) per the brief's Secure SDLC requirements.

## 10. Main User Journeys

1. **First-run onboarding (no account required):** Language selection (Arabic default in GCC locales) → brief trust/privacy explainer → land on Home with an initial, honestly-labeled "not yet scanned" state → first feature use triggers its specific permission request with an explanation screen beforehand.
2. **Quick clean:** Home → Clean tab → grant Photos permission → duplicate/similar scan runs on-device → review grouped results with "keep best" suggestion → user selects items → confirmation dialog with reversibility note → deletion via system APIs only.
3. **Suspicious link received via WhatsApp:** User shares link from WhatsApp into GreenShield (share sheet) → URL-analysis result screen shows Risk level + Confidence separately + evidence + recommended action → optional one-tap "Report this" into the Report tab.
4. **WhatsApp linked-device concern:** WhatsApp Security Center → "Review Linked Devices" card → in-app instructions to open WhatsApp's own Linked Devices screen → user either self-confirms all devices are recognized, or reports an unfamiliar one → incident-assistant flow launches with calm, step-by-step unlinking and account-hardening guidance.
5. **Unused-app review (Android):** Protect/Clean → grant Usage Access via Settings → choose inactivity threshold → review list with storage/permission-risk context → tap an app → system uninstall dialog → confirm.
6. **Unused-app review (iOS):** Same entry point shows a clearly-labeled "Storage & App Review Guide" (not a scan) with Offload-Unused-Apps guidance and a user-maintained checklist, explaining why iOS cannot enumerate apps like Android can.
7. **Reporting a scam:** Report tab → choose content type → paste/upload/share → automated risk/confidence assessment → user reviews destination options (carrier, WhatsApp, national cybercrime authority for their country, etc.) → explicit confirmation before any submission leaves the device.
8. **Security posture check-in:** Home dashboard → Mobile Safety Score card → tap for full explanation of exactly which of the documented signals contributed to the number and why → recommended next action.

## 11. Screen Inventory

**Onboarding:** Language & region select · Privacy & permissions explainer · Guest-vs-sign-in choice · Sign-in (Email/Apple/Google) · Consent screens (cloud-analysis opt-in, analytics opt-in)

**Home:** Dashboard (Safety Score, storage-recoverable, duplicates, unused apps, links checked, last scan, WhatsApp review status, update status, backup status, permission-risk summary, recommended action) · Score explanation detail

**Clean:** Clean overview · Photo/video duplicate scan results · Similar-photo/blurry/large-file review · Side-by-side comparison · Deletion confirmation · Contact duplicate scan results · Contact merge preview · Unused-app list (Android) / Storage guidance (iOS) · Recently-deleted recovery guidance

**Protect:** Protect overview · Scan a file (share-sheet or picker) · Scan/analysis result (risk, confidence, evidence, action) · URL/QR checker · Network protection settings (VPN/DNS, Android; Content Filter, iOS-if-approved) · Device security checklist (OS update, Play Protect/App Store integrity guidance, root/jailbreak-risk indicator, developer-options/USB-debugging warning — Android)

**WhatsApp Security:** WhatsApp Security overview/status · Linked-device manual review flow · Trusted-device registry · Screenshot upload & OCR review (optional) · Security checklist · Incident-assistant flow picker and per-scenario guided scripts

**Report:** Report type picker · Submission method picker (paste/upload/share/scan/manual) · Risk & confidence result · Reporting-destination picker (provider/carrier/WhatsApp/national authority/org) · Submission confirmation

**Profile & Settings:** Account/guest status · Subscription management · Privacy dashboard (data collected, retention, deletion, export) · Permission manager · Notification preferences · Language/appearance (dark/light, text size, RTL/LTR indicator) · Accessibility settings · About/legal (Privacy Policy, Terms) · Help & support

## 12. Data-Flow Overview

- **Local-only path (default):** Photos, contacts, installed-app metadata, and Usage Access data are read, hashed/analyzed, and rendered entirely on-device. Nothing is transmitted unless the user explicitly opts into cloud-assisted analysis.
- **User-initiated inspection path:** A link, QR code, or file the user pastes/shares/uploads is sent — only that item, only on that action — to the relevant backend analysis service (URL-Analysis or File-Analysis) over TLS with certificate pinning. File-Analysis routes anything requiring execution or deep parsing into an ephemeral, network-isolated, resource-capped sandbox worker; results return through the API Gateway and the raw file is quarantined in encrypted object storage with automatic expiry, never persisted long-term.
- **Threat-intelligence path:** Backend services query the provider-abstraction layer, which fans out to one or more licensed feeds and a cache; no user-identifying data is sent to third-party threat feeds beyond the minimum indicator being checked (domain, hash), and never message content or personal files.
- **Reporting path:** Only fires after explicit user confirmation of both content and destination; a copy of the confirmed report is retained per the Data Retention Schedule for audit purposes, separate from telemetry.
- **Telemetry/analytics path:** Pseudonymous product analytics (feature usage counts, crash reports) flow separately from any personal-content path and never include message bodies, image content, contact fields, or file contents — enforced by log-redaction middleware at the API Gateway.
- **AI assistant path:** Receives structured evidence (detection-engine output only) from backend services, not raw user content directly; produces explanation and recommendation text, kept separate in the response schema from the underlying detection verdict so the client can always show "what was detected" apart from "what the AI says about it."

## 13. Top 20 Risks

| # | Risk | Category | Likelihood | Impact | Mitigation |
|---|---|---|---|---|---|
| R1 | Store account / merchant-of-record entity not yet legally finalized | Legal/Business | Medium | High | Confirm entity and Apple/Google developer account ownership before Phase 1 code-freeze |
| R2 | "GreenShield" name/trademark not cleared | Legal/Brand | Medium | Medium | Trademark search before public launch; keep "working name" framing until cleared |
| R3 | Apple rejects "Mobile Security Check" framing as still implying antivirus capability | Compliance | Medium | High | Pre-submission copy review against App Review Guidelines 2.3; maintain iOS-specific glossary of approved terms |
| R4 | QUERY_ALL_PACKAGES declaration rejected or flagged by Google Play | Compliance | Medium | High | Prefer targeted `<queries>` filters first; only request broad visibility with a documented, approved core-use-case justification |
| R5 | Network Extension / Content Filter entitlement denied by Apple | Compliance/Technical | Medium-High | Medium | Ship compliant fallback (advisory-only network guidance) in MVP regardless; treat entitlement as a Phase 2 stretch goal |
| R6 | False positives in duplicate/similarity detection cause accidental data loss perception | Product/Trust | Medium | High | Mandatory confirmation step, "keep best" default to safest choice, recently-deleted recovery guidance, extensive QA on diverse photo libraries |
| R7 | False positives/negatives in scam/phishing detection erode trust or cause harm | Product/Trust | Medium | High | Separate risk level from confidence level always; "Unable to determine" as a first-class outcome; human-reviewable feedback loop |
| R8 | Reliance on a single threat-intelligence vendor creates business and legal exposure | Vendor/Legal | Medium | High | Provider-abstraction layer from day one; contract review of commercial-use terms before integration |
| R9 | Free/community threat feeds used outside license terms | Legal | Low-Medium | High | Legal review of every feed's license before integration; documented in Third-Party Processor Register |
| R10 | User misunderstands Mobile Safety Score as a guarantee of safety | Product/Trust | Medium | Medium | Explicit "explainable score" design, always show contributing factors, avoid absolute language |
| R11 | Arabic RTL layout defects (mirrored icons, misaligned numerals, broken mixed AR/EN strings) | Engineering/UX | Medium | Medium | Dedicated RTL QA pass every sprint; native Arabic reviewer sign-off |
| R12 | Over-permission requests at onboarding cause install/opt-out drop-off or store rejection | Compliance/Product | Medium | Medium | Strict progressive-permission design; permission-purpose strings reviewed each release |
| R13 | Malicious file uploaded by a user compromises backend (zip bomb, path traversal, RCE via parser bug) | Security | Medium | Critical | Isolated ephemeral workers, resource/time/size/archive-depth limits, no direct execution in main API process |
| R14 | Secrets or API keys leak into mobile client binary or source control | Security | Low-Medium | Critical | Secret scanning in CI, server-side-only key usage, mobile app never embeds provider credentials |
| R15 | WhatsApp screenshot-OCR feature misclassified by Meta as a Terms-of-Service violation | Legal/Compliance | Low-Medium | High | Ensure feature is strictly user-initiated, no automated interaction with WhatsApp app, legal review of ToS before shipping |
| R16 | Breach/credential-lookup feature mishandles sensitive identifiers (emails/phones) | Privacy | Medium | High | Minimum necessary data, hashed lookups where the provider supports it, clear retention limits |
| R17 | Accessibility-service *review* feature is misread by Play reviewers as accessibility *misuse* | Compliance | Low-Medium | Medium | Clear in-app copy and store listing distinguishing "reviewing what's installed" from "using the service" |
| R18 | Subscription billing implementation attempts to bypass store billing rules inadvertently | Compliance | Low | High | Use IAP/Play Billing exclusively for all digital subscription paths; legal/compliance review of any external-payment mention |
| R19 | AI assistant hallucinates a verdict not backed by detection evidence | Product/Trust | Medium | High | Hard architectural separation between detection result and AI explanation; assistant only ever explains structured evidence it's given |
| R20 | Team underestimates iOS/Android feature-parity expectations, causing user confusion or store-listing accuracy complaints | Product/Marketing | Medium | Medium | Explicit in-app and store-listing disclosure of platform differences; this document as the canonical reference |

## 14. Twelve-Week Development Roadmap (Phase 0 → early Phase 1)

| Weeks | Focus | Key outputs |
|---|---|---|
| 1–2 | Phase 0 close-out | This document finalized; Feature Compatibility Matrix, App Store/Play Compliance Matrix, Permission Matrix, Privacy Impact Assessment, Threat Model drafted; legal review kicked off (entity, trademark) |
| 3 | Design foundations | Design system tokens (color, type, RTL mirroring rules), Arabic Localization Guide draft, low-fidelity prototypes for Home/Clean/WhatsApp Security |
| 4 | Architecture & repo bootstrap | Monorepo scaffolded (§15), CI/CD skeleton with security gates, Terraform baseline, API Gateway + Auth service skeleton |
| 5 | Client shell | Flutter app shell, six-tab navigation, localization pipeline (ARB, RTL/LTR), guest mode, onboarding flow |
| 6 | Clean module — photos | On-device hashing/perceptual-similarity engine (Android + iOS), permission-explainer UX, results UI, confirmation-gated deletion |
| 7 | Clean module — contacts & unused apps | Contact dedup/merge engine with Arabic-name matching, Android Usage Access flow, iOS storage-guidance equivalent |
| 8 | Protect module — URL/file checking | URL-analysis service + provider-abstraction layer (first licensed feed integrated), share-sheet intake both platforms, sandboxed file-analysis worker (Go) MVP |
| 9 | WhatsApp Security Center | Manual linked-device workflow, trusted-device registry, checklist, incident-assistant scripted flows |
| 10 | Report tab & AI assistant v1 | Report submission flows with country-aware destinations (Kuwait/GCC/international), AI assistant wired to structured detection evidence only |
| 11 | Security & compliance hardening | SAST/DAST/SCA pass, secrets/SBOM audit, privacy-log redaction verification, App Store/Play compliance self-review against the living register |
| 12 | Internal QA & beta prep | Full RTL/LTR QA pass, accessibility pass, device-matrix testing (old/new OS versions, tablets, low-memory), false-positive rate testing, go/no-go review with product owner |

## 15. Initial Repository Structure

```
greenshield-mobile/
  apps/
    mobile/
      lib/
      android/
      ios/
      test/
      integration_test/
    admin-portal/
  services/
    api-gateway/
    authentication/
    url-analysis/
    file-analysis/
    threat-intelligence/
    notifications/
    subscriptions/
  packages/
    design-system/
    localization/
    shared-models/
    security-core/
    api-client/
  infrastructure/
    terraform/
    docker/
    monitoring/
  docs/
    product/
    architecture/
    privacy/
    compliance/
    security/
    testing/
    app-store/
    google-play/
  scripts/
  .github/
    workflows/
  README.md
  SECURITY.md
  CONTRIBUTING.md
  LICENSE
  CODEOWNERS
```

This structure has been created on disk as a starting scaffold (empty directories with placeholders) alongside this document, ready for Sprint 1's first implementation commits.

---

## Compliance & Limitation Reminders (carried through every future sprint)

- iOS third-party apps cannot scan the operating system or other apps — GreenShield will never claim full-device iPhone antivirus scanning.
- GreenShield will never claim continuous or automatic access to WhatsApp's linked-device list, message content, or encrypted conversations without an official, authorized, user-consented API.
- No private/undocumented OS or WhatsApp APIs, no root/jailbreak requirement, no Accessibility Service misuse, no surveillance techniques — on either platform, ever.
- Every risk verdict shown to a user separates Risk level from Confidence level, and "malware"/"confirmed malicious" is never used without sufficient supporting evidence — "suspicious," "potential privacy risk," and "unable to determine" are first-class, equally valid outcomes.
- No photo, video, contact, message, or application is ever deleted or modified without explicit, per-item user confirmation.

*Next deliverables (Sprint 1): Feature Compatibility Matrix, full Permission Matrix, App Store & Google Play Compliance Matrix, Privacy Impact Assessment, Threat Model (STRIDE), and the exact Mobile Safety Score scoring model.*
