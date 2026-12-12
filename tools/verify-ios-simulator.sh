#!/usr/bin/env bash
# Builds and launches an unsigned simulator app; never targets physical hardware.
set -euo pipefail
project_only=false
case "${1:-}" in
  --project-only) project_only=true ;;
  '') ;;
  *) echo 'Usage: verify-ios-simulator.sh [--project-only]' >&2; exit 2 ;;
esac
if ! "$project_only" && [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
  echo 'An Apple Silicon Mac with Xcode and an installed iPhone Simulator is required.' >&2
  exit 2
fi
godot=${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}
[[ -x "$godot" ]] || { echo 'Set GODOT to the official Godot 4.3 Mac editor executable.' >&2; exit 2; }
version="$("$godot" --version)"
[[ "$version" == 4.3.stable.official.* ]] || { printf 'Expected official Godot 4.3; got %s\n' "$version" >&2; exit 2; }
command -v python3 >/dev/null
if ! "$project_only"; then
  command -v xcodebuild >/dev/null
  xcrun --sdk iphonesimulator --show-sdk-path >/dev/null
fi
repo="$(cd "$(dirname "$0")/.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/smashfrnds-ios-v4.XXXXXXXX")"
name=SmashFrndsV4IOS
bundle=io.github.tahashiburrahman.smashfrnds.v4iossimulator
printf 'Evidence and project: %s\n' "$out"
git -C "$repo" rev-parse HEAD | tee "$out/source-sha.txt"
git -C "$repo" diff --quiet HEAD || { echo 'Commit tracked changes before claiming this SHA.' >&2; exit 2; }
# Reproduce the committed source in a private directory; no untracked files or generated cache enter the pack.
mkdir "$out/source" "$out/xcode"
git -C "$repo" archive HEAD | tar -x -C "$out/source"
expected_version="$(sed -n 's/^config\/version="\([0-9][0-9.]*\)"$/\1/p' "$out/source/project.godot")"
[[ "$expected_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || {
  echo 'Expected one numeric project config/version (major.minor.patch).' >&2
  exit 1
}
printf '%s\n' "$expected_version" > "$out/expected-version.txt"
# Apply iPhone-only sensor landscape to the archived source, not the shared Android config.
python3 - "$out/source/project.godot" <<'PYCFG'
import pathlib, re, sys
p = pathlib.Path(sys.argv[1])
text = p.read_text(encoding="utf-8")
assert text.count("[display]\n") == 1
pattern = r"^window/handheld/orientation=.*$"
if re.search(pattern, text, re.M):
    text = re.sub(pattern, "window/handheld/orientation=4", text, flags=re.M)
else:
    text = text.replace("[display]\n", "[display]\nwindow/handheld/orientation=4\n")
p.write_text(text, encoding="utf-8")
PYCFG
# Only this disposable QA Simulator copy gets the autoload. Never put it
# in the unsigned device archive, regular exports or checked-out game.
if ! "$project_only" && [[ "${CHECK_SIM_STICK:-0}" == 1 ]]; then
  cp "$out/source/tests/simulator_joystick_qa.gd" "$out/source/scripts/simulator_joystick_qa.gd"
  printf '\n[autoload]\nSimulatorInputQA="*res://scripts/simulator_joystick_qa.gd"\n' >> "$out/source/project.godot"
fi
git -C "$repo" show HEAD:project.godot >"$out/project.godot.before"
(diff -u --label source/project.godot --label iOS/project.godot "$out/project.godot.before" "$out/source/project.godot" \
  >"$out/IOS-PACKAGING-CONFIGURATION.diff") || [[ "$?" == 1 ]]
"$godot" --headless --path "$out/source" --editor --import >"$out/import.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error|^ERROR:' "$out/import.log"; then exit 1; fi
"$godot" --headless --path "$out/source" --export-debug 'iOS V4 Xcode Project' "$out/xcode/$name.ipa" >"$out/export.log" 2>&1
if grep -E 'SCRIPT ERROR|Parse Error|^ERROR:' "$out/export.log"; then exit 1; fi
test ! -e "$out/xcode/$name.ipa"
project="$out/xcode/$name.xcodeproj"
test -d "$project"
python3 - "$out/xcode/$name/$name-Info.plist" <<'PYPLIST'
import plistlib, sys
with open(sys.argv[1], "rb") as f:
    p = plistlib.load(f)
landscape = {"UIInterfaceOrientationLandscapeLeft", "UIInterfaceOrientationLandscapeRight"}
for key in ("UISupportedInterfaceOrientations", "UISupportedInterfaceOrientations~ipad"):
    if set(p[key]) != landscape:
        raise SystemExit("Expected both landscape directions and no portrait: " + key)
if not p.get("NSLocalNetworkUsageDescription"):
    raise SystemExit("Local Network permission description missing")
print("iOS project: both landscape directions and LAN permission description verified.")
PYPLIST
if "$project_only"; then
  exit 0
fi
xcodebuild -list -project "$project" >"$out/xcode-project.log"
xcodebuild -project "$project" -scheme "$name" -configuration Debug \
  -sdk iphonesimulator -destination 'generic/platform=iOS Simulator' -derivedDataPath "$out/derived" \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO DEVELOPMENT_TEAM= \
  ARCHS=arm64 ONLY_ACTIVE_ARCH=YES EXCLUDED_ARCHS= build >"$out/xcode-build.log" 2>&1
app="$out/derived/Build/Products/Debug-iphonesimulator/$name.app"
plist="$app/Info.plist"
plutil -lint "$plist"
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms:0' "$plist")" == iPhoneSimulator ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")" == "$bundle" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist")" == "$expected_version" ]]
/usr/libexec/PlistBuddy -c 'Print :NSLocalNetworkUsageDescription' "$plist" >"$out/lan-description.txt"
binary="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")"
xcrun lipo "$app/$binary" -verify_arch arm64
xcrun vtool -show-build "$app/$binary" >"$out/macho-platform.log"
grep -Ei 'platform (IOSSIMULATOR|IOS SIMULATOR)' "$out/macho-platform.log"
# Use a freshly created, disposable simulator so an installed user app is never replaced.
xcrun simctl list -j >"$out/simctl-inventory.json"
read -r device runtime < <(python3 - "$out/simctl-inventory.json" <<'PY'
import json, re, sys
with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
runtimes = [r for r in data["runtimes"] if r["isAvailable"] and r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS-")]
def version(r):
    return tuple(map(int, re.findall(r"\d+", r["version"])))
devices = {d["name"]: d["identifier"] for d in data["devicetypes"] if d["name"].startswith("iPhone ")}
for runtime in sorted(runtimes, key=version, reverse=True):
    for d in data["devices"].get(runtime["identifier"], []):
        if d["isAvailable"] and d["name"] in devices:
            print(devices[d["name"]], runtime["identifier"])
            raise SystemExit(0)
raise SystemExit("No installed available iPhone device type and runtime; install one in Xcode.")
PY
)
sim="$(xcrun simctl create "SmashFrnds V4 QA $(basename "$out")" "$device" "$runtime")"
cleanup() {
  xcrun simctl shutdown "$sim" >/dev/null 2>&1 || true
  xcrun simctl delete "$sim" >/dev/null 2>&1 || true
}
trap cleanup EXIT
xcrun simctl boot "$sim"
xcrun simctl bootstatus "$sim" -b >"$out/boot.log" 2>&1
xcrun simctl install "$sim" "$app"
xcrun simctl launch --stdout="$out/game.stdout.log" --stderr="$out/game.stderr.log" "$sim" "$bundle" | tee "$out/launch.log"
pid="$(awk -F ': ' '$2 ~ /^[0-9]+$/ {print $2}' "$out/launch.log" | tail -n 1)"
[[ "$pid" =~ ^[0-9]+$ ]]
sleep 12
kill -0 "$pid"
xcrun simctl io "$sim" screenshot "$out/v4-iphone-simulator.png"
test -s "$out/v4-iphone-simulator.png"
if grep -E 'SCRIPT ERROR|Parse Error' "$out/game.stdout.log" "$out/game.stderr.log"; then exit 1; fi
echo 'SMASHFRNDS_V4_IOS_SIMULATOR unsigned=pass install=pass launch=pass process_alive=pass capture=pass' | tee "$out/RESULT.txt"
echo 'Inspect the screenshot; this is not gameplay, local network permission, or physical-device verification.'

if [[ "${CHECK_SIM_STICK:-0}" == 1 ]]; then
  data="$(xcrun simctl get_app_container "$sim" "$bundle" data)"
  test -d "$data"
  for attempt in {1..60}; do
    kill -0 "$pid"
    ready="$(find "$data" -name stick-ready.txt -type f -print)"
    if [[ -n "$ready" ]]; then break; fi
    sleep 1
  done
  test -n "$ready" && grep -qx iOS "$ready" || { echo 'No native Simulator ready signal'; exit 1; }
  dir="$(dirname "$ready")"
  if [[ "${CHECK_SIM_CROSS:-0}" == 1 ]]; then touch "$dir/cross-enable.txt"; fi
  touch "$dir/stick-go.txt"
  for attempt in {1..90}; do
    kill -0 "$pid"
    if [[ -s "$dir/stick-result.txt" ]]; then break; fi
    sleep 1
  done
  cat "$dir/stick-result.txt" | tee "$out/stick-result.txt"
  grep -Fx 'SIM_JOYSTICK platform=iOS checks=13 failures=0' "$out/stick-result.txt" >> "$out/RESULT.txt"
  test -s "$dir/stick-active.png"
  cp "$dir/stick-active.png" "$out/stick-active.png"
  if grep -E 'SCRIPT ERROR|Parse Error' "$out/game.stdout.log" "$out/game.stderr.log"; then exit 1; fi
  echo 'Instrumented Simulator-only app, synthetic Godot touches. Not physical UIKit or hardware input.' | tee -a "$out/RESULT.txt"
fi

# Optional diagnostic, off by default. The macOS editor runs the existing
# production LAN adapter on loopback and never binds a public interface.
if [[ "${CHECK_SIM_CROSS:-0}" == 1 ]]; then
  : "${dir:?CHECK_SIM_CROSS=1 also requires CHECK_SIM_STICK=1}"
  for attempt in {1..30}; do
    kill -0 "$pid"
    if [[ -s "$dir/cross-ready.txt" ]]; then break; fi
    sleep 1
  done
  grep -qx iOS "$dir/cross-ready.txt"
  python3 - "$godot" "$out/source" "$dir" "$out/cross-host.txt" <<'PYHOST'
import pathlib, socket, subprocess, sys, time
godot, root, data, receipt = sys.argv[1:]
data = pathlib.Path(data)
log = pathlib.Path(receipt)
with socket.socket(socket.AF_INET,socket.SOCK_DGRAM) as probe:
    probe.bind(("127.0.0.1",0))
    port = str(probe.getsockname()[1])
args = [godot,"--headless","--path",root,"--script","tests/lan_joystick_peer.gd","--","host",port,"--smashfrnds-lan-preview"]
with log.open("w") as capture, subprocess.Popen(args, stdout=capture, stderr=subprocess.STDOUT) as host:
    try:
        deadline = time.monotonic()+15
        while "SMASHFRNDS_LAN_LISTENING" not in log.read_text(errors="replace"):
            if host.poll() is not None or time.monotonic() > deadline:
                raise RuntimeError("Host failed to listen")
            time.sleep(.05)
        tmp = data / "cross-port.tmp"
        tmp.write_text(port)
        tmp.replace(data / "cross-port.txt")
        if host.wait(timeout=25) != 0:
            raise RuntimeError("Host did not confirm guest input")
    finally:
        if host.poll() is None:
            host.kill()
            host.wait()
        print(log.read_text(errors="replace"))
PYHOST
  grep -Fx 'SMASHFRNDS_LAN_SESSION_RESULT role=host checks=7 failures=0' "$out/cross-host.txt" >> "$out/RESULT.txt"
  for attempt in {1..10}; do
    kill -0 "$pid"
    if [[ -s "$dir/cross-result.txt" ]]; then break; fi
    sleep 1
  done
  cp "$dir/cross-result.txt" "$out/cross-result.txt"
  grep -E '^CROSS_STICK platform=iOS checks=4 failures=0 first_tick=[1-9][0-9]* last_tick=[1-9][0-9]*$' "$out/cross-result.txt" | tee -a "$out/RESULT.txt"
  if grep -E 'SCRIPT ERROR|Parse Error|^ERROR:' "$out/cross-host.txt" "$out/game.stdout.log" "$out/game.stderr.log"; then exit 1; fi
  echo 'macOS source host + instrumented Simulator guest on loopback only, not physical Wi-Fi.' | tee -a "$out/RESULT.txt"
fi
