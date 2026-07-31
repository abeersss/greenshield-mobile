#!/usr/bin/env python3
"""Applies apps/mobile/android-overlay/ on top of a freshly `flutter create
--platforms=android`-generated apps/mobile/android/ project:

1. Copies the real Kotlin platform-channel implementations in.
2. Inserts the demo/staging/production Gradle product flavors into
   app/build.gradle(.kts) — whichever one `flutter create` produced for
   this Flutter version.
3. Inserts the permissions these features need into AndroidManifest.xml.

Deliberately does NOT use unified diff patches (`patch -p1`): this sandbox
cannot run `flutter create` to generate the exact baseline file to diff
against, and Flutter's Android template content varies by version (notably
the Groovy vs Kotlin-DSL build.gradle switch). Brace-counting and anchored
string insertion are more robust to that variation than a context diff that
assumes exact surrounding lines. See android-overlay/README.md.

Usage: python3 scripts/apply_android_overlay.py <path-to-apps/mobile>
"""
from __future__ import annotations

import shutil
import sys
from pathlib import Path

MARKER = "// GREENSHIELD_FLAVORS_APPLIED"


def copy_kotlin_sources(mobile_dir: Path) -> None:
    overlay_kotlin = mobile_dir / "android-overlay" / "app" / "src" / "main" / "kotlin"
    target_kotlin = mobile_dir / "android" / "app" / "src" / "main" / "kotlin"
    package_dir = Path("com/cyberabeer/greenshield_mobile")

    # Remove whatever default MainActivity `flutter create --org com.cyberabeer`
    # generated at this exact package path, then copy our real sources in.
    dest = target_kotlin / package_dir
    dest.mkdir(parents=True, exist_ok=True)
    for kt_file in (overlay_kotlin / package_dir).glob("*.kt"):
        shutil.copy2(kt_file, dest / kt_file.name)
        print(f"copied {kt_file.name} -> {dest / kt_file.name}")


def find_matching_brace(text: str, open_index: int) -> int:
    """Given the index of an opening '{', returns the index of its matching
    closing '}' by depth counting. Ignores braces inside string literals
    only in the narrow sense of skipping quoted spans, good enough for
    Gradle's build files."""
    depth = 0
    i = open_index
    in_string: str | None = None
    while i < len(text):
        ch = text[i]
        if in_string:
            if ch == "\\":
                i += 2
                continue
            if ch == in_string:
                in_string = None
        elif ch in ("'", '"'):
            in_string = ch
        elif ch == "{":
            depth += 1
        elif ch == "}":
            depth -= 1
            if depth == 0:
                return i
        i += 1
    raise ValueError("Unbalanced braces — could not find matching close for android { block")


def apply_gradle_flavors(mobile_dir: Path) -> None:
    app_dir = mobile_dir / "android" / "app"
    gradle_kts = app_dir / "build.gradle.kts"
    gradle_groovy = app_dir / "build.gradle"

    if gradle_kts.exists():
        _apply_gradle_flavors_kts(gradle_kts)
    elif gradle_groovy.exists():
        _apply_gradle_flavors_groovy(gradle_groovy)
    else:
        raise FileNotFoundError("Neither app/build.gradle.kts nor app/build.gradle found — was `flutter create` run first?")


def _insert_before_matching_close(text: str, anchor: str, insertion: str) -> str:
    if MARKER in text:
        print("Gradle flavors already applied (marker found) — skipping.")
        return text
    idx = text.index(anchor)
    open_brace = text.index("{", idx)
    close_brace = find_matching_brace(text, open_brace)
    return text[:close_brace] + insertion + text[close_brace:]


def _apply_gradle_flavors_groovy(path: Path) -> None:
    text = path.read_text()
    insertion = f"""
    {MARKER}
    // AGP 8+ gates per-flavor resValue() behind this build feature, off by
    // default -- confirmed against AGP's own BaseVariantFactory source and a
    // real CI failure ("Product Flavor demo contains custom resource
    // values, but the feature is disabled.") that only surfaces once this
    // block actually reaches real Gradle configuration.
    buildFeatures {{
        resValues true
    }}
    flavorDimensions "environment"
    productFlavors {{
        demo {{
            dimension "environment"
            applicationIdSuffix ".demo"
            resValue "string", "app_name", "GreenShield Demo"
        }}
        staging {{
            dimension "environment"
            applicationIdSuffix ".staging"
            resValue "string", "app_name", "GreenShield Staging"
        }}
        production {{
            dimension "environment"
            resValue "string", "app_name", "GreenShield"
        }}
    }}
"""
    text = _insert_before_matching_close(text, "\nandroid {", insertion)
    text = _ensure_coroutines_dependency_groovy(text)
    path.write_text(text)
    print(f"applied flavors to {path}")


