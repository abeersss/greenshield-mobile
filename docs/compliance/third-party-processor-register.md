# Third-Party Processor Register

Living register of every external party that processes GreenShield user data, per the Privacy-by-Design requirements in `docs/privacy/privacy-impact-assessment.md`. No processor is called in production until its row here is complete and Legal has signed off on its DPA/Terms.

| Processor | Purpose | Data sent | Commercial terms reviewed? | DPA/Terms on file? | Legal sign-off | Status |
|---|---|---|---|---|---|---|
| Google Web Risk API | URL/domain reputation for Protect module link/QR checks | URL/domain being checked only, no user identifiers | Yes — see `threat-intelligence-vendor-selection.md` | Not yet | Not yet | Recommended, not contracted |
| Have I Been Pwned API | Breach/credential-risk alerts | Email address or domain the user is checking, hashed where the API supports k-anonymity-style lookups | Yes | Not yet | Not yet | Recommended, not contracted |
| IPQualityScore | Secondary URL/phishing corroboration and fraud-pattern signals | URL/domain being checked only | Yes | Not yet | Not yet | Recommended (Sprint 3+), not contracted |
| VirusTotal (commercial API) | File-hash reputation for file-analysis service | File hash only, never the raw file content | Indicative pricing only — get formal quote | Not yet | Not yet | Deferred to Sprint 8 |
| PhishTank | Supplementary phishing-URL corroboration | URL being checked only | Yes — free, explicit commercial-use permission | N/A (public terms, no account needed) | Not yet (confirm no-warranty acceptance is acceptable for a corroborating-only signal) | Recommended, not contracted |
| Cloud hosting provider | Backend infrastructure hosting all services and data stores | All backend-held personal data, encrypted at rest and in transit | Not started | Not yet | Not yet | Pending region/entity decision (Risk R1) |
| Push-notification provider (e.g., FCM/APNs) | Delivering security alerts and reminders | Device push token, notification payload (no personal content in payload per Threat Model) | Not started | Not yet | Not yet | To be selected Sprint 2-3 |
| Apple / Google (App Store / Play Billing) | Subscription billing | Purchase/transaction receipts only | N/A — platform-mandated | Standard platform terms | N/A | Required by store policy, not optional |

## Process

1. A processor is added to this table the moment it's *proposed*, not once it's contracted — so the compliance review starts as early as possible.
2. No row moves to "Contracted" status until: commercial terms reviewed, DPA/Terms on file, and Legal sign-off recorded with a date and reviewer name.
3. Every contracted processor's actual outbound payload is covered by a schema/contract test in CI asserting only the documented "Data sent" fields are ever serialized (see Threat Model's information-disclosure mitigations).
