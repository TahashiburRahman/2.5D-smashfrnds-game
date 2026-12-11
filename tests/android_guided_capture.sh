#!/usr/bin/env bash
# Shared by the offline and LAN ADB QA harnesses; does not run on a phone.
smash_require_emulator() {
    if [[ "$(adb shell getprop ro.kernel.qemu | tr -d '\r')" != 1 ]]; then
        echo 'Refusing to change display or app data on a physical Android device.' >&2
        return 1
    fi
    command -v tesseract >/dev/null || {
        echo 'Install tesseract-ocr to locate game controls on captured screenshots.' >&2
        return 1
    }
}

smash_wait_android() {
    local package="$1" log="$2" seconds="$3" pid i marker
    shift 3
    for ((i=0; i<seconds; i++)); do
        pid="$(adb shell pidof -s "$package" | tr -d '\r' || true)"
        if [[ "$pid" =~ ^[0-9]+$ ]]; then
            adb logcat -d --pid="$pid" > "$log"
            if grep -E 'SCRIPT ERROR|Parse Error|FATAL EXCEPTION|Fatal signal' "$log" >&2; then return 1; fi
            for marker in "$@"; do
                if grep -Fq "$marker" "$log"; then return 0; fi
            done
        fi
        sleep 1
    done
    printf 'Missing Android marker(s): %s\n' "$*" >&2
    return 1
}

smash_tap_button() {
    local image="$1" point x y i
    shift
    for ((i=0; i<12; i++)); do
        adb exec-out screencap -p > "$image"
        if point="$(python3 "$(dirname "${BASH_SOURCE[0]}")/android_find_button.py" "$image" "$@")"; then
            read -r x y <<< "$point"
            printf '%s @ %s,%s\n' "$*" "$x" "$y"
            adb shell input tap "$x" "$y"
            return 0
        fi
        sleep 1
    done
    printf 'Cannot locate a unique Android control: %s\n' "$*" >&2
    return 1
}

smash_open_picker() {
    local package="$1" evidence="$2"
    local launch_marker=SMASHFRNDS_LAUNCH_START_READY menu_marker=SMASHFRNDS_ANDROID_MENU_READY
    smash_wait_android "$package" "$evidence/launch-game.log" 120 "$launch_marker" "$menu_marker" || return 1
    if grep -Fq "$launch_marker" "$evidence/launch-game.log"; then
        smash_tap_button "$evidence/01-launch.png" START || return 1
        smash_tap_button "$evidence/02-mode-and-arena.png" READY || return 1
        smash_wait_android "$package" "$evidence/fighter-select.log" 60 "$menu_marker" || return 1
        echo 'SMASHFRNDS_ANDROID_GUIDED_SETUP_RESULT start=pass ready=pass picker=pass'
    elif [[ "${SMASHFRNDS_REQUIRE_GUIDED:-1}" == 1 ]]; then
        echo 'Build bypassed the guided startup; use SMASHFRNDS_REQUIRE_GUIDED=0 only for historical APKs.' >&2
        return 1
    fi
}
