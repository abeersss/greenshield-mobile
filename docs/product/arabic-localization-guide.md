# Arabic Localization Guide — Sprint 1 Draft

## Scope and dialect strategy

MVP targets Modern Standard Arabic (MSA) for all interface copy and formal explanations, with a supplementary Gulf/Kuwaiti scam-terminology glossary (§4) used only by the AI assistant when recognizing or explaining scam language, never in core UI chrome. Other dialects are a post-MVP expansion (Assumption A7).

## 1. RTL layout rules

- All layout uses logical direction (`start`/`end`), never `left`/`right`, in both Flutter widget code and native modules — enforced via lint rule banning literal `left:`/`right:` padding/margin properties.
- Navigation: bottom tab order mirrors (rightmost tab in RTL = first tab conceptually), back gestures/chevrons point toward the reading-start direction.
- Cards: leading icon/badge sits at the *start* edge in both directions — meaning it visually swaps sides between English and Arabic, which is correct RTL behavior, not a bug.
- Progress bars/steppers: fill direction reverses in RTL (right-to-left fill) to match reading direction.
- Forms: label-above-field for both languages (avoids left/right label-alignment ambiguity entirely); text fields respect the field's own content direction (e.g., an email address field stays LTR internally even inside an RTL form).
- Tables: column order mirrors in RTL; numeric columns remain right-aligned by numeral convention (see §3) but the column itself flips position.
- Icons: directional icons (chevrons, arrows, send, progress) mirror per the `mirrorInRtl` list in `packages/design-system/tokens.json`; symbolic/status icons (shield, checkmark, warning triangle, clock, camera, QR) do not mirror.

## 2. Mixed Arabic/English content

- Technical terms that are commonly used in English even in Arabic UI (e.g., "APK", "VPN", "DNS", "Wi-Fi") are kept in Latin script inline, wrapped with Unicode directional isolates (`⁦...⁩`) so bidi reordering doesn't corrupt surrounding Arabic punctuation or trailing numerals.
- URLs, email addresses, and file names are always rendered LTR regardless of surrounding paragraph direction, using the same isolate technique.
- Brand name "GreenShield" may appear in Latin script within Arabic copy where it is the product's registered name; the Arabic tagline is fully translated (not transliterated) as provided by the product owner.

## 3. Numbers, dates, phone numbers, security scores

- Numerals: Western Arabic numerals (0–9) are the default across the app for consistency with international phone/date formats and to avoid ambiguity in security scores and risk percentages; this is a deliberate MVP choice (not Eastern Arabic-Indic numerals) to be revisited with user testing in Gulf markets during Phase 1 QA.
- Dates: displayed in Gregorian calendar with Arabic month names in the Arabic locale (e.g., "٣٠ يوليو ٢٠٢٦" style rendering handled by `intl`'s `ar` locale data), Gregorian/English in the English locale. Hijri calendar support is not in MVP scope but flagged for consideration in a future roadmap review.
- Phone numbers: always rendered LTR with the country code prefix preserved, regardless of surrounding text direction.
- Mobile Safety Score and risk/confidence values: always rendered as LTR numeral groups even mid-RTL-sentence, using directional isolates, per §2.

## 4. Gulf/Kuwaiti scam-terminology glossary (assistant-facing, living list)

| Term/pattern (AR) | Meaning/context | English gloss |
|---|---|---|
| "فزت بجائزة" / "لقد ربحت" | Common prize-scam opener | "You've won a prize" |
| "تحديث بيانات البنك" | Fake bank data-update phishing | "Update your bank details" |
| "رمز التحقق" طلب من طرف غير معروف | Verification-code theft pattern | "Verification code" requested by an unknown party |
| "فرصة استثمارية" مع عائد مضمون | Investment-scam pattern (guaranteed-return framing) | "Investment opportunity" with guaranteed return |
| "وظيفة من المنزل" مع رسوم مسبقة | Job-scam pattern requesting upfront fees | "Work from home job" with upfront fees |
| "شركة التوصيل" / رسوم جمركية | Fake delivery-notice/customs-fee phishing | "Delivery company" / customs fee |

This glossary is intentionally a living document maintained jointly by the Arabic Localization Specialist and Threat-Intelligence Analyst; it informs the AI assistant's *explanations*, not the underlying detection verdict, per the architecture's strict separation of detection result from AI explanation.

## 5. Voice and tone in Arabic

- Calm, respectful register (not overly formal/classical, not slang) — matches the brief's "trustworthy, non-alarmist" requirement.
- Avoid direct literal translation of English idioms; translate for meaning (e.g., "Your phone needs attention" → "هاتفك يحتاج إلى بعض الاهتمام", softened with "بعض" rather than a literal, harsher rendering).
- Second-person address uses the singular "أنت/هاتفك" form throughout for a personal, direct tone consistent across both languages.

## 6. QA checklist (run every sprint, per Compliance/Testing requirements)

- [ ] Every screen tested in both `ar` and `en` locales, both directions, on at least one narrow and one wide device.
- [ ] No hardcoded `left`/`right` layout properties (automated lint gate).
- [ ] Mixed-content strings (URLs, emails, technical terms) render without bidi corruption.
- [ ] Numerals, dates, and phone numbers render correctly in both locales per §3.
- [ ] Native Arabic reviewer sign-off on every new or changed string before release.
