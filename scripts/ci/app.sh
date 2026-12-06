#!/usr/bin/env bash
# Sourced by the other scripts: maps an app key to its folder and store ids.
#
#   source scripts/ci/app.sh nato     # or: flags, timer
#
# Sets APP_DIR (relative to the repo root), ANDROID_PACKAGE, IOS_BUNDLE_ID and
# APP_VERSION (pubspec's x.y.z, without the +build suffix; the build number
# always comes from scripts/ci/build-number.sh instead).
case "${1:-}" in
  nato)
    APP_DIR=apps/nato_alphabet
    ANDROID_PACKAGE=com.foreverfree.nato_alphabet
    IOS_BUNDLE_ID=com.foreverfree.natoalphabet
    ;;
  flags)
    APP_DIR=apps/country_flags
    ANDROID_PACKAGE=com.foreverfree.country_flags
    IOS_BUNDLE_ID=com.foreverfree.countryFlags
    ;;
  timer)
    APP_DIR=apps/interval_timer
    ANDROID_PACKAGE=com.foreverfree.interval_timer
    IOS_BUNDLE_ID=com.foreverfree.intervalTimer
    ;;
  *)
    echo "Usage: $0 nato|flags|timer" >&2
    exit 2
    ;;
esac
APP_VERSION="$(sed -n 's/^version:[[:space:]]*\([0-9][0-9.]*\).*/\1/p' "$APP_DIR/pubspec.yaml")"
if [ -z "$APP_VERSION" ]; then
  echo "No version in $APP_DIR/pubspec.yaml" >&2
  exit 1
fi
export APP_DIR ANDROID_PACKAGE IOS_BUNDLE_ID APP_VERSION
