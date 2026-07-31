# android-overlay

Real Kotlin native implementation for the real-Android-MVP milestone
(duplicate photos, duplicate contacts, unused-app usage stats), applied on
top of a freshly `flutter create`-generated `android/` project.

## Why an overlay instead of committing `android/` directly

This repo's Flutter/Android tooling cannot be run in the authoring sandbox
(no network access to the Flutter/Android SDK download hosts — see
`apps/mobile/android/README.md`'s history and `.github/workflows/ci.yml`).
Hand-authoring an entire Gradle Android project (settings.gradle,
gradle-wrapper, AGP/Kotlin version pins, `res/` folders, a full
`AndroidManifest.xml`) with zero ability to run Gradle locally is a much
bigger risk than the actual custom code this milestone needs. So:

1. CI (`mobile-android-flavors` job) runs `flutter create --platforms=android
   --org com.cyberabeer .` fresh, on a real Flutter SDK, on every push —
   guaranteed syntactically valid for whatever Flutter/AGP/Kotlin version
   that runner has, and always produces `applicationId
   com.cyberabeer.greenshield_mobile` (matching this overlay's Kotlin
   package) without any manual renaming step.
2. `scripts/apply_android_overlay.sh` (run immediately after, in the same
   CI job) copies this directory's Kotlin sources into the generated
   project and calls `scripts/apply_android_overlay.py`, which inserts the
   `demo`/`staging`/`production` product flavors into `app/build.gradle` —
   detecting whether that CI-generated file is Groovy (`build.gradle`) or
   Kotlin DSL (`build.gradle.kts`), since Flutter's own Android template
   switched between the two across versions — and the permissions these
   features need into `AndroidManifest.xml`. Deliberately NOT a unified
   diff/`patch -p1`: this sandbox cannot run `flutter create` to produce the
   exact baseline file a diff would need to match, so the script uses
   brace-counting and anchored string insertion instead, which tolerates
   minor content differences between Flutter versions. Both code paths
   (Groovy and Kotlin DSL) are exercised against hand-built fixtures
   resembling real `flutter create` output as part of authoring this
   overlay — see the CI job for the real, tool-generated version.
3. CI then builds all three Gradle flavors for real.

This is the same pattern already used for the plain web/APK builds before
this milestone — the difference is this overlay now carries real,
reviewable Kotlin source, not just a placeholder scaffold.

## Contents

- `app/src/main/kotlin/com/cyberabeer/greenshield_mobile/MainActivity.kt` — registers
  three `MethodChannel`s (`com.greenshield.mobile/media`,
  `.../contacts`, `.../usage`) that `lib/data/real_clean_repository.dart`
  calls into.
- `PhotoDuplicateScanner.kt` — MediaStore query + SHA-256 exact-duplicate
  grouping + a simple on-device perceptual hash (average-hash / aHash) for
  similar-photo grouping. Never loads more than one full-resolution bitmap
  into memory at a time (thumbnails only, decoded via
  `ContentResolver#loadThumbnail` where available).
- `ContactsScanner.kt` — ContactsProvider query + Arabic/English name
  normalization (diacritics, alef/hamza variants, whitespace) + phone-number
  normalization (Kuwait country code +965 / 00965 / local 8-digit forms) +
  duplicate/similar grouping.
- `UsageStatsAdviser.kt` — `UsageStatsManager` query over a caller-supplied
  inactivity window, `PackageManager` metadata (app name/icon/installed
  date), a hard-coded exclusion list (GreenShield itself, launchers, core
  system packages), and intents to open the real Usage Access settings
  screen and the real per-app uninstall screen.
- `scripts/apply_android_overlay.py` / `.sh` (repo root `scripts/`, not
  under this directory) — the insertion logic described above.

## What is NOT yet in this overlay

- Share-to-GreenShield intent filters (Workstream 6 — Sprint 2, not started).
- Firebase/Crashlytics wiring (Workstream 8 — Sprint 4, not started; needs a
  real Firebase project created in the console, which this sandbox cannot
  do).
- Signing configuration for a release/closed-testing build (Workstream 10 —
  needs the product owner's own Play Console + keystore).

## Known limitation: not Gradle-verified in the authoring sandbox

None of the Kotlin in this directory has been compiled locally — this
sandbox has no Android SDK/Gradle toolchain and no physical device. It is
written to standard, well-documented Android APIs (MediaStore,
ContactsProvider, UsageStatsManager, PackageManager) and follows the null-
safety/coroutine conventions Kotlin+Flutter plugins commonly use, but the
FIRST real verification is the CI job's Gradle build, and the true
verification is a physical-device test run (see
`docs/product/real-android-mvp-evidence-matrix.md`).
