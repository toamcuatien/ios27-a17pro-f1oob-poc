#!/usr/bin/env bash
# Build F1OOB-PoC (murk-sus) without Theos, for iOS 27 / arm64e (A17 Pro).
set -euxo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"
SDK="$(xcrun --sdk iphoneos --show-sdk-path)"
CLANG="$(xcrun --find clang)"
echo "SDK=$SDK"
"$CLANG" --version

rm -rf Payload build F1OOB-PoC-unsigned.ipa
mkdir -p Payload/F1OOBPoC.app

if ! "$CLANG" -arch arm64e -miphoneos-version-min=14.0 -isysroot "$SDK" \
    -fobjc-arc -fblocks -O2 -w \
    -framework UIKit -framework Foundation -framework IOKit -framework IOSurface \
    -framework Metal -framework CoreFoundation -framework CoreGraphics -framework QuartzCore \
    main.m -o Payload/F1OOBPoC.app/F1OOBPoC; then
  echo "arm64e build failed; retrying with arm64"
  "$CLANG" -arch arm64 -miphoneos-version-min=14.0 -isysroot "$SDK" \
    -fobjc-arc -fblocks -O2 -w \
    -framework UIKit -framework Foundation -framework IOKit -framework IOSurface \
    -framework Metal -framework CoreFoundation -framework CoreGraphics -framework QuartzCore \
    main.m -o Payload/F1OOBPoC.app/F1OOBPoC
fi

cp Info.plist Payload/F1OOBPoC.app/Info.plist
chmod +x Payload/F1OOBPoC.app/F1OOBPoC
codesign --force --sign - --timestamp=none Payload/F1OOBPoC.app || true
( cd Payload && zip -qry ../F1OOB-PoC-unsigned.ipa F1OOBPoC.app )
ls -l F1OOB-PoC-unsigned.ipa
