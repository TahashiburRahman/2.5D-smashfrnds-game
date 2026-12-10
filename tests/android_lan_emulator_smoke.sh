#!/usr/bin/env bash
# Requires existing CI Android emulator/SDK, the matching LAN-preview APK, and imported host source.
set -Eeuo pipefail
apk="${1:?Usage: GODOT=/path/to/godot bash tests/android_lan_emulator_smoke.sh PREVIEW.apk}"
: "${GODOT:?An exact-version Linux Godot executable is required}"
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
evidence="${LAN_EVIDENCE_DIR:-$root/android-lan-evidence}"
mkdir -p "$evidence"
package="${LAN_ANDROID_PACKAGE:-}"
if [[ -z "$package" ]]; then
    : "${ANDROID_HOME:?Set ANDROID_HOME or LAN_ANDROID_PACKAGE}"
    aapt="${ANDROID_AAPT:-$ANDROID_HOME/build-tools/34.0.0/aapt}"
    badging="$("$aapt" dump badging "$apk")"
    package="$(sed -n "s/^package: name='\([^']*\)'.*/\1/p" <<< "$badging")"
fi
if [[ "$package" != io.github.tahashiburrahman.smashfrnds.lanpreview ]]; then
    echo 'Expected the isolated SmashFrnds LAN preview package.' >&2
    exit 1
fi
host_user="$(mktemp -d)"
host_log="$evidence/host.log"
guest_log="$evidence/guest.log"
host_pid=""
launch_attempted=0
wm_set=0
immersive_changed=0
immersive_original=""
cleanup() {
    if [[ "$launch_attempted" == 1 ]]; then
        adb logcat -d > "$guest_log" || true
        adb exec-out screencap -p > "$evidence/final.png" || true
        adb shell am force-stop "$package" || true
    fi
    if [[ "$immersive_changed" == 1 ]]; then
        if [[ "$immersive_original" == null || -z "$immersive_original" ]]; then
            adb shell settings delete secure immersive_mode_confirmations >/dev/null || true
        else
            adb shell settings put secure immersive_mode_confirmations "$immersive_original" || true
        fi
    fi
    if [[ "$wm_set" == 1 ]]; then
        adb shell wm size reset >/dev/null || true
        adb shell wm density reset >/dev/null || true
    fi
    if [[ -n "$host_pid" ]]; then
        kill "$host_pid" 2>/dev/null || true
        wait "$host_pid" 2>/dev/null || true
    fi
    rm -rf -- "$host_user"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
wait_for_host() {
    local marker="$1" seconds="$2" i
    for ((i=0; i<seconds; i++)); do
        if grep -Fq "$marker" "$host_log"; then return 0; fi
        if ! kill -0 "$host_pid" 2>/dev/null; then break; fi
        sleep 1
    done
    printf 'Missing host marker: %s\n' "$marker" >&2
    cat "$host_log" >&2
    return 1
}
wait_for_guest() {
    local marker="$1" seconds="$2" i
    for ((i=0; i<seconds; i++)); do
        adb logcat -d > "$guest_log"
        if grep -Fq "$marker" "$guest_log"; then return 0; fi
        sleep 1
    done
    printf 'Missing Android marker: %s\n' "$marker" >&2
    return 1
}
if [[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" != 1 ]]; then
    echo 'Refusing to change display or app data on a physical Android device.' >&2
    exit 1
fi
adb install -r "$apk"
# Use a fresh CI emulator; clear preview package data for default controls.
adb shell pm clear "$package" | grep -Fx Success
# Android’s onboarding tip overlays the IP field on a fresh emulator.
immersive_original="$(adb shell settings get secure immersive_mode_confirmations | tr -d '\r')"
adb shell settings put secure immersive_mode_confirmations confirmed
immersive_changed=1
[[ "$(adb shell settings get secure immersive_mode_confirmations | tr -d '\r')" == confirmed ]]
wm_set=1
adb shell wm size 720x1280
adb shell wm density 160
adb shell input keyevent KEYCODE_WAKEUP
adb shell wm dismiss-keyguard
activity="$(adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER "$package" | tail -n1 | tr -d '\r')"
[[ "$activity" == "$package/"* ]]
adb logcat -c
launch_attempted=1
adb shell am start -W -n "$activity"
wait_for_guest SMASHFRNDS_ANDROID_MENU_READY 60
# A 16:9 test viewport tests fixed lobby positions independently of wide-screen UX.
adb shell input tap 1115 680
wait_for_guest SMASHFRNDS_ANDROID_LAN_LOBBY_READY 10
adb exec-out screencap -p > "$evidence/lobby.png"
XDG_DATA_HOME="$host_user" "$GODOT" --headless --path "$root" --script res://tests/android_lan_host_probe.gd -- --smashfrnds-lan-preview > "$host_log" 2>&1 &
host_pid=$!
wait_for_host SMASHFRNDS_ANDROID_LAN_HOST_LISTENING 8
adb shell input tap 609 332
adb shell input text 10.0.2.2
# The device IME may cover the Join button while the address field is focused.
if adb shell dumpsys input_method | grep -E 'mInputShown=true|mIsInputViewShown=true' > /dev/null; then
    adb shell input keyevent KEYCODE_BACK
fi
adb shell input tap 851 332
wait_for_host SMASHFRNDS_ANDROID_LAN_HOST_JOINED 12
wait_for_guest SMASHFRNDS_ANDROID_LAN_JOINED 8
wait_for_guest SMASHFRNDS_ANDROID_LAN_SNAPSHOT_APPLIED 10
adb exec-out screencap -p > "$evidence/match.png"
# Same-point swipe is a held touch on the default Right control; proves host consumed input.
adb shell input swipe 250 512 250 512 450
wait_for_host SMASHFRNDS_ANDROID_LAN_HOST_INPUT_APPLIED 10
wait "$host_pid"
host_pid=""
adb shell pidof "$package"
adb logcat -d > "$guest_log"
if grep -E 'SCRIPT ERROR|Parse Error|FATAL EXCEPTION|Fatal signal' "$host_log" "$guest_log"; then
    exit 1
fi
echo 'SMASHFRNDS_ANDROID_LAN_EMULATOR_RESULT join=pass snapshot=pass applied_remote_input=pass'
