#!/bin/bash

set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "ERROR: iOS IPA builds require macOS with Xcode." >&2
    exit 2
fi

if ! command -v xcrun >/dev/null 2>&1; then
    echo "ERROR: Xcode command-line tools are unavailable." >&2
    exit 2
fi

mkdir -p "$ROOT/artifacts"

python3 build-system/Make/Make.py \
    --overrideXcodeVersion \
    --cacheDir "$HOME/telegram-bazel-cache" \
    build \
    --configurationPath build-system/appstore-configuration.json \
    --disableProvisioningProfiles \
    --buildNumber=1 \
    --configuration=debug_arm64

SOURCE_IPA="$ROOT/bazel-bin/Telegram/Telegram.ipa"
if [[ ! -f "$SOURCE_IPA" ]]; then
    echo "ERROR: build completed but $SOURCE_IPA is missing." >&2
    exit 1
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

ditto -x -k "$SOURCE_IPA" "$STAGE"

SOURCE_APP="$STAGE/Payload/Telegram.app"
if [[ ! -d "$SOURCE_APP" ]]; then
    echo "ERROR: IPA payload does not contain Payload/Telegram.app." >&2
    exit 1
fi

OUTPUT_APP="$STAGE/Payload/GOATGRAM.app"
mv "$SOURCE_APP" "$OUTPUT_APP"

PLIST="$OUTPUT_APP/Info.plist"
if [[ -f "$PLIST" ]]; then
    /usr/libexec/PlistBuddy -c "Set :CFBundleName GOATGRAM" "$PLIST" 2>/dev/null || \
        /usr/libexec/PlistBuddy -c "Add :CFBundleName string GOATGRAM" "$PLIST"
    /usr/libexec/PlistBuddy -c "Set :CFBundleDisplayName GOATGRAM" "$PLIST" 2>/dev/null || \
        /usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string GOATGRAM" "$PLIST"
fi

if [[ ! -f "$PLIST" ]]; then
    echo "ERROR: GOATGRAM.app is missing Info.plist." >&2
    exit 1
fi

EXECUTABLE=$(/usr/libexec/PlistBuddy -c "Print :CFBundleExecutable" "$PLIST")
if [[ -z "$EXECUTABLE" || ! -x "$OUTPUT_APP/$EXECUTABLE" ]]; then
    echo "ERROR: CFBundleExecutable=$EXECUTABLE is missing or not executable." >&2
    exit 1
fi

find "$STAGE/Payload" -type d -name "_CodeSignature" -prune -exec rm -rf {} +
find "$STAGE/Payload" -type f \( -name "embedded.mobileprovision" -o -name "CodeResources" -o -name ".sinf" -o -name ".supp" \) -delete

OUTPUT_IPA="$ROOT/GOATGRAM.ipa"
rm -f "$OUTPUT_IPA"
(cd "$STAGE" && ditto -ck --sequesterRsrc --keepParent Payload "$OUTPUT_IPA")

if [[ ! -f "$OUTPUT_IPA" ]]; then
    echo "ERROR: GOATGRAM.ipa was not created." >&2
    exit 1
fi

unzip -l "$OUTPUT_IPA" | grep -F "Payload/GOATGRAM.app/" >/dev/null
if [[ -n "$(find "$STAGE/Payload" \( -name "_CodeSignature" -o -name "embedded.mobileprovision" -o -name "CodeResources" \) -print -quit)" ]]; then
    echo "ERROR: provisioning profile remains in unsigned IPA." >&2
    exit 1
fi

echo "Created: $OUTPUT_IPA"
unzip -l "$OUTPUT_IPA" | grep -E "Payload/GOATGRAM\\.app/(Telegram|Info\\.plist)"
