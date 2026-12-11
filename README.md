<p align="center">
  <img src="icon.png" alt="SmashFrnds logo featuring Blaze and Meilin" width="380">
</p>

# SmashFrnds

**Previously published build: v1.5.0 (December 10, 2026).** [Release notes](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Passing release CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898)

An original 2.5D platform fighter built in Godot 4. Ten distinct fighters, three arenas, local two-player combat and a single-player CPU opponent. Fight with signature abilities in local offline matches. The current source uses health-only combat.

## V4 submission candidate

V4 is a private, three-platform submission candidate, not a public release. It keeps ten playable fighters and three arenas. New in V4: animated face-off selection with fighter stories, 130 optional voiced cues with captions, branded startup and loading, and a larger Fight button on compact layouts. The 40 concept designs are a separate Roster Lab experiment, not additional playable characters.

**Play:** Pick a fighter for **P1** and **Opponent**, then choose **Fight**. Match options include local versus and Easy, Normal, or Hard CPU. At 0 HP the fighter is knocked out. Falling out of the arena costs 25 HP; a surviving fighter reappears on the opposite side. Dropping from an upper platform to the floor is safe. At timeout the higher HP wins; tied HP is a draw.

| Platform | V4 package | Verification |
| --- | --- | --- |
| Windows | x64 EXE | Package structure and embedded content checked |
| macOS | Universal Intel/Apple Silicon app ZIP | Bundle and embedded content checked; ad hoc, not notarized |
| Android | Debug-signed APK | Package identity, alignment, signature and content checked |
| iPhone | No runnable V4 build in the submission | The earlier simulator launch was V3 only |

Package checks are not device launches. Wi-Fi 1v1 is a [LAN preview](docs/V2_LAN_PREVIEW.md) tested between two Linux processes in V4, not verified four-platform play and not internet matchmaking. Download the single submission ZIP from the private handoff, not the historical links below.

## Pick up development here

Read the [V4 checkpoint](docs/V4_CHECKPOINT.md), [contributor handoff](AGENTS.md), [skill index](SKILLS.md), and [changelog](CHANGELOG.md#v4-submission-candidate). The checkpoint identifies the tested commit, known limitations, and the exact distinction between source and package tests.

## Historical v1.5.0 downloads

<!-- downloads:start -->
| Download | Platform | Availability |
| --- | --- | --- |
| [SmashFrnds-v1.5.0.exe](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0.exe) | Windows x64 | Standalone EXE (unsigned) |
| [SmashFrnds.app (Mac ZIP)](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0-macos-preview.1/SmashFrnds-v1.5.0-macos-universal.zip) | Intel & Apple Silicon | Ad-hoc signed; Gatekeeper may block |
| [SmashFrnds Windows + Mac ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0-macos-preview.1/SmashFrnds-v1.5.0-windows-macos.zip) | Both platforms | Standalone EXE and .app together |
<!-- downloads:end -->

The Mac app is a directory bundle and is delivered in a ZIP preserving its executable permissions. The combined ZIP contains the actual standalone Windows EXE and the Mac .app, not nested platform ZIPs. No Godot installation is needed. The Windows EXE is unsigned; Windows may show SmartScreen warnings. The Mac preview is ad-hoc signed, not Apple notarized; Gatekeeper may block downloaded copies. [Mac build status](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/workflows/macos-build.yml) · [Windows checksums and release history](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases).

## Historical in-game screenshots

These captures predate the V4 picker. The gameplay images are actual viewport captures; the loading-screen illustration is promotional artwork, not a gameplay scene.

<!-- screenshot-gallery:start -->
![Loading screen](docs/screenshots/00-loading-screen.png)
![Character selection](docs/screenshots/01-character-selection.png)
![Player versus CPU](docs/screenshots/02-player-vs-cpu.png)
![Local multiplayer](docs/screenshots/03-local-multiplayer.png)
<!-- screenshot-gallery:end -->

## Features

- Ten HD RGBA character animation atlases, ten matching portraits and three arena backgrounds.
- Signature combat, directional blocking, status effects, projectile clashes, deflection and reflection.
- Health-only three-minute matches, local versus and CPU opponent in current source.
- Physics-synchronized attack poses, shared collision geometry, and 1.25× character scale.
- Redesigned character selection, cinematic loading banner, and Performance / Balanced / High graphics presets.
- F3 collision diagnostics and F4 FPS display.

## Controls

| Action | Player 1 | Player 2 |
| --- | --- | --- |
| Move | A / D | Left / Right |
| Jump | W | Up |
| Drop through platform | S + W | Down + Up |
| Light | F | J |
| Heavy | G | K |
| Block | H | L |
| Dodge / signature movement | R | U |

P toggles controls, Esc pauses, F3 displays collision geometry, F4 displays FPS. In current source, the health bar drives knockouts. The old v1.5.0 binaries instead use stocks and ring-outs.

## Historical release verification

Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

## Development and validation

Open `project.godot` with Godot 4.3 or later (Compatibility renderer). The custom Blaze and Meilin logo is configured for the project window and both desktop export presets. When exporting Windows with Godot 4.3, configure the [rcedit](https://github.com/electron/rcedit/releases) executable under Editor Settings → Export → Windows before building; the older Windows CI recipes may need this setup as well. For V4, run `python tests/check_assets.py`, the Godot headless smoke probe, and the relevant graphical tests. `tests/check_release_ready.py` is the historical v1.5.0 gate and is not a V4 check. See [V4 artifact validation](docs/V4_ARTIFACT_CI.md) and [iPhone validation](docs/IOS_V4_VALIDATION.md). See the [V4 checkpoint](docs/V4_CHECKPOINT.md), [release gates](docs/FINAL_RELEASE.md), [combat design](docs/COMBAT_SYSTEM.md) and [project skill](.agents/skills/smashfrnds/SKILL.md), [AGENTS.md](AGENTS.md) and [SKILLS.md](SKILLS.md).

V4 development is tracked in [the V4 checkpoint](docs/V4_CHECKPOINT.md). A new public build must use a new version and tag, not overwrite the published v1.5.0 executable. The release tag pins the exact tested code even after later documentation updates.

Graphical CI uses software rendering. It cannot certify pixel-perfect artwork or FPS on every GPU. Earlier development history is retained in Git, not required as an active branch; source documentation and development screenshots are excluded from exported builds.

## Licensing and code signing policy

| Item | What it covers |
| --- | --- |
| [Project license](LICENSE) | GPL-3.0-only for the owner’s code and qualifying original artwork. The [licensing scope](LICENSING.md) and [art notice](assets/LICENSE.md) explain what the same GPL terms cover; they do not add a second project license. |
| [Godot and third-party notices](licenses/) | The engine and its dependencies retain their own terms. See the [asset rights audit](docs/ASSET_LICENSE_AUDIT.md) and [voice credits](docs/FIGHTER_VOICE_CREDITS.json). |
| [Code signing](docs/CODE_SIGNING_POLICY.md) | Signing is separate from the license. Distribution-signed iPhone builds are not part of this draft. |
