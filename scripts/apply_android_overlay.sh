#!/usr/bin/env bash
# Applies apps/mobile/android-overlay/ onto a freshly `flutter create`-generated
# apps/mobile/android/ project. Run this AFTER:
#   flutter create --platforms=android --org com.cyberabeer .
# from inside apps/mobile/. See apps/mobile/android-overlay/README.md.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MOBILE_DIR="${1:-$SCRIPT_DIR/../apps/mobile}"

python3 "$SCRIPT_DIR/apply_android_overlay.py" "$MOBILE_DIR"
