# SmashFrnds V4 submission checkpoint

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
