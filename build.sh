#!/bin/zsh
set -euo pipefail
cd "${0:A:h}"

PLATFORM="${1:-simulator}"
APP_NAME="Opcode"
OUTPUT="build/$PLATFORM"
BUNDLE="$OUTPUT/$APP_NAME.app"
FRAMEWORKS=(UIKit Foundation QuartzCore CoreGraphics CoreFoundation)

case "$PLATFORM" in
    simulator)
        SDK="$(xcrun --sdk iphonesimulator --show-sdk-path)"
        TARGET="arm64-apple-ios17.0-simulator"
        EXECUTABLE_DIR="$BUNDLE"
        PLIST="$BUNDLE/Info.plist"
        SEARCH_FLAGS=()
        ;;
    mac)
        SDK="$(xcrun --sdk macosx --show-sdk-path)"
        TARGET="arm64-apple-ios17.0-macabi"
        EXECUTABLE_DIR="$BUNDLE/Contents/MacOS"
        PLIST="$BUNDLE/Contents/Info.plist"
        SEARCH_FLAGS=(
            -iframework "$SDK/System/iOSSupport/System/Library/Frameworks"
            -L "$SDK/System/iOSSupport/usr/lib"
        )
        ;;
    *)
        print -u2 "usage: build.sh [simulator|mac]"
        exit 64
        ;;
esac

rm -rf "$OUTPUT"
mkdir -p "$EXECUTABLE_DIR" "${PLIST:h}"

xcrun clang -target "$TARGET" -isysroot "$SDK" -I Sources -c Sources/App.s -o "$OUTPUT/App.o"

FRAMEWORK_FLAGS=()
for framework in $FRAMEWORKS; do
    FRAMEWORK_FLAGS+=(-framework "$framework")
done

xcrun clang -target "$TARGET" -isysroot "$SDK" $SEARCH_FLAGS \
    "$OUTPUT/App.o" -lobjc $FRAMEWORK_FLAGS \
    -o "$EXECUTABLE_DIR/$APP_NAME"

cp Info.plist "$PLIST"
if [[ "$PLATFORM" == mac ]]; then
    plutil -remove LSRequiresIPhoneOS "$PLIST"
    plutil -remove MinimumOSVersion "$PLIST"
    plutil -insert LSMinimumSystemVersion -string 14.0 "$PLIST"
fi

codesign --force --sign - "$BUNDLE"
print "$BUNDLE"
