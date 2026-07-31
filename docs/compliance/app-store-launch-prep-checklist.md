# App Store & Google Play Launch Prep Checklist

**Status:** Living document, Sprint 3. Owner-facing checklist — tracks the business/legal/account-setup items that sit outside the engineering roadmap but gate submission. Cross-referenced against the risk register in `docs/product/phase0-foundations.md` §13 and this file should be updated as each item closes.

**Monetization model (confirmed Sprint 3):** free-tier-plus-Premium subscription, exactly as scoped in `phase0-foundations.md` §5. This was reconsidered and explicitly reaffirmed this sprint — see `docs/product/sprint-log.md`'s Sprint 3 entry.

## 1. Legal/business — start these first, longest lead times

| Item | Why it blocks everything else | Status |
|---|---|---|
| Confirm the entity that will own the store accounts (individual "Dr. Abeer Saleh Alshammari" vs. a registered "Green Trust AI" company) | Risk R1. Every account below (Apple, Google, IAP/Play Billing merchant) is opened under this entity's name; changing it later means re-doing account setup | **Open — blocks the rest of this checklist** |
| Trademark clearance on "GreenShield" | Risk R2. Public store listing makes the name public; cheaper to check before than to rename after | Open |
| Privacy policy + Terms of Service hosted at a real URL | Both stores require a live URL at submission; source material already exists in `docs/privacy/privacy-impact-assessment.md` | Open — drafting not started |
| Support email/contact and a landing page | Both stores ask for a support contact; a landing page is not strictly required but expected | Open |

## 2. Developer accounts

| Item | Cost | Notes |
|---|---|---|
| Apple Developer Program | $99/year | Individual enrollment: Apple ID + government ID. Organization enrollment: additionally needs a D-U-N-S number (free from Dun & Bradstreet, budget 1–2 weeks) |
| Google Play Console | $25 one-time | Standard registration fee, unchanged as of this writing |
| **Google Android Developer Verification** | Varies by account type | **Time-sensitive.** New requirement (name, address, phone, email, government ID/D-U-N-S depending on account type) for anyone publishing apps that run on certified Android devices — not limited to Play distribution. Early access started October 2025; full enforcement targeted **September 2026**. Recommend registering in the next few weeks rather than waiting on the entity decision, since this is about publishing at all, not about monetization. |

## 3. Payments (required even though the base app is free, because Premium exists)

| Item | Notes |
|---|---|
| App Store Connect banking & tax info | Required before In-App Purchase can go live, even for a free-download app with a paid tier |
| Google Play Console Merchant account | Same requirement for Play Billing |
| No separate payment processor | Per Risk R18 (`phase0-foundations.md` §13), all subscription billing goes through Apple's/Google's own in-app purchase systems exclusively — required by store policy. No Stripe/PayPal integration needed. |

## 4. Hardware/tooling

| Item | Notes |
|---|---|
| Mac requirement | Xcode (needed to build/submit the iOS app) only runs on macOS — this is unavoidable. Options, in order of recommendation for this project: (1) GitHub Actions macOS runner, wired into the existing CI pipeline, no physical Mac needed for builds; (2) rent a cloud Mac (MacinCloud, MacStadium) for occasional hands-on Xcode/TestFlight work; (3) buy a Mac mini (~$599+) if frequent hands-on iOS debugging is expected. |
| Real iPhone | Not required to build, but useful for QA once permission flows (Photos/Contacts/Camera) are being tested — simulator behavior differs from real devices there. Not urgent yet. |
| Real Android device | Any Android phone works when Android-side QA starts; no special requirement. |

## 5. Not blocking engineering work

None of the above blocks continued development — Sprints 3+ proceed regardless. This checklist exists so the business-side items progress in parallel rather than becoming a surprise at submission time.
