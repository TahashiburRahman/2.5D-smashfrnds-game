set -euo pipefail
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
test -n "$activity"
adb shell am start -W -n "$activity"
sleep 3
adb exec-out screencap -p > emulator-evidence/launch.png
for i in $(seq 1 60); do
  adb logcat -d > emulator-evidence/menu.log
  if grep -q SMASHFRNDS_ANDROID_MENU_READY emulator-evidence/menu.log; then break; fi
  sleep 2
done
grep -q SMASHFRNDS_ANDROID_MENU_READY emulator-evidence/menu.log
adb exec-out screencap -p > emulator-evidence/menu.png
# 20:9 landscape viewport, centered 1280x720 logical gameplay.
adb shell input tap 1134 610
for i in $(seq 1 60); do
  adb logcat -d > emulator-evidence/match.log
  if grep -q SMASHFRNDS_ANDROID_MATCH_READY emulator-evidence/match.log; then break; fi
  sleep 2
done
grep -q SMASHFRNDS_ANDROID_MATCH_READY emulator-evidence/match.log
adb shell input tap 1248 642
sleep 5
adb exec-out screencap -p > emulator-evidence/match.png
adb logcat -d > emulator-evidence/runtime.log
adb shell pidof "$package"
if grep -E 'godot.*(SCRIPT ERROR|Parse Error)|AndroidRuntime.*FATAL EXCEPTION|Fatal signal.*(godot|smashfrnds)' emulator-evidence/runtime.log; then exit 1; fi
echo "SMASHFRNDS_EMULATOR_RESULT install=pass menu=pass match=pass process=alive"
