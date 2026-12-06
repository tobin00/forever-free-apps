#!/usr/bin/env bash
# Install one app's App Store distribution certificate and profile for
# builders that are not Codemagic (whose ios_signing does this itself): GitHub
# Actions' Mac runners, and a spare Mac used by hand. Needs codemagic-cli-tools
# (pip install codemagic-cli-tools), the same tools Codemagic runs.
#
#   scripts/ci/ios-signing.sh nato|flags|timer
#
# Environment:
#   APP_STORE_CONNECT_KEY_IDENTIFIER, APP_STORE_CONNECT_ISSUER_ID,
#   APP_STORE_CONNECT_PRIVATE_KEY   the App Store Connect API key (.p8 text)
#   IOS_DIST_P12_BASE64, IOS_DIST_P12_PASSWORD
#                                   the Apple Distribution certificate and key
#
# The profile is created through the API on first use, as the Forever Free
# apps' Codemagic setup did; nothing here needs Xcode's account sign-in.
set -euo pipefail
cd "$(dirname "$0")/../.."
source scripts/ci/app.sh "${1:-}"

for name in APP_STORE_CONNECT_KEY_IDENTIFIER APP_STORE_CONNECT_ISSUER_ID APP_STORE_CONNECT_PRIVATE_KEY IOS_DIST_P12_BASE64 IOS_DIST_P12_PASSWORD; do
  if [ -z "${!name:-}" ]; then echo "Missing $name" >&2; exit 1; fi
done

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
printf '%s' "$IOS_DIST_P12_BASE64" | base64 --decode > "$work/dist.p12"

# fetch-signing-files needs the certificate's private key to match it to
# Apple's records. Some .p12 files need OpenSSL's -legacy flag and some must
# not have it, so try both.
#
# `pkcs12 -nocerts` writes "Bag Attributes" lines ahead of the PEM block, and
# fetch-signing-files rejects that -- and its error message then prints the
# entire rejected value, which put the private key in the first GitHub run's
# log. So: re-encode through `openssl pkey` to get a bare PEM key, check it
# before anything sees it, mask it on GitHub, and filter key blocks out of
# the tool's output in case it ever echoes one again.
extract_key() {
  openssl pkcs12 "$@" -in "$work/dist.p12" -nocerts -nodes -passin env:IOS_DIST_P12_PASSWORD 2>/dev/null \
    | openssl pkey -out "$work/key.pem" 2>/dev/null
}
extract_key || extract_key -legacy || { echo "Could not read the private key from the .p12 (wrong password?)." >&2; exit 1; }
openssl pkey -in "$work/key.pem" -noout 2>/dev/null || { echo "The extracted private key is not valid." >&2; exit 1; }
if [ -n "${GITHUB_ACTIONS:-}" ]; then
  while IFS= read -r line; do
    [ -n "$line" ] && echo "::add-mask::$line"
  done < "$work/key.pem"
fi
without_keys() { sed '/-----BEGIN [A-Z ]*PRIVATE KEY-----/,/-----END [A-Z ]*PRIVATE KEY-----/d'; }

# A throwaway keychain only on CI. On a personal Mac this would replace the
# login keychain as the default, so there the certificate goes into the
# login keychain instead.
if [ -n "${CI:-}" ]; then
  keychain initialize
fi
app-store-connect fetch-signing-files "$IOS_BUNDLE_ID" \
  --type IOS_APP_STORE \
  --certificate-key "@file:$work/key.pem" \
  --create 2>&1 | without_keys
keychain add-certificates 2>&1 | without_keys
