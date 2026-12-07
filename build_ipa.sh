#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

xcodegen generate

xcodebuild -resolvePackageDependencies -project GameMall.xcodeproj -scheme GameMall

rm -rf build
mkdir -p build/Payload

xcodebuild build \
  -project GameMall.xcodeproj \
  -scheme GameMall \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build/DerivedData \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO

APP_PATH="build/DerivedData/Build/Products/Release-iphoneos/GameMall.app"
test -d "$APP_PATH"
cp -R "$APP_PATH" build/Payload/
cd build && zip -qr GameMall-unsigned.ipa Payload && cd ..
ls -lh build/GameMall-unsigned.ipa
