# Threat Model — Sprint 1 Draft (STRIDE)

Scope: mobile client, API Gateway, Authentication service, URL/File-Analysis services and sandbox workers, Threat-Intelligence provider-abstraction layer, WhatsApp screenshot-OCR flow, Report submission pipeline.

## Trust boundaries

1. Device ↔ API Gateway (TLS 1.2+, certificate pinning)
2. API Gateway ↔ internal services (service-mesh/internal network, mutual auth)
3. File-Analysis service ↔ sandbox workers (network-isolated, no egress)
4. Backend ↔ third-party threat-intelligence/breach providers (outbound only, minimum-necessary payload)
5. GreenShield ↔ WhatsApp (no direct integration exists; boundary is "user's own device clipboard/share-sheet/photo library")

## STRIDE analysis by component

### Mobile client

| Threat | Scenario | Mitigation |
|---|---|---|
| Spoofing | A malicious app registers itself to intercept GreenShield's share-sheet or deep-link intents | Verify intent filters/URL schemes are scoped tightly; use Android App Links / iOS Universal Links with domain verification, not loose custom schemes |
| Tampering | Repackaged/tampered APK redistributing a modified GreenShield | Signed builds, Play Integrity API / DeviceCheck attestation on sensitive backend calls |
| Repudiation | User disputes having confirmed a deletion or report submission | Local, timestamped confirmation records retained (not content, just the confirmation event) for support/dispute resolution |
| Information disclosure | Local hash cache or contact backup readable by another app or via device backup | Encrypt at rest using platform keystore/keychain-backed keys; exclude sensitive caches from unencrypted device backups |
| Denial of service | Extremely large photo library or contact list causes on-device scan to hang/crash | Chunked/background processing with progress UI, memory-bounded batch sizes, cancellable operations |
| Elevation of privilege | Attempt to use GreenShield's permissions as a vector to access data belonging to other apps | Never request permissions broader than the specific feature needs (see Permission Matrix); no `MANAGE_EXTERNAL_STORAGE` |

### API Gateway / Authentication

| Threat | Scenario | Mitigation |
|---|---|---|
| Spoofing | Credential stuffing against sign-in | Rate limiting, anomaly detection, support for passkeys/biometric reauth |
| Tampering | Request tampering (e.g., altering a report's declared risk level client-side) | Server-side re-derivation of risk/confidence from evidence; client-supplied verdicts are never trusted as authoritative |
| Repudiation | Disputed API actions | Structured audit log per request (actor, action, timestamp), redacted of personal content |
| Information disclosure | Overly verbose error messages leaking internals | Generic client-facing errors; detailed errors only in internal logs, redacted |
| Denial of service | Volumetric abuse of URL/file-analysis endpoints | Per-account and per-IP rate limits, WAF/edge protection, queue backpressure |
| Elevation of privilege | Broken object-level authorization (accessing another user's report/account data) | Strict per-request ownership checks (ASVS-aligned), automated authorization tests in CI |

### File-Analysis service & sandbox workers

| Threat | Scenario | Mitigation |
|---|---|---|
| Spoofing | N/A (internal-only component) | Mutual TLS/service identity between gateway and worker pool |
| Tampering | Malicious file attempts to escape the sandbox or write outside its scratch space | Ephemeral, single-use containers with read-only base image, no persistent volume beyond a scoped scratch dir wiped on teardown |
| Repudiation | N/A | Per-job audit log (job id, file hash, verdict, duration) without retaining file content in the log |
| Information disclosure | Analysis worker exfiltrates data via network | No network egress from workers by default (network-isolated); only the orchestrator communicates results back |
| Denial of service | Zip bomb / recursive archive / algorithmic-complexity attack | Archive-depth limits, decompressed-size caps, CPU/memory/time limits, kill-and-quarantine on limit breach |
| Elevation of privilege | Parser vulnerability leads to code execution inside the worker | Least-privilege container (non-root, seccomp/AppArmor profile, minimal syscall surface), regular dependency/parser CVE scanning, worker treated as fully compromised-by-design (contained, not trusted) |

### Threat-Intelligence provider-abstraction layer

| Threat | Scenario | Mitigation |
|---|---|---|
| Spoofing | A compromised/malicious feed injects false-negative signals for a known-bad domain | Multi-provider corroboration where feasible; provider reputation/versioning tracked; anomalous feed behavior alerts DevSecOps |
| Tampering | Cache poisoning of reputation results | Signed/verified feed ingestion where the provider supports it; TTL-bounded cache with re-validation |
| Information disclosure | Sending more than the minimum indicator (e.g., accidentally including user identifiers) to a third-party feed | Schema-enforced request payloads containing only the indicator field; contract tests in CI assert no extra fields ever serialize |
| Denial of service | Single-vendor outage stalls all URL/file checks | Provider-abstraction layer supports fallback ordering / graceful "unable to determine" degradation rather than a hard failure |
| Elevation of privilege | N/A (outbound-only relationship) | — |

### WhatsApp screenshot-OCR flow

| Threat | Scenario | Mitigation |
|---|---|---|
| Spoofing | A forged/edited screenshot is used to make an attacker's device appear on the trusted list | Treat the trusted-device registry as user-asserted, not a security control against a determined attacker; message this limitation clearly in-app |
| Tampering | N/A (single-user local data) | — |
| Repudiation | N/A | — |
| Information disclosure | Screenshot may contain more than the linked-devices list (e.g., other notification content visible at capture time) | Image is processed for extraction only and discarded immediately; never retained; cloud OCR path is opt-in and disclosed |
| Denial of service | N/A | — |
| Elevation of privilege | N/A — this flow grants no additional access to WhatsApp itself | — |

## Privacy threat modeling (LINDDUN-informed additions)

- **Linkability:** Pseudonymous telemetry must not be joinable back to personal-content events (e.g., "user X scanned file Y") — enforced by separating telemetry IDs from content-processing IDs.
- **Identifiability:** Breach/credential lookups minimize identifiers sent and avoid logging the raw identifier alongside the result.
- **Non-repudiation (privacy-negative):** Users must be able to *deny* having taken an action where appropriate (e.g., no persistent proof of exactly which scam messages a user received, beyond what's needed for the Report audit trail they explicitly created).
- **Detectability:** Analysis-request traffic patterns should not trivially reveal which specific WhatsApp contact or link a user is concerned about to network observers — TLS covers content; further traffic-analysis mitigation is out of scope for MVP but flagged for Phase 2 review.
- **Unawareness:** Addressed structurally by the Privacy Dashboard and layered consent screens (§ Privacy Impact Assessment).
- **Non-compliance:** Addressed by the Compliance Matrix and mandatory pre-submission re-verification process.

## Open items for Sprint 2

- Finalize sandbox worker runtime (gVisor/Firecracker-class isolation vs. plain container + seccomp) with DevSecOps sign-off.
- Penetration-test plan scoping (mobile client + API) to be drafted by the Penetration Tester once the API Gateway skeleton is running.
