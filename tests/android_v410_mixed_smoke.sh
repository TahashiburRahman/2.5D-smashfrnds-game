# Include in v4-smoke.sh after offline gate; the candidate workflow already
# provides GODOT, matching imported checkout, and the ADB/OCR helper functions.
(
set -euo pipefail
[[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" == 1 ]]
[[ "$pkg" == io.github.tahashiburrahman.smashfrnds.v4submission ]]
[[ -x "$GODOT" ]]
dir=emulator-evidence/mixed
mkdir -p "$dir"
adb shell am force-stop "$pkg"
adb logcat -c
timeout 60 adb shell am start -W -n "$pkg/com.godot.game.GodotApp" > "$dir/relaunch.txt"
pid=$(adb shell pidof -s "$pkg" | tr -d '\r')
[[ "$pid" =~ ^[0-9]+$ ]]
wait_for_marker SMASHFRNDS_LAUNCH_START_READY "$dir/start.log"
tap_button "$dir/start.png" START
locate_button "$dir/setup.png" READY >/dev/null
adb shell input tap 687 591
sleep 0.5
tap_button "$dir/wifi.png" READY
wait_for_marker SMASHFRNDS_ANDROID_MENU_READY "$dir/picker.log"
sleep 1
capture_wide "$dir/picker.png"
adb shell input tap 2114 900
wait_for_marker SMASHFRNDS_ANDROID_LAN_LOBBY_READY "$dir/lobby.log"
capture_wide "$dir/lobby.png"
XDG_DATA_HOME="$(mktemp -d)" "$GODOT" --headless --path . --script tests/mixed_host.gd -- --smashfrnds-lan-preview > "$dir/host.log" 2>&1 &
host_pid=$!
trap 'kill "$host_pid" 2>/dev/null || true' EXIT
for i in {1..20};do
  grep -q SMASHFRNDS_ANDROID_LAN_HOST_LISTENING "$dir/host.log" && break
  kill -0 "$host_pid"
  sleep 1
done
grep -q SMASHFRNDS_ANDROID_LAN_HOST_LISTENING "$dir/host.log"
adb shell input tap 1154 498
sleep 1
adb shell input text 10.0.2.2
sleep 0.5
if adb shell dumpsys input_method | grep -F 'mInputShown=true' >/dev/null; then adb shell input keyevent KEYCODE_BACK; fi
sleep 0.7
capture_wide "$dir/address.png"
adb shell input tap 1517 498
wait_for_marker SMASHFRNDS_ANDROID_LAN_SNAPSHOT_APPLIED "$dir/guest.log"
grep -q SMASHFRNDS_ANDROID_LAN_JOINED "$dir/guest.log"
capture_wide "$dir/before.png"
timeout 8 adb shell input swipe 425 861 425 861 600
capture_wide "$dir/after.png"
wait "$host_pid"
trap - EXIT
grep -q SMASHFRNDS_ANDROID_LAN_HOST_INPUT_APPLIED "$dir/host.log"
grep -q SMASHFRNDS_ANDROID_LAN_NEUTRAL "$dir/host.log"
adb logcat -d --pid="$pid" > "$dir/guest.log"
[[ "$(adb shell pidof -s "$pkg" | tr -d '\r')" == "$pid" ]]
if grep -E 'SCRIPT ERROR|Parse Error|FATAL EXCEPTION|Fatal signal' "$dir/host.log" "$dir/guest.log"; then exit 1; fi
printf '%s\n' 'SMASHFRNDS_ANDROID_LAN_EMULATOR_RESULT native=android-emulator peer=linux handshake=pass snapshot=pass joystick_motion=pass neutral=pass' | tee "$dir/result.txt" test-artifact/LAN_RESULT.txt
)
