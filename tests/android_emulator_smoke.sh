set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$root/tests/android_guided_capture.sh"
smash_require_emulator
mkdir -p emulator-evidence
trap 'adb logcat -d > emulator-evidence/final.log || true; adb exec-out screencap -p > emulator-evidence/final.png || true' EXIT
(cd test-artifact && sha256sum -c SHA256SUMS.txt)
apk="${SMASHFRNDS_TEST_APK:-SmashFrnds-Android-dev.apk}"
adb install "test-artifact/$apk"
adb shell wm size 720x1600
adb shell wm density 160
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
adb logcat -c
package="${SMASHFRNDS_TEST_PACKAGE:-io.github.tahashiburrahman.smashfrnds.dev}"
activity="$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$package" | tail -n1 | tr -d '\r')"
[[ "$activity" == "$package/"* ]]
adb shell am start -W -n "$activity"
smash_open_picker "$package" emulator-evidence
adb exec-out screencap -p > emulator-evidence/menu.png
smash_tap_button emulator-evidence/fight-button.png "START MATCH" "FIGHT"
smash_wait_android "$package" emulator-evidence/match.log 120 SMASHFRNDS_ANDROID_MATCH_READY
sleep 5
adb exec-out screencap -p > emulator-evidence/match.png
adb logcat -d > emulator-evidence/runtime.log
adb shell pidof "$package"
if grep -E 'godot.*(SCRIPT ERROR|Parse Error)|AndroidRuntime.*FATAL EXCEPTION|Fatal signal.*(godot|smashfrnds)' emulator-evidence/runtime.log; then exit 1; fi
echo "SMASHFRNDS_EMULATOR_RESULT install=pass menu=pass match=pass process=alive"
