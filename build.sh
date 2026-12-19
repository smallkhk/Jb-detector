#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
swiftc Core/Scanner.swift Tests/main.swift -o "$work/tests"
"$work/tests"
xcodebuild -project JBDetector.xcodeproj -target JBDetector -configuration Release \
  -sdk iphoneos CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO \
  CONFIGURATION_BUILD_DIR="$work/products" OBJROOT="$work/objects" build
mkdir "$work/Payload"
cp -R "$work/products/JBDetector.app" "$work/Payload/"
binary="$work/Payload/JBDetector.app/JBDetector"
xcrun lipo "$binary" -verify_arch arm64
if codesign -dv "$binary" 2>/dev/null; then
  echo "Unexpected signature"
  exit 1
fi
(cd "$work" && zip -qry JBDetector-unsigned.ipa Payload)
python3 verify.py "$work/JBDetector-unsigned.ipa"
cp "$work/JBDetector-unsigned.ipa" .
