#!/usr/bin/env bash
# Compile an iPhoneOS device binary and package it WITHOUT signing or installing it.
set -euo pipefail
if [[ "$(uname -s)" != Darwin ]]; then
  echo 'A Mac with full Xcode and its iPhoneOS SDK is required; Linux cannot run this gate.' >&2
  exit 2
fi
if [[ "$#" != 1 ]]; then
  echo 'Usage: bash build-unsigned-iphoneos.sh /path/to/extracted/SmashFrnds-V4-iPhone-Xcode-Project-ef5ebb4' >&2
  exit 2
fi
command -v xcodebuild >/dev/null
command -v python3 >/dev/null
command -v ditto >/dev/null
xcrun --sdk iphoneos --show-sdk-path
src="$(cd "$1" && pwd)"
name=SmashFrndsV4IOS
bundle=io.github.tahashiburrahman.smashfrnds.v4iossimulator
expected=${EXPECTED_GAME_SHA:-d2a36cae8c68715e42edee71f30e4aa73833e75e}
receipt="$src/source-sha.txt"
[[ -f "$receipt" ]] || receipt="$src/../source-sha.txt"
test -f "$receipt"
[[ "$(cat "$receipt")" == "$expected" ]] || {
  echo "Expected final V4 source $expected." >&2
  exit 2
}
test -d "$src/$name.xcodeproj"
test -s "$src/$name.pck"

out="$(mktemp -d "${TMPDIR:-/tmp}/smashfrnds-v4-iphoneos.XXXXXXXX")"
printf 'iPhoneOS compile evidence: %s\n' "$out"
xcodebuild -version >"$out/xcode-version.txt"
xcodebuild -project "$src/$name.xcodeproj" -scheme "$name" -configuration Debug \
  -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath "$out/derived" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= CODE_SIGN_IDENTITY= \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=NO EXCLUDED_ARCHS= \
  build >"$out/xcodebuild.log" 2>&1
app="$out/derived/Build/Products/Debug-iphoneos/$name.app"
plist="$app/Info.plist"
plutil -lint "$plist"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms:0' "$plist")" == iPhoneOS ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")" == "${EXPECTED_GAME_VERSION:-4.0.0}" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")" == "$bundle" ]]
binary="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")"
xcrun lipo "$app/$binary" -verify_arch arm64
xcrun vtool -show-build "$app/$binary" | tee "$out/macho-platform.log"
grep -Eiq '^[[:space:]]*platform[[:space:]]+IOS[[:space:]]*$' "$out/macho-platform.log"
if grep -Eiq '^[[:space:]]*platform[[:space:]]+IOS[[:space:]]*SIMULATOR' "$out/macho-platform.log"; then
  echo 'Unexpected simulator binary; refusing to package.' >&2
  exit 1
fi
test ! -e "$app/embedded.mobileprovision"
test ! -d "$app/_CodeSignature"
cmp "$app/$name.pck" "$src/$name.pck"

# Only archive a successfully compiled, checked, actual device app.
mkdir "$out/Payload"
ditto "$app" "$out/Payload/$name.app"
ipa="$out/SmashFrnds-V4-${expected:0:7}-UNSIGNED-DO-NOT-INSTALL.ipa"
ditto -c -k --keepParent "$out/Payload" "$ipa"
python3 - "$ipa" "$name" "$binary" <<'PY'
import pathlib, sys, zipfile
p, name, binary = sys.argv[1:]
with zipfile.ZipFile(p) as z:
    assert z.testzip() is None
    prefix = f"Payload/{name}.app/"
    for member in ("Info.plist", binary, name + ".pck"):
        assert z.getinfo(prefix + member).file_size > 0
    assert not any("/_CodeSignature/" in n or n.endswith("/embedded.mobileprovision") for n in z.namelist())
print(pathlib.Path(p))
PY
shasum -a 256 "$ipa" | tee "$out/SHA256SUMS.txt"
echo 'Unsigned iPhoneOS arm64 compile/package passed. This is not installable or distribution-signed.'
