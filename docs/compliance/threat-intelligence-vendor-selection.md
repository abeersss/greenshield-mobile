# Threat-Intelligence & Breach-Data Vendor Selection — Sprint 2 Draft

**Status:** Recommendation for the provider-abstraction layer (`services/threat-intelligence`). Pricing and terms below were verified via vendor documentation in July 2026 and must be re-verified against the vendor's current published terms before contracting — pricing pages change without notice and none of this is a signed agreement.

## Why a licensed vendor, not a free feed, for production

The brief is explicit: no free/community feed may be used in a way that violates its non-commercial terms, and no single vendor may be load-bearing. Two of the most commonly reached-for "free" options are ruled out or restricted for GreenShield specifically:

- **Google Safe Browsing API v4** is, by Google's own usage-restriction page, "for non-commercial use only (meaning 'not for sale or revenue generating purposes')" — not usable in a paid or ad-free-but-monetized commercial product like GreenShield. Google's own guidance redirects commercial users to **Web Risk API** instead.
- **URLhaus (abuse.ch)** Community API is free "under fair use principles" for non-commercial use, but its own documentation states that "use of the API by companies, networks, or individuals with commercial or for-profit needs may require a paid subscription," available via Spamhaus.
- **PhishTank** is the one clear exception: its terms explicitly state phishing "Data" (as opposed to other site "Content") is "available for commercial use without charge," with no accuracy warranty. It's usable as a free supplementary signal, not a sole source, given the explicit no-accuracy-guarantee disclaimer.

## Comparison

| Provider | Purpose | Commercial terms | Indicative pricing | Recommendation |
|---|---|---|---|---|
| **Google Web Risk API** | URL/domain threat-list matching (malware, phishing, unwanted software) | Standard pay-per-call commercial product; no non-commercial restriction found in its documentation | Free up to 100,000 `uris.search` lookups/month; then $0.50 per 1,000 calls up to 10M/month; custom pricing above that; the higher-throughput `hashes.search` local-database tier is $50 per 1,000 calls | **Primary URL/domain-reputation provider** — commercially clean, has a real free tier suitable for MVP volume, and is a direct Google product with an enterprise support path |
| **IPQualityScore Malicious URL Scanner** | URL/domain phishing & malware scanning, plus fraud-signal enrichment (useful for scam-pattern detection beyond pure URL reputation) | Commercial use is the default (paid tiers exist specifically for business use) | Free tier: 1,000 lookups/month; paid tiers start at $99/month (Startup), scaling to custom Enterprise pricing | **Secondary/fallback provider** in the abstraction layer — gives corroboration for ambiguous verdicts and adds fraud-pattern signals Web Risk doesn't cover |
| **VirusTotal (commercial API)** | File-hash reputation, multi-engine malware verdicts for `file-analysis` sandbox results | Requires a paid commercial license/subscription for business use of the API (the free public API is for individual, non-commercial research per VirusTotal's own terms) | Third-party pricing trackers place commercial API tiers roughly in the **$1,500–$4,000+/month** range depending on volume; treat as indicative only — get a quote directly | **File-hash reputation corroboration** for the file-analysis service, contracted once Sprint 8 (Protect module — URL/file checking) is scoped for real budget approval |
| **PhishTank** | Community-sourced phishing-URL corroboration | Explicitly free for commercial use, but "not warrantied in any way for accuracy" | Free | **Supplementary/tie-breaker signal only** — never the sole basis for a verdict, given the explicit no-accuracy-guarantee |
| **Have I Been Pwned API** | Breach/credential-risk alerts (email/domain exposure lookups) | Creative Commons Attribution 4.0 for breach/paste data — requires clear, visible attribution to Have I Been Pwned; prohibits use to harm victims or circumvent security; Pwned Passwords API has no licensing/attribution requirement at all | Core tier starts at $4.39/month (10 requests/min, 1 domain) scaling through Core/Pro/High-RPM tiers up to thousands of dollars/month at high request volumes | **Sole recommended breach-data provider** for the credential-risk-alert feature — cheap entry tier fits MVP scale, clear attribution requirement is a one-line UI credit, not a blocker |

## Recommended Sprint 1/2 contracting order

1. **Google Web Risk API** — contract first; it's the primary signal behind the Protect module's URL/QR/link checking (Sprint 8) and has a free tier generous enough to cover MVP beta traffic without upfront spend.
2. **Have I Been Pwned API (Core tier)** — contract alongside it; cheap, and the breach/credential-alert feature is small in scope but valuable, and requires only an attribution credit in the Privacy Dashboard / result screen.
3. **IPQualityScore** — add once Web Risk's false-positive/false-negative rate is observed in beta (per the Top-20 Risk register's R7); its free tier is enough to evaluate fit before paying.
4. **VirusTotal commercial API** — defer contracting until Sprint 8 file-analysis work is underway and real per-scan volume is known, since its cost is the most significant of the four.
5. **PhishTank** — wire in immediately at zero cost as a corroborating signal only, never a standalone verdict source.

## Provider-abstraction requirement (unchanged from Phase 0)

None of the above may become a single point of failure or truth. `services/threat-intelligence` must implement each provider behind a common interface (`checkUrl`, `checkFileHash`, `checkBreachExposure`) with: independent timeout/circuit-breaking per provider, a documented corroboration rule (e.g., "high risk" requires agreement or a sufficiently strong single-source signal, disagreement lowers confidence rather than the verdict silently picking one side), and graceful degradation to "Unable to determine" if every configured provider for a given check type is unavailable — never a fabricated verdict.

## Still required before any contract is signed

- Legal review of each vendor's Terms of Service and DPA (data processing agreement) — attribution requirements (HIBP), rate-limit/SLA terms, and data-residency implications of sending user-submitted indicators to each vendor.
- Confirmation these vendors' own subprocessors are compatible with the data-residency stance Legal sets once the hosting region (Risk R1-adjacent decision) is finalized.
- Addition of each contracted vendor to the Third-Party Processor Register (`docs/compliance/third-party-processor-register.md`) before first production call.

Sources:
- [Web Risk pricing](https://cloud.google.com/web-risk/pricing)
- [Permitted Use — Safe Browsing APIs](https://developers.google.com/safe-browsing/reference/Appropriate.Usage)
- [VirusTotal API Pricing 2026 breakdown](https://sed.sh/compare/virustotal)
- [Plans and Pricing for IPQS Fraud Detection](https://www.ipqualityscore.com/plans)
- [Have I Been Pwned: Find the Right Plan](https://haveibeenpwned.com/Subscription)
- [Have I Been Pwned: API Documentation](https://haveibeenpwned.com/api/v3)
- [URLhaus | Community API - Abuse.ch](https://urlhaus.abuse.ch/api/)
- [PhishTank > Terms of Use](https://phishtank.org/terms.php)
