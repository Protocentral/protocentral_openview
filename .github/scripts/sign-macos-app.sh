#!/usr/bin/env bash
# Re-sign a built macOS app for notarization.
#
# Usage: sign-macos-app.sh <app> <entitlements> <identity>
#
# `xcodebuild build` adds the get-task-allow debug entitlement, which Apple's
# notary service rejects, and the embedded frameworks are signed by several
# different build steps. Signing everything again, frameworks first, gives each
# one a secure timestamp and the app only the entitlements we ship.
set -euo pipefail

app="$1"
entitlements="$2"
identity="$3"

for framework in "$app"/Contents/Frameworks/*; do
  codesign --force --options runtime --timestamp --sign "$identity" "$framework"
done
codesign --force --options runtime --timestamp \
  --entitlements "$entitlements" --sign "$identity" "$app"

codesign --verify --deep --strict --verbose=2 "$app"
if codesign -d --entitlements - --xml "$app" 2>/dev/null | grep -q get-task-allow; then
  echo "::error::$app still has the get-task-allow entitlement; notarization would fail."
  exit 1
fi
