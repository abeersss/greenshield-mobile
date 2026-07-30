# GreenShield Mobile — Flutter client

Shared UI, navigation, localization, and orchestration logic for Android and iOS. Native security/usage/storage modules live in `android/` (Kotlin) and `ios/` (Swift), connected via platform channels — added starting Sprint 6 when the Clean module needs real device APIs.

## Sprint 1 status

- App shell with six-tab navigation (Home, Clean, Protect, WhatsApp Security, Report, Profile & Settings).
- Bilingual localization wired end-to-end (Arabic default/RTL, English/LTR) via `flutter gen-l10n`, sourced from `packages/localization/lib/l10n/*.arb` (synced into `lib/l10n/` — see `l10n.yaml`).
- Every tab shows a clearly-labeled "under construction" placeholder naming its planned sprint — no silent/fake functionality, per the project's development rules.
- Provisional design tokens from `packages/design-system/tokens.json` reflected in the app's `ThemeData` seed color.

## Run

```
flutter pub get   # also runs gen-l10n because pubspec.yaml sets generate: true
flutter analyze
flutter test
flutter run
```

## Native platform folders

`android/` and `ios/` are intentionally not yet scaffolded with `flutter create` output — they are added in Sprint 6 alongside the first native platform-channel module (Photos/PhotoKit access for the Clean feature), so the native project configuration is written deliberately around real entitlements/permissions rather than generated and then reverse-engineered.