def _apply_gradle_flavors_kts(path: Path) -> None:
    text = path.read_text()
    insertion = f"""
    {MARKER}
    // AGP 8+ gates per-flavor resValue() behind this build feature, off by
    // default -- confirmed against AGP's own BaseVariantFactory source and a
    // real CI failure ("Product Flavor demo contains custom resource
    // values, but the feature is disabled.") that only surfaces once this
    // block actually reaches real Gradle configuration.
    buildFeatures {{
        resValues = true
    }}
    flavorDimensions += "environment"
    productFlavors {{
        create("demo") {{
            dimension = "environment"
            applicationIdSuffix = ".demo"
            resValue(type = "string", name = "app_name", value = "GreenShield Demo")
        }}
        create("staging") {{
            dimension = "environment"
            applicationIdSuffix = ".staging"
            resValue(type = "string", name = "app_name", value = "GreenShield Staging")
        }}
        create("production") {{
            dimension = "environment"
            resValue(type = "string", name = "app_name", value = "GreenShield")
        }}
    }}
"""
    text = _insert_before_matching_close(text, "\nandroid {", insertion)
    text = _ensure_coroutines_dependency_kts(text)
    path.write_text(text)
    print(f"applied flavors to {path}")


def _ensure_coroutines_dependency_groovy(text: str) -> str:
    if "kotlinx-coroutines-android" in text:
        return text
    dep_line = '    implementation "org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1"\n'
    anchor = "\ndependencies {"
    if anchor in text:
        idx = text.index(anchor)
        open_brace = text.index("{", idx)
        return text[: open_brace + 1] + "\n" + dep_line + text[open_brace + 1 :]
    # No existing dependencies {} block to insert into -- append a new one.
    # See the .kts sibling function below for why this path is real, not
    # theoretical: a real CI run proved current Flutter's generated build
    # file has no dependencies {} block at all.
    return text.rstrip("\n") + "\n\ndependencies {\n" + dep_line + "}\n"


def _ensure_coroutines_dependency_kts(text: str) -> str:
    if "kotlinx-coroutines-android" in text:
        return text
    dep_line = '    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.8.1")\n'
    anchor = "\ndependencies {"
    if anchor in text:
        idx = text.index(anchor)
        open_brace = text.index("{", idx)
        return text[: open_brace + 1] + "\n" + dep_line + text[open_brace + 1 :]
    # A real CI run (`flutter create --platforms=android` on current stable
    # Flutter, then this script) proved this assumption wrong: the
    # Kotlin-DSL app/build.gradle.kts template
    # (flutter/flutter@stable packages/flutter_tools/templates/app/
    # android-kotlin.tmpl/app/build.gradle.kts.tmpl and the android-java.tmpl
    # sibling, both checked directly against the real flutter/flutter repo)
    # emits no dependencies {} block at all -- the Flutter Gradle plugin
    # supplies Kotlin/Flutter dependencies itself now. Append a new block
    # rather than assuming one exists to insert into.
    return text.rstrip("\n") + "\n\ndependencies {\n" + dep_line + "}\n"


def apply_manifest_permissions(mobile_dir: Path) -> None:
    manifest_path = mobile_dir / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    text = manifest_path.read_text()
    if "READ_CONTACTS" in text:
        print("Manifest permissions already applied — skipping.")
        return

    permissions = """
    <!-- GreenShield real-Android-MVP permissions. Each is requested at
         runtime only when the corresponding feature is first used (see
         lib/screens/*), never all at once at app startup. -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.READ_CONTACTS" />
    <uses-permission android:name="android.permission.WRITE_CONTACTS" />
    <uses-permission android:name="android.permission.CAMERA" />
    <!-- Usage Access is a special-access setting, not a runtime permission
         — declaring it here does not grant it; UsageStatsAdviser.kt checks
         AppOpsManager and opens Settings.ACTION_USAGE_ACCESS_SETTINGS. -->
    <uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" tools:ignore="ProtectedPermissions" />
    <uses-feature android:name="android.hardware.camera" android:required="false" />
"""
    manifest_start = text.index("<manifest")
    tag_end = text.index(">", manifest_start)
    # Ensure the tools: namespace is present (needed for tools:ignore above).
    if 'xmlns:tools="http://schemas.android.com/tools"' not in text[manifest_start:tag_end]:
        text = text[:tag_end] + ' xmlns:tools="http://schemas.android.com/tools"' + text[tag_end:]
        tag_end = text.index(">", manifest_start)
    text = text[: tag_end + 1] + permissions + text[tag_end + 1 :]
    manifest_path.write_text(text)
    print(f"applied permissions to {manifest_path}")


def main() -> None:
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(1)
    mobile_dir = Path(sys.argv[1]).resolve()
    if not (mobile_dir / "android").exists():
        raise FileNotFoundError(f"{mobile_dir}/android does not exist — run `flutter create --platforms=android .` first")

    copy_kotlin_sources(mobile_dir)
    apply_gradle_flavors(mobile_dir)
    apply_manifest_permissions(mobile_dir)
    print("android-overlay applied successfully.")


if __name__ == "__main__":
    main()
