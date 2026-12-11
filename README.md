# SmashFrnds

**An original 2.5D platform fighter built in Godot.** Pick a fighter, knock your rival off the arena, and win by taking their HP to zero.

![Nine seconds of Storm Observatory gameplay: a fighter lands a hit, blocks, and falls for a 25 HP penalty while the upper ledge slides](docs/screenshots/v4-gameplay.webp)

*4.0.6 gameplay on Storm Observatory: hit, block, and a 25 HP fall with respawn. Recorded in Godot with scripted inputs.*

**4.0.6 Responsive Arenas:** [Download Android APK](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Android-Touch.apk) · [Download Windows EXE](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4.exe) · [Other downloads](#download-v4-for-all-platforms)

[Play from source](#play-v4-from-source) · [Earlier builds](#download-v4-preview) · [Controls](#controls) · [What’s tested](#v4-platform-status)

<p align="center">
  <img src="icon.png" alt="SmashFrnds logo featuring Blaze and Meilin" width="160">
</p>

## Download V4 for all platforms

All four 4.0.6 packages use the same verified source. The iPhone IPA is unsigned and cannot be installed until signed and provisioned.

**[Download all four builds in one ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Four-Platform.zip)** · [Release notes and checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.6)

| Platform | Latest download | Install notes |
| --- | --- | --- |
| Windows | [4.0.6 standalone x64 EXE](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4.exe) | Unsigned; 643 checks passed on the exported EXE. |
| macOS | [Universal app ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-macOS.zip) | Intel and Apple Silicon; ad-hoc signed, not notarized. Export smoke-tested on both. |
| Android | [4.0.6 Android APK](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Android-Touch.apk) | ARM64 and x86-64, debug-signed. Three live matches verified on an Android 14 emulator. |
| iPhone | [Unsigned iPhone IPA](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-iPhone-UNSIGNED.ipa) | **Not installable** until signed and provisioned. |

### Download for Android

**[Download SmashFrnds 4.0.6 for Android](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.6/SmashFrnds-V4-Android-Touch.apk)** · [Android release notes and checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.6)

The published APK was installed and tested in live Neon Rooftop, Forest Ruins, and Storm Observatory matches on a wide Android 14 emulator. If Android reports a signing conflict with an older APK, a clean install may be required; uninstalling can clear local settings.

[Previous four-platform release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.5) · [All archived releases](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases)

## Screenshots

Desktop views were captured in Godot from the 4.0.6 release source, then resized. The Android image is from the published APK running on an Android 14 emulator.

| | | |
| --- | --- | --- |
| ![The 11-fighter carousel shows Taal and Meilin with separate P1 and P2 selection cards](docs/screenshots/v4-02-hero-select.webp)<br>**Hero Select** | ![Two fighters on a blue-hour rooftop with a wide service deck and two lit gantries](docs/screenshots/v4-03-neon-rooftop.webp)<br>**Neon Rooftop** | ![Two fighters ride chained platforms above the forest sluice, with the loose chain between them](docs/screenshots/v4-04-forest-ruins.webp)<br>**Forest Ruins** |
| ![Two fighters face off above a canal market with sandstone ledges and merchant stalls](docs/screenshots/v4-05-golden-bazaar.webp)<br>**Golden Bazaar** | ![Taal fights on the wide waterside pier beneath two raised platforms at dusk](docs/screenshots/v4-06-ferry-ghat-at-dusk.webp)<br>**Ferry Ghat at Dusk** | ![Titan stands on the sliding west platform while Shade waits on the fixed east ledge](docs/screenshots/v4-07-storm-observatory.webp)<br>**Storm Observatory** |

| Mode & Arena | Match finish |
| --- | --- |
| ![Match Setup shows mode choices and the arena carousel with its Ready button](docs/screenshots/v4-01-mode-and-arena.webp)<br>**Match Setup** | ![Blaze wins as Titan drops to zero health and the K.O. banner appears above Storm Observatory](docs/screenshots/v4-08-knockout.webp)<br>**K.O.** · [Results screen](docs/screenshots/v4-09-results.webp) |

![Blaze and Meilin fight on the rebuilt Neon Rooftop with all eight customizable Android touch controls visible](docs/screenshots/v406-android-neon-rooftop.webp)

*Android: two-thumb controls and live match HUD.*

## Responsive Arenas (4.0.6)

- Five rebuilt arenas stay centered across screen sizes without stretching the stage.
- Forest Ruins has two swinging upper ledges and a decorative chain between them. Storm Observatory has a sliding upper ledge. In same-Wi-Fi play both players need the same build.

## Presentation redesign (4.0.5)

This UI redesign shipped in 4.0.5 and carries forward in 4.0.6.

- **Loading and widescreen:** Illustrated launch art, a Titan strip that disappears before Start, and stage-specific side art that leaves the original arena and platform collisions untouched.
- **Mode & Arena:** Visible mode buttons and an arena preview you can swipe, drag or browse with arrows. **Ready** opens Hero Select.
- **Hero Select:** One wrapping carousel instead of pages. Swipe, drag, tap cards or use arrows to browse all 11 fighters. P1 and P2 keep separate picks.
- **Round finish:** K.O., Double K.O. or Time Up appears in the arena before the winner or Draw. A lower results bar then offers Rematch and Main Menu.

## What’s in the published V4 build

- **Guided launch:** An 11-fighter loading banner and Titan dash lead to Start, Mode & Arena, and then Hero Select.
- **Widescreen and touch:** The arena stays proportional without a duplicate edge image; the picker opens Controls without requiring a fight.
- **Optional heal:** Turn it on in Match Options. A clean heavy hit restores up to 8 HP, with an 18-second cooldown per fighter. Off by default. In Wi-Fi, the host chooses and both players use the same rule.
- **Fighter select:** Animated face-offs, character stories and separate P1/P2 choices.
- **Match setup:** Local versus and Easy, Normal, or Hard CPU. Choose Performance, Balanced, or High graphics to suit your device.
- **Made for two thumbs:** Original touch-button sprites, with two aligned four-button clusters. Jump sits over the arrows, and Light stays at the outer edge of the attack cluster. Move, resize, and change opacity for each button, or mirror the layout.
- **11 fighters and 5 offline arenas:** Play Taal and pick Ferry Ghat at Dusk or Storm Observatory without opening a separate lab.

## Download V4 Preview

**This section contains the earlier `v4.0.0-preview.1` build:** ten fighters and three arenas. They don’t include Taal, the two new arenas, or the touch redesign shown above. Use the [current Android download](#download-for-android) or [build the latest source](#play-v4-from-source). See the [submission checkpoint](docs/V4_CHECKPOINT.md) for the separate judging build.

[Download the preview all-platform ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-All-Platforms.zip) (Windows, macOS, Android, and an **unsigned iPhone IPA that cannot be installed**) or choose a platform below.

| Platform | Download | Before you install |
| --- | --- | --- |
| Windows | [Standalone x64 EXE](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-Windows.exe) | Unsigned Windows application. |
| macOS | [Universal app ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-macOS.zip) | Intel and Apple Silicon; ad-hoc signed, not notarized. |
| Android | [APK](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-Android.apk) | Debug-signed; ARM64 and x86_64. |
| iPhone | [Unsigned arm64 IPA](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-iPhone-UNSIGNED.ipa) | **Not installable** until signed and provisioned through Apple. |

[Release notes](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v4.0.0-preview.1) · [Checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SHA256SUMS.txt) · [License notices](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v4.0.0-preview.1/SmashFrnds-V4-Licenses.zip)

## Play V4 from source

1. Clone or download this repository.
2. Open `project.godot` in **Godot 4.3** and press **F5**.
3. Press **Start**, choose a mode and arena, and press **Ready**. Pick a fighter for each slot, then press **Start Match**.

Reach **0 HP** and you’re knocked out. Falling out of the arena costs **25 HP** and respawns you on the opposite side if you survive. Dropping through an upper platform to the floor is safe. If time runs out, higher HP wins; a tie is a draw.

## Play Taal and the new arenas

Choose **Taal** in Hero Select. In the source redesign, move to the previous card from Blaze to wrap to Taal. He can be either player in a local match or the CPU opponent. His **Downbeat** heavy rewards timing on the rhythm. Taal is still a balance preview.

Choose **Ferry Ghat at Dusk** or **Storm Observatory** in the normal **Arena** selector. All five arenas and all eleven fighters are available offline and in **Wi-Fi 1v1 Preview**. Both players need the same release.

In the older `v4.0.0-builds.1` release, the same offline content is in **Taal Lab · Offline**.

## Controls

**Audio:** Open **Audio** from Mode & Arena, Hero Select, or the offline Pause menu. Master, Music, and SFX (including fighter voices) can be changed independently. The original Round Current track plays during matches; the optional Coinlight menu loop starts off. Audio preferences apply immediately and are saved on this device.


| Action | Player 1 | Player 2 |
| --- | --- | --- |
| Move | A / D | Left / Right |
| Jump | W | Up |
| Drop through platform | S + W | Down + Up |
| Light attack | F | J |
| Heavy attack | G | K |
| Block | H | L |
| Dodge / signature movement | R | U |

Press **Esc** to pause, **P** to toggle the controls guide, **F3** to show collision geometry, and **F4** to show FPS. On Android and iPhone, open **Pause → Edit Touch Layout** to move individual controls. Tap a control in the editor to set its size and opacity. Default size, default opacity, and handedness are in the pause menu.

## Project structure

- [Match and interface](scripts/main.gd): stage setup, combat resolution, match flow, and HUD.
- [Fighter state](scripts/fighter.gd) and [catalog](scripts/catalog.gd): fighter movement and animation; asset and arena definitions.
- [Shared touch controls](scripts/mobile_controls.gd) and [mobile viewport handling](scripts/mobile_platform.gd): one Android/iPhone input map, with separate safe-area handling.

## V4 platform status

Published **v4.0.4** reached a match on a wide Android 14 emulator and received native desktop checks. Its arm64 iPhone IPA is unsigned and not installable until signed and provisioned. The table below documents the older V4 Preview CI, not the source redesign or physical-device testing.

| Platform | V4 format | Verification |
| --- | --- | --- |
| Windows | x64 EXE | Exported game passed all 610 checks on a Windows runner. |
| macOS | Universal app in a ZIP | Exported game passed all 610 checks on both Intel and Apple Silicon runners. Ad-hoc signed, not notarized. |
| Android | Debug-signed APK | Installed and reached the menu in an Android 14 emulator. |
| iPhone | Unsigned arm64 IPA | Compiled and packaged with Xcode. **Not installable** until signed and provisioned; no device launch verified. |

[Desktop CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48705775496) · [Android CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48705875251) · [iPhone build CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48705438933)

**Wi-Fi 1v1** is a [LAN preview](docs/V2_LAN_PREVIEW.md), tested between two Linux processes. Mixed-device play is not verified, and there is no internet matchmaking. Choose **Same Wi-Fi (1 vs 1)** in Mode & Arena and then **Wi-Fi Lobby** after selecting fighters. Wi-Fi supports all eleven fighters and five arenas. Healing is optional and follows the host’s choice.

## Older public downloads: v1.5.0

These are not V4. The older game uses stocks and ring-outs instead of the V4 HP rules. Exported builds do not require Godot. Windows may warn about the unsigned EXE, and Gatekeeper may block the non-notarized Mac preview.

<!-- downloads:start -->
| Download | Platform | Availability |
| --- | --- | --- |
| [SmashFrnds-v1.5.0.exe](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0.exe) | Windows x64 | Standalone EXE (unsigned) |
| [SmashFrnds.app (Mac ZIP)](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0-macos-preview.1/SmashFrnds-v1.5.0-macos-universal.zip) | Intel & Apple Silicon | Ad-hoc signed; Gatekeeper may block |
| [SmashFrnds Windows + Mac ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0-macos-preview.1/SmashFrnds-v1.5.0-windows-macos.zip) | Both platforms | Standalone EXE and .app together |
<!-- downloads:end -->

<details>
<summary>Older screenshots (before the V4 picker)</summary>

The gameplay shots are actual captures. The loading-screen image is an illustration.

<!-- screenshot-gallery:start -->
![Loading screen](docs/screenshots/00-loading-screen.png)
![Character selection](docs/screenshots/01-character-selection.png)
![Player versus CPU](docs/screenshots/02-player-vs-cpu.png)
![Local multiplayer](docs/screenshots/03-local-multiplayer.png)
<!-- screenshot-gallery:end -->

</details>

## Development

Run `python3 tests/check_assets.py` and the Godot smoke probe below. `tests/check_release_ready.py` is the historical v1.5.0 gate, not a V4 check.

```sh
godot --headless --path . --editor --import
godot --headless --path . --fixed-fps 60 --script tests/smoke_test.gd
```

[V4 checkpoint](docs/V4_CHECKPOINT.md) · [Export presets and validation](docs/V4_ARTIFACT_CI.md) · [iPhone build notes](docs/IOS_V4_VALIDATION.md) · [Contributor handoff](AGENTS.md) · [Skill index](SKILLS.md)

## Licensing and signing

| Item | What it covers |
| --- | --- |
| [Project license](LICENSE) | GPL-3.0-only for the owner’s code and qualifying original artwork. The [licensing scope](LICENSING.md) and [art notice](assets/LICENSE.md) explain what the same GPL terms cover; they do not add a second project license. |
| [Godot and third-party notices](licenses/) | The engine and its dependencies retain their own terms. See the [asset rights audit](docs/ASSET_LICENSE_AUDIT.md) and [voice credits](docs/FIGHTER_VOICE_CREDITS.json). |
| [Code signing](docs/CODE_SIGNING_POLICY.md) | Signing is separate from the license. There is no distribution-signed V4 iPhone build. |
