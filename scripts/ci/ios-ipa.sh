#!/usr/bin/env bash
# Build one app's App Store IPA. Run by GitHub Actions, Codemagic and by hand
# on a Mac with Xcode 26+, after signing is installed (scripts/ci/ios-signing.sh,
# or Codemagic's ios_signing). Needs codemagic-cli-tools for xcode-project.
#
#   scripts/ci/ios-ipa.sh nato|flags|timer
#
# Output: <app>/build/ios/ipa/*.ipa
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/ci/app.sh "${1:-}"

BUILD_NUMBER="${BUILD_NUMBER:-$(scripts/ci/build-number.sh)}"
echo "$IOS_BUNDLE_ID $APP_VERSION build $BUILD_NUMBER"

(cd packages/shared_app_core && flutter pub get)
cd "$APP_DIR"
flutter pub get
# Writes the profiles into the Xcode project and an export options plist.
# use-profiles does not create the plist's folder, and a fresh checkout has
# no build/ yet.
mkdir -p build
xcode-project use-profiles --project ios/Runner.xcodeproj \
  --export-options-plist "$PWD/build/export_options.plist"
flutter build ipa --release \
  --build-name "$APP_VERSION" --build-number "$BUILD_NUMBER" \
  --export-options-plist "$PWD/build/export_options.plist"
