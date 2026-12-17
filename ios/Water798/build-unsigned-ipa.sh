#!/bin/bash
set -euo pipefail

# Build an unsigned, device-targeted IPA for installation/signing by SideStore.
# Run this script on macOS with a full Xcode installation.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="$SCRIPT_DIR/Water798.xcodeproj"
SCHEME="Water798"
ROOT_DIR="$(cd "$SCRIPT_DIR/../.." && pwd)"
BUILD_DIR="${BUILD_DIR:-$ROOT_DIR/.build-sidestore}"
OUTPUT_IPA="${1:-$ROOT_DIR/dist/Water798-unsigned.ipa}"
DERIVED_DATA="$BUILD_DIR/DerivedData"
STAGING="$BUILD_DIR/staging"
APP_PATH="$DERIVED_DATA/Build/Products/Release-iphoneos/Water798.app"

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "ERROR: This script requires macOS with Xcode. Current OS: $(uname -s)" >&2
  exit 2
fi
if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "ERROR: xcodebuild not found. Install the full Xcode application first." >&2
  exit 2
fi
if [[ ! -d "$PROJECT" ]]; then
  echo "ERROR: Xcode project not found: $PROJECT" >&2
  exit 2
fi

mkdir -p "$BUILD_DIR" "$(dirname "$OUTPUT_IPA")"
rm -rf "$DERIVED_DATA" "$STAGING"

echo "== Xcode version =="
xcodebuild -version

echo "== Build unsigned iOS app =="
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY='' \
  clean build

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: Build finished but app bundle was not found: $APP_PATH" >&2
  exit 3
fi
if [[ ! -f "$APP_PATH/Info.plist" ]]; then
  echo "ERROR: App bundle has no Info.plist" >&2
  exit 3
fi

/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$APP_PATH/Info.plist" >/dev/null
/usr/libexec/PlistBuddy -c 'Print :MinimumOSVersion' "$APP_PATH/Info.plist" >/dev/null

mkdir -p "$STAGING/Payload"
/usr/bin/ditto "$APP_PATH" "$STAGING/Payload/Water798.app"

# Remove any accidental Xcode signature/provisioning residue. SideStore signs it on import.
find "$STAGING/Payload/Water798.app" -type d -name '_CodeSignature' -prune -exec rm -rf {} +
rm -f "$STAGING/Payload/Water798.app/embedded.mobileprovision"

rm -f "$OUTPUT_IPA"
(
  cd "$STAGING"
  /usr/bin/zip -qry -X "$OUTPUT_IPA" Payload
)

# Verify the IPA is a standard ZIP containing Payload/Water798.app/Info.plist.
/usr/bin/unzip -t "$OUTPUT_IPA" >/dev/null
/usr/bin/unzip -l "$OUTPUT_IPA" | grep -q 'Payload/Water798.app/Info.plist'

BUNDLE_ID=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$STAGING/Payload/Water798.app/Info.plist")
MIN_IOS=$(/usr/libexec/PlistBuddy -c 'Print :MinimumOSVersion' "$STAGING/Payload/Water798.app/Info.plist")

echo
echo "SUCCESS: unsigned IPA created"
echo "IPA: $OUTPUT_IPA"
echo "Bundle ID: $BUNDLE_ID"
echo "Minimum iOS: $MIN_IOS"
echo "Next: AirDrop/copy this IPA to iPhone, then import it in SideStore."
