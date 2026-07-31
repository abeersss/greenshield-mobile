# Privacy Impact Assessment (PIA) — Sprint 1 Draft

**Scope:** GreenShield Mobile client, backend services, and the WhatsApp Security Center's screenshot-analysis feature. Prepared jointly by the Privacy Engineer and Data Protection & Legal-Risk Analyst; requires formal legal sign-off before Phase 1 code-freeze.

## 1. Data inventory

| Data category | Source | Processed where | Leaves device? | Retention |
|---|---|---|---|---|
| Photos/videos (bytes, EXIF) | Device Photos library, user-granted | On-device only, by default | No, unless cloud-analysis opt-in | Not persisted beyond hash cache; opt-in cloud copies auto-expire per retention schedule |
| Contacts (name/phone/email) | Device Contacts, user-granted | On-device only | No | Local encrypted backup, user-clearable |
| Usage-access data (Android) | System Usage Access API | On-device only | No | Not persisted beyond session |
| URLs/QR codes/files submitted for analysis | User paste/share/upload | Client → API Gateway → URL/File-Analysis service (+ sandbox worker for files) | Yes, only the specific item submitted | Quarantined object storage with automatic expiry (default 30 days, configurable, never indefinite without user consent) |
| WhatsApp Linked-Devices screenshot (optional) | User-initiated upload | On-device OCR preferred; cloud OCR only with opt-in | Only if user opts into cloud OCR | Deleted immediately after extraction unless user explicitly saves the trusted-device entry (image itself is never retained) |
| Report submissions (URL/SMS/email/etc.) | User-submitted via Report tab | API backend | Yes, after explicit per-submission confirmation | Per Data Retention Schedule; kept for audit distinct from telemetry |
| Account data (email, auth identifiers, salted bcrypt password hash for email/password accounts — never plaintext or reversibly encrypted) | Sign-in flow | Authentication service | Yes | Until account deletion request is fulfilled |
| Breach/credential lookup input (email/phone) | User-provided | Backend, forwarded to licensed breach-data provider | Yes, minimum necessary, hashed where provider supports it | Per provider contract terms, disclosed in Privacy Policy |
| Telemetry/crash/product analytics | App instrumentation | Backend, pseudonymized | Yes, pseudonymous only | Per Data Retention Schedule; never includes message bodies, image content, contact fields, or file contents |
| Subscription/billing metadata | Apple IAP / Google Play Billing | Subscriptions service | Yes (transaction receipts only) | Per platform + accounting-retention requirements |

## 2. Lawful basis and consent model

- **Local-only features** (photo/contact cleaning, usage-access review) operate on device-granted OS permissions; no separate cloud consent is needed because no data leaves the device.
- **Cloud-assisted analysis** (files, URLs, optional cloud OCR, optional cloud photo-similarity) requires a distinct, specific, opt-in consent screen naming exactly what is uploaded, layered on top of the OS permission grant. Consent is revocable at any time from the Privacy Dashboard and is recorded in the Consent Records log (timestamp, feature, version of consent text shown).
- **Reporting** requires explicit per-submission confirmation; consent to "use the Report tab" generally is not treated as consent to send any specific report.
- **Family tier** shared alerts require the affected family member's own explicit consent, not merely the account owner's — see Compliance Matrix entry.

## 3. Data minimization measures

- Photos/contacts are hashed/analyzed on-device; raw content is the exception (opt-in), not the default.
- Breach/credential lookups send only the identifier being checked, hashed where the provider's API supports it, never bundled with other profile data.
- Threat-intelligence queries send only the indicator (domain, file hash) being checked, never contextual user data.
- Telemetry is architecturally separated from personal-content pipelines (different logging path, different storage, redaction middleware at the API Gateway strips message bodies, image bytes, contact fields, and file contents before anything is logged).

## 4. Child-safety considerations

- GreenShield does not offer a dedicated child account type in MVP (Assumption A6). The Family tier is adult-managed and provides scam-protection *guidance* for children/elders, not a child-operated account or child-data collection surface.
- Age-gating on sign-up follows standard app-store requirements; no marketing is directed at children.
- If a future phase introduces child-specific accounts or data collection, this PIA must be revised and a dedicated COPPA/GDPR-K (or applicable local law) assessment completed before that feature ships — flagged as a standing gap, not silently deferred.

## 5. Cross-border data transfer

- Backend hosting region(s) to be finalized with Legal before Phase 1 code-freeze, weighing GCC data-residency expectations against practical cloud-provider availability.
- Third-party processors (threat-intelligence vendor, breach-data provider, cloud host, notification provider) are tracked in the Third-Party Processor Register (`docs/compliance/` — to be created alongside vendor selection) with their own data-transfer terms reviewed individually.

## 6. User rights implementation

| Right | Implementation |
|---|---|
| Access/export | Privacy Dashboard → "Export my data" produces a structured export of account data, consent records, and report-submission history (not cached local-only scan artifacts, which never left the device) |
| Deletion | Account deletion cascades to backend-held data within the Data Retention Schedule's deletion SLA; local app data cleared on uninstall or via in-app "Clear local data" |
| Rectification | Standard account-profile editing; contact/photo data is the user's own device data, edited via the OS |
| Objection/restriction | Granular toggles in Privacy Dashboard for cloud-analysis opt-in, analytics opt-in, and breach-monitoring opt-in, each independently revocable |

## 7. Residual risk and mitigations

- **Residual risk:** OCR extraction of a WhatsApp Linked-Devices screenshot could incidentally capture other visible content in the same image (e.g., notification previews in a status bar). **Mitigation:** OCR is scoped to the expected screen region/pattern where feasible, the image is never retained after extraction, and users are shown exactly what text was extracted before it's compared to their trusted-device list.
- **Residual risk:** A licensed threat-intelligence or breach-data vendor could itself mishandle data. **Mitigation:** vendor contracts reviewed for their own security/privacy posture before integration; documented in the Third-Party Processor Register; minimum-necessary data sent per query.

**Sign-off required from:** Privacy Engineer, Data Protection & Legal-Risk Analyst, and the product owner, before any cloud-assisted feature is enabled by default for any user cohort (it will remain opt-in regardless of sign-off timing).
