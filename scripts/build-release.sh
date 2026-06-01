#!/usr/bin/env bash
#
# Build a Release MenuBarOverflow.app and package it as a distributable zip.
#
# By default this produces an UNSIGNED, ad-hoc build suitable for local testing.
# To produce a signed + notarized build for public distribution, set the
# DEVELOPER_ID env var to your "Developer ID Application" identity and provide
# notarytool credentials — see the README "How to deploy" section.
#
# Usage:
#   ./scripts/build-release.sh                 # unsigned (ad-hoc) build
#   DEVELOPER_ID="Developer ID Application: Mark Santos (TEAMID)" \
#     ./scripts/build-release.sh               # signed build (no notarization)
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT="$ROOT_DIR/MenuBarOverflow.xcodeproj"
SCHEME="MenuBarOverflow"
BUILD_DIR="$ROOT_DIR/build"
DERIVED="$BUILD_DIR/DerivedData"
APP_OUT="$BUILD_DIR/MenuBarOverflow.app"
ZIP_OUT="$BUILD_DIR/MenuBarOverflow.zip"

echo "==> Cleaning $BUILD_DIR"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

SIGN_ARGS=(CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO CODE_SIGNING_ALLOWED=NO)
if [[ -n "${DEVELOPER_ID:-}" ]]; then
  echo "==> Building SIGNED with identity: $DEVELOPER_ID"
  SIGN_ARGS=(
    CODE_SIGN_IDENTITY="$DEVELOPER_ID"
    CODE_SIGN_STYLE=Manual
    "OTHER_CODE_SIGN_FLAGS=--timestamp --options runtime"
  )
else
  echo "==> Building UNSIGNED (ad-hoc). Set DEVELOPER_ID for a signed build."
fi

echo "==> xcodebuild (Release)"
xcodebuild build \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -derivedDataPath "$DERIVED" \
  -destination 'platform=macOS' \
  "${SIGN_ARGS[@]}"

BUILT_APP="$DERIVED/Build/Products/Release/MenuBarOverflow.app"
if [[ ! -d "$BUILT_APP" ]]; then
  echo "error: build did not produce $BUILT_APP" >&2
  exit 1
fi

echo "==> Copying app to $APP_OUT"
cp -R "$BUILT_APP" "$APP_OUT"

echo "==> Zipping to $ZIP_OUT"
# ditto preserves the bundle structure and resource forks for distribution.
ditto -c -k --sequesterRsrc --keepParent "$APP_OUT" "$ZIP_OUT"

echo ""
echo "Done."
echo "  App: $APP_OUT"
echo "  Zip: $ZIP_OUT"
if [[ -z "${DEVELOPER_ID:-}" ]]; then
  echo ""
  echo "NOTE: This build is unsigned. Gatekeeper will block it on other Macs."
  echo "      For distribution, sign + notarize (see README → How to deploy)."
fi
