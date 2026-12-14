#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="NightApp"
SCHEME="NightApp"
CONFIGURATION="Release"
BUILD_DIR="$ROOT_DIR/build"
DERIVED_DATA="$BUILD_DIR/DerivedData"
IPA_DIR="$BUILD_DIR/ipa"
IPA_PATH="$BUILD_DIR/NightApp-unsigned.ipa"
APP_PATH="$DERIVED_DATA/Build/Products/${CONFIGURATION}-iphoneos/${APP_NAME}.app"

echo "== NightApp: unsigned iPad IPA =="
echo "Xcode:"
xcodebuild -version

if ! command -v xcodegen >/dev/null 2>&1; then
  echo "ERROR: XcodeGen is missing. Install it with: brew install xcodegen" >&2
  exit 1
fi

if ! xcode-select -p >/dev/null 2>&1; then
  echo "ERROR: Xcode is not selected. Open Xcode once, then run: sudo xcode-select -s /Applications/Xcode.app/Contents/Developer" >&2
  exit 1
fi

echo "Generating Xcode project..."
xcodegen generate

echo "Building for generic iOS device (iPad/iPhone), without code signing..."
xcodebuild \
  -project "${APP_NAME}.xcodeproj" \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY="" \
  build

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: Build completed but app bundle was not found at: $APP_PATH" >&2
  exit 1
fi

echo "Packaging IPA..."
rm -rf "$IPA_DIR"
mkdir -p "$IPA_DIR/Payload"
cp -R "$APP_PATH" "$IPA_DIR/Payload/${APP_NAME}.app"
mkdir -p "$BUILD_DIR"
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$IPA_DIR/Payload" "$IPA_PATH"

echo
echo "SUCCESS: $IPA_PATH"
echo "NOTE: This IPA is unsigned and cannot be installed directly by normal iPadOS installation."
