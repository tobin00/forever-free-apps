#!/usr/bin/env bash
# Build one app's signed Android App Bundle. Run by GitHub Actions, Codemagic
# and by hand; only the signing inputs differ.
#
#   scripts/ci/android-bundle.sh nato|flags|timer
#
# Signing (each app's android/app/build.gradle.kts reads either):
#   CM_KEYSTORE_PATH, CM_KEYSTORE_PASSWORD, CM_KEY_ALIAS [, CM_KEY_PASSWORD]
#     set by Codemagic's android_signing, or by the GitHub workflow
#   <app>/android/key.properties   local builds
#
# Output: <app>/build/app/outputs/bundle/release/app-release.aab
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/ci/app.sh "${1:-}"

if [ -z "${CM_KEYSTORE_PATH:-}" ] && [ ! -f "$APP_DIR/android/key.properties" ]; then
  # An unsigned bundle builds fine and is then refused by Play; say so now.
  echo "No upload key: set CM_KEYSTORE_PATH (and password, alias) or create $APP_DIR/android/key.properties." >&2
  exit 1
fi

BUILD_NUMBER="${BUILD_NUMBER:-$(scripts/ci/build-number.sh)}"
echo "$ANDROID_PACKAGE $APP_VERSION build $BUILD_NUMBER"

(cd packages/shared_app_core && flutter pub get)
cd "$APP_DIR"
flutter pub get
flutter build appbundle --release --build-name "$APP_VERSION" --build-number "$BUILD_NUMBER"
