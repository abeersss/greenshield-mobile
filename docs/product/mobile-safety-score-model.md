# Mobile Safety Score — Scoring Model

**Principle:** The score must be fully explainable. Every point gained or lost must trace to a specific, named signal the user can view in "Score details." No random values, no marketing-driven adjustments, no signal that silently contributes without being listed here.

## Score range and bands

0–100, integer. Three display bands drive tone (never color alone — see Accessibility requirements):

| Band | Range | Message (EN) | Message (AR) | Color (paired with icon/label, not color-only) |
|---|---|---|---|---|
| Protected | 80–100 | "Your phone looks protected" | "يبدو أن هاتفك محمي" | Green |
| Needs attention | 50–79 | "Your phone needs attention" | "هاتفك يحتاج إلى بعض الاهتمام" | Amber |
| Action recommended | 0–49 | "Please review these items soon" | "يرجى مراجعة هذه العناصر قريباً" | Red — reserved for genuinely low scores, not routine states |

## Base state

A device that has never run any scan starts at **no score ("Not yet assessed")**, not a default numeric value — showing "72" for a phone nobody has scanned would be exactly the meaningless number the brief prohibits. The score only appears once at least the minimum signal set (OS update status + one Clean or Protect scan) has run at least once.

## Signal categories and weights

Total available points: 100, distributed across five categories. Each category's sub-signals are independently computed and summed within a capped category maximum (so one missing scan can't zero out the whole score).

| Category | Max points | Sub-signals (each explicitly listed to the user) |
|---|---|---|
| Device hygiene | 25 | OS/security-patch currency (0–10, based on how far behind the latest available patch the device is) · Screen-lock/biometric app-lock enabled for GreenShield (0–5) · Backup status where available (0–5) · Developer-options/USB-debugging off, Android only (0–5) |
| Storage & clutter | 15 | Duplicate photos/videos reviewed and resolved (0–8, scaled by % of detected duplicates the user has acted on or explicitly dismissed) · Storage headroom after recommendations (0–7) |
| App & permission posture | 20 | Unused apps reviewed, Android (0–8) / storage-guidance checklist completed, iOS (0–8) · Overlay/accessibility/device-admin risk items reviewed and none unresolved-high (0–7) · Permission-risk summary — no essential permission left in an unreviewed "risky" state (0–5) |
| Link & file safety | 20 | Suspicious links/files checked this period with no unresolved high-risk item outstanding (0–12) · Network protection enabled where available and healthy (0–8) |
| WhatsApp security | 20 | Security checklist items self-confirmed complete (0–10) · Linked-device review performed within the recommended interval with no unresolved unfamiliar-device report (0–10) |

## Explicit non-signals (things that never affect the score)

- Whether the user has a paid subscription.
- How long the user has had the app installed.
- Marketing/engagement metrics of any kind.
- Any signal not listed in the table above — adding a new signal requires updating this document first, then the implementation, never the reverse.

## Confidence vs. score

The Mobile Safety Score is distinct from the per-finding "Confidence" shown in Protect/Report results (see Module 8 of the product brief). The Score aggregates *coverage and posture*; Confidence expresses the *detection engine's certainty about a specific finding*. They are never combined into a single number.

## Explainability requirement (UI contract)

Tapping the score always opens a breakdown showing every category, its current sub-signal values, its max, and — for anything below max — the specific recommended action that would raise it. This breakdown is generated from the same computation that produced the number; it is not a separately-authored summary.

## Recompute triggers

The score recomputes when: a scan completes, a permission is granted/revoked, a checklist item is confirmed/unconfirmed, a scheduled re-check interval elapses (e.g., OS-patch currency, linked-device review recency), or the user pulls to refresh on Home. It does not recompute on a timer for its own sake, and it never decreases silently without a corresponding, visible reason in the breakdown.

## Engineering note

Implementation lives in `packages/security-core` as a pure, unit-testable scoring function taking a structured `SafetySignals` object and returning `{ total, bands, breakdown[] }`. QA's test strategy (Sprint-level) must include golden-file tests asserting the documented weights exactly, so a future refactor cannot silently drift the model away from this document.
