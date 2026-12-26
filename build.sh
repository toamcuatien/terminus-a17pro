#!/usr/bin/env bash
# Experimental Terminus build for iPhone16,2 / iOS 27.0.1 (24A446).
# Candidate profile added in sources/krw/target_profile.m (NOT runtime validated).
set -euxo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

xcodebuild -version
xcrun --sdk iphoneos --show-sdk-path
uname -a

rm -rf build Payload Terminus-a17pro-unsigned.ipa
xcodebuild -list -project Terminus.xcodeproj || true

xcodebuild \
  -project Terminus.xcodeproj \
  -scheme Terminus \
  -configuration Release \
  -sdk iphoneos \
  -destination 'generic/platform=iOS' \
  -derivedDataPath build \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY= \
  DEVELOPMENT_TEAM= \
  ARCHS=arm64e \
  ONLY_ACTIVE_ARCH=NO \
  build

APP="$(find build/Build/Products -maxdepth 4 -type d -name 'Terminus.app' | head -1)"
if [ -z "$APP" ] || [ ! -d "$APP" ]; then
  echo "Terminus.app not found"
  find build -maxdepth 4 -type d | head -50 || true
  exit 1
fi
echo "APP=$APP"

mkdir -p Payload
cp -R "$APP" Payload/
# Bundled exact kernelcache for the KASLR resolver (compressed IPSW kernelcache).
cp kernelcache.iphone16,2-24A446 Payload/Terminus.app/
ls -l Payload/Terminus.app/ | head -40
codesign --force --sign - --timestamp=none Payload/Terminus.app || true
( cd Payload && zip -qry ../Terminus-a17pro-unsigned.ipa Terminus.app )
ls -l Terminus-a17pro-unsigned.ipa
unzip -l Terminus-a17pro-unsigned.ipa | tail -30
