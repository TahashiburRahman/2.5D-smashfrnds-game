# SmashFrnds

Built by [**Tahashibur Rahman**](https://github.com/TahashiburRahman), a web developer, with AI assistance.

> Active development is paused. **[4.1.0 · Ringside](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.1.0)** is the final official release. The source and downloads remain public. Issues and pull requests are welcome; there is no schedule for maintainer support or future releases.

**An original 2.5D platform fighter with 20 fighters and five arenas.** Win by knocking your rival down to zero HP. Play against the CPU, a local opponent, or a friend on the same Wi-Fi.

![Jori's ribbon hits Rivet, who closes the gap and counters with Overhaul](docs/screenshots/v410-gameplay.webp)

[Download 4.1.0](#download-v4-for-all-platforms) · [Play from source](#play-v4-from-source) · [Controls](#controls) · [Verification](#v4-platform-status) · [Changelog](CHANGELOG.md) · [Share kit](docs/SHOWCASE.md)

<a id="download-for-android"></a>

## Download V4 for all platforms

**Final official release: 4.1.0 · Ringside.**

| Platform | Download | Install notes |
| --- | --- | --- |
| Android | [APK](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.1.0/SmashFrnds-V4-Android-Touch.apk) | ARM64 and x86-64; debug-signed. If an older build used a different signing key, a clean install may be needed. Uninstalling clears local settings. |
| Windows | [EXE](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.1.0/SmashFrnds-V4.exe) | Windows x64; unsigned. |
| macOS | [App ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.1.0/SmashFrnds-V4-macOS.zip) | Universal app; ad-hoc signed, not notarized. |
| iPhone | [Unsigned developer IPA](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.1.0/SmashFrnds-V4-iPhone-UNSIGNED.ipa) | **Not installable as-is.** Requires signing and provisioning. Not a TestFlight or App Store download. |

[Release notes and SHA-256 checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.1.0)

## Screenshots

<img src="icon.png" width="112" alt="SmashFrnds app icon: Rivet and Aegis clashing">

[Download the GitHub share artwork](docs/branding/smashfrnds-social-preview.jpg)

| Start | Hero Select |
| --- | --- |
| ![SmashFrnds start screen and the redesigned roster artwork](docs/screenshots/v410-start.webp) | ![Hero Select cycles through matchups covering all 20 fighters](docs/screenshots/v410-hero-select.webp) |

![Touch-layout Hero Select with the fighter carousel and larger name labels](docs/screenshots/v410-touch-selection.webp)

![Ghum faces Meilin on Neon Rooftop in the Android emulator, with touch joystick and action buttons visible](docs/screenshots/v410-android-match.webp)

*Real Godot 4.3 captures. Hero Select uses a phone-sized viewport; the match is from an Android 14 emulator, not a physical phone.*

## Play V4 from source

Open `project.godot` in Godot 4.3 and press **F5**. Choose **Start → Mode & Arena → Ready → Hero Select → Start Match**. The arenas are Neon Rooftop, Forest Ruins, Golden Bazaar, Ferry Ghat at Dusk, and Storm Observatory.

Each fighter starts with 100 HP. A fall costs 25 HP and respawns a surviving fighter on the opposite side. When time expires, the higher HP wins; equal HP is a draw. Same-Wi-Fi 1v1 needs matching builds on the same local network. There is no internet matchmaking.

## Controls

| Action | Player 1 | Player 2 |
| --- | --- | --- |
| Move / jump | A, D / W | Left, Right / Up |
| Drop through platform | S + W | Down + Up |
| Light / heavy | F / G | J / K |
| Block / dodge | H / R | L / U |
| Command special | H → R → F | L → U → J |
| Finisher | T | O |
| Regen | Y | I |

Tap and release **Block → Dodge → Light** for the 40 HP command special. The separate **Finisher** unlocks after taking 60 HP of damage from your opponent and deals 60 HP on a clean hit. **Regen** restores up to 15 HP with a 30-second cooldown.

On phones, use the joystick and separate action buttons. Use **Pause → Edit Touch Layout** to resize or move controls, or switch to directional buttons. On desktop, **P** toggles the control guide and **Esc** pauses an offline match. Music, SFX and master volume are available under **Audio**.

## V4 platform status

| Platform | What passed |
| --- | --- |
| Android | Exact APK installed and reached a live match on Android 14 emulator. Both fighter bodies rendered after the Android sprite fix. The Linux host confirmed joystick movement and return to neutral across a mixed-runtime match. |
| Windows | Exported EXE passed 1,144 smoke checks. A separate graphical launch captured the real title screen from the same game source. |
| macOS | Universal artifact checked for Intel and Apple Silicon, and its exported smoke run passed 1,144 checks. A separate Mac graphical test checked animations; it was not a frame-rate benchmark. |
| iPhone | iOS Simulator passed 13 joystick checks. Mac-to-iPhone Simulator loopback passed separately. The device IPA compiled but remains unsigned and untested on physical hardware. |

[Android validation](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48958107752) · [Native platform validation](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48958107757) · [Mac-to-iPhone Simulator](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48955142390)

These are simulated or CI LAN tests, not verification of all physical-device combinations. In forced packet-loss testing, two dropped input samples could cause one command special to be missed; input recovered on the next neutral update. Bot balance tests do not establish human matchup balance.

## Development and credits

Fork this repository and open `project.godot` in Godot 4.3 to get started. The project source code is [GPL-3.0-only](LICENSE). Check the [licensing scope](LICENSING.md) and included notices before reusing assets or redistributing a build.

- [Repository handoff](AGENTS.md) · [Skill index](SKILLS.md) · [Development evidence](docs/V4_1_DEV_REVIEW.md)
- Run `python3 tests/check_assets.py` and `godot --headless --path . --fixed-fps 60 --script tests/smoke_test.gd` after importing the project.
- [Project license](LICENSE) · [Licensing scope](LICENSING.md) · [Third-party notices](licenses/) · [Fighter voice credits](docs/FIGHTER_VOICE_CREDITS.json)
