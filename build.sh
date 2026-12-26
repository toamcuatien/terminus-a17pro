#!/usr/bin/env bash
# Experimental Terminus build for iPhone16,2 / iOS 27.0.1 (24A446).
# Candidate profile added in sources/krw/target_profile.m (NOT runtime validated).
# Produces:
#   Terminus-a17pro-unsigned.ipa           (full: KASLR + ANE KRW)
#   Terminus-KASLRonly-unsigned.ipa        (same but stops after KASLR pass)
set -euxo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

xcodebuild -version
xcrun --sdk iphoneos --show-sdk-path
uname -a

rm -rf build Payload Terminus-a17pro-unsigned.ipa build-kaslr Payload-kaslr Terminus-KASLRonly-unsigned.ipa
xcodebuild -list -project Terminus.xcodeproj || true

build_one() {
  local derived="$1"
  xcodebuild \
    -project Terminus.xcodeproj \
    -scheme Terminus \
    -configuration Release \
    -sdk iphoneos \
    -destination 'generic/platform=iOS' \
    -derivedDataPath "$derived" \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY= \
    DEVELOPMENT_TEAM= \
    ARCHS=arm64e \
    ONLY_ACTIVE_ARCH=NO \
    build
  find "$derived/Build/Products" -maxdepth 4 -type d -name 'Terminus.app' | head -1
}

package_one() {
  local app="$1" payload="$2" ipa="$3"
  rm -rf "$payload" "$ipa"
  mkdir -p "$payload"
  cp -R "$app" "$payload/"
  cp kernelcache.iphone16,2-24A446 "$payload/Terminus.app/"
  ls -l "$payload/Terminus.app/" | head -40
  codesign --force --sign - --timestamp=none "$payload/Terminus.app" || true
  ( cd "$payload" && zip -qry "../$ipa" Terminus.app )
  ls -l "$ipa"
}

APP="$(build_one build | tail -1)"
echo "APP=$APP"
if [ -z "$APP" ] || [ ! -d "$APP" ]; then
  echo "Terminus.app not found (full)"; find build -maxdepth 4 -type d | head -50 || true; exit 1
fi
package_one "$APP" Payload Terminus-a17pro-unsigned.ipa
unzip -l Terminus-a17pro-unsigned.ipa | tail -25

# KASLR-only variant: set the app's kaslrOnly local to YES (no ANE path executed;
# krw_init returns KRWStatusSlideStaged and main returns OK early).
perl -0pi -e 's/BOOL kaslrOnly = \[arguments containsObject:\@"--kaslr-only"\];/BOOL kaslrOnly = YES;/' src/main.m
grep -n 'BOOL kaslrOnly' src/main.m
APP2="$(build_one build-kaslr | tail -1)"
echo "APP2=$APP2"
if [ -z "$APP2" ] || [ ! -d "$APP2" ]; then
  echo "Terminus.app not found (kaslr-only)"; exit 1
fi
package_one "$APP2" Payload-kaslr Terminus-KASLRonly-unsigned.ipa
unzip -l Terminus-KASLRonly-unsigned.ipa | tail -25
