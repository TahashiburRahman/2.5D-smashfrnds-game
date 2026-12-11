# SmashFrnds V4 submission checkpoint

## Current public V4 release

[Matching four-platform release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.0-builds.1) from runtime source `499739d5e315d8ba53531b9bf680749f9a5357a3`. It includes Windows EXE, universal macOS app ZIP, Android APK, unsigned iPhoneOS IPA, a combined ZIP, and checksums. The older public preview and private judging archive remain unchanged. Windows and both Mac architectures passed native export smoke tests. The included Android APK was installed and launched on an emulator; the same runtime also ran an offline match in a separate Android run. The iPhone IPA is built for hardware but has no Apple install signing.

## Latest mobile controls

- Runtime source: [`499739d`](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/tree/499739d5e315d8ba53531b9bf680749f9a5357a3). Subsequent documentation commits do not change the runtime.
- [Public Android APK and checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.0-android-touch.1) were rebuilt from this runtime and signed with a fresh debug certificate. The Android release was verified through an emulator install and menu launch; the public APK is not byte-identical to the earlier private download.
- The separate private Android APK `SmashFrnds-V4-Touch-Android.apk` is debug-signed. SHA-256: `6c226d344f8a602c1a5d88f5c13e6d06006645b45508e47568d5077eb3a046dd`. Prior judging archive and public preview assets are unchanged.
- Default movement and action diamonds are aligned; Jump is centered above Left/Right and Down. The touch editor saves per-button size, opacity, and position. Invalid settings safely fall back on load.
- Godot 4.3 checks: 101 shared input, 37 iPhone touch, 2,175 adaptive layout, and 9 custom-layout collision checks passed. These source checks do not claim physical-device testing.
- [Matching iPhoneOS CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48724713908) is for an **unsigned** device-target export; installation and TestFlight are not verified for this update.

## Final judging build

- Runtime source: [`d2a36ca`](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/tree/d2a36cae8c68715e42edee71f30e4aa73833e75e), merged as `4dec127`.
- Archive: `SmashFrnds-V4-Complete-Taal-and-Maps.zip` (275,151,411 bytes).
- SHA-256: `f7718fad45c456fde1fcee01a6119739f36e678e4af454853d0372deab5836a6`.
- The archive was delivered privately. The public `v4.0.0-preview.1` downloads intentionally remain on the earlier ten-fighter, three-arena build.
- Windows EXE, universal macOS app, debug-signed Android APK, and an unsigned iPhoneOS IPA. The last is not installable until signed and provisioned. It is not the separate iPhone Simulator build.
- **Taal Lab · Offline** contains Taal, Ferry Ghat at Dusk, and Storm Observatory. Standard play and LAN keep the original ten fighters and three arenas.

| Check | Result |
| --- | --- |
| Merged source | 610 gameplay, 780 arena collisions, 73 two-process LAN checks, and 6 Lab entry checks passed |
| Export contents | Taal and both new arena assets verified in all four platform builds |
| Native graphics | Windows and macOS rendered a Taal match from the exact merged source on hosted runners |
| Android 14 emulator | Independently rebuilt debug APK from the exact source entered a Taal match at Ferry Ghat |
| iPhone Simulator | Exact source launched to fighter select; no gameplay or physical-device install proven |

These checks do not certify mixed physical-device LAN. Start future work with [AGENTS.md](../AGENTS.md), [the project skills](../SKILLS.md), and [arena geometry notes](ARENA_LAB.md). Preserve the final judging archive as a reproducible reference rather than changing it for documentation-only edits.

## Historical: earlier submission candidate

The remaining notes document a prior three-platform candidate. Its source and hash are retained for traceability, not for use as the final submission.

**Pinned runtime source:** `5164da847ab2a36a149e6ad5258fc1cf62831f49`

**Submission ZIP SHA-256:** `1128b7f9fdd84d422779167663223caa3f82547f5937ed6532f2137b9e2fc4a8`

This is a private submission candidate. Documentation changes after the pinned SHA do not change the exported runtime. The ZIP has a Windows x64 EXE, a universal macOS app in an inner ZIP, an Android debug APK, license notices, and per-platform checksums. It is not a public release. Do not replace a submitted ZIP or overwrite the stable branch on the strength of this checkpoint.

## What was checked

| Layer | Result | Limit |
| --- | --- | --- |
| Gameplay | 610 passing checks in Godot 4.3 | Headless source checks, not native launch |
| Match and session LAN | 37 session + 34 match checks passing | Two Linux processes; includes the compact mobile-layout path, not device Wi-Fi |
| Compact picker and voice | Compact probe passed; 19 dialogue checks and 130 voice clips passed | Simulated compact layout is not a physical phone |
| Windows/macOS/Android package | Archives verified; 10 fighters and 130 voice clips checked in package contents | Linux build and inspection, not native launch |
| iPhone | No runnable V4 build included | V3 unsigned simulator result is historical |

## Resume without chat history

1. Confirm the intended branch and SHA. Keep the existing package as a fallback; do not transplant a V3 binary or an unsigned V4 project into it.
2. Review [V4 picker design](V4_UI_PREVIEW.md), [startup](V4_STARTUP_BRANDING.md), [voice credits](FIGHTER_VOICE_CREDITS.json), [optional menu music](coinlight.md), and [LAN design](V2_LAN_PREVIEW.md) only as needed.
3. Keep 10 playable fighters, 3 arenas, zero-HP KO, 25 HP arena-fall penalty with opposite-side nonlethal respawn, and free drops to the lower floor. The separate 40 concept designs and Taal prototype are not part of the candidate.
4. When editing source, test with Godot 4.3 and record exact results. Example commands from the project root:

   ```bash
   godot --headless --editor --path . --import
   godot --headless --path . --fixed-fps 60 --script tests/smoke_test.gd
   godot --headless --audio-driver Dummy --path . --max-fps 60 --script tests/fighter_dialogue_probe.gd
   godot --headless --audio-driver Dummy --path . --max-fps 60 --script tests/fighter_voice_assets_probe.gd
   ```

5. Keep separate receipts for source checks, emulators, and native launches. For Apple validation, use Xcode on macOS and verify the V4 build's identity; a simulator install does not verify a signed iPhone package.
