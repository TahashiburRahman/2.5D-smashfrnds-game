# SmashFrnds v1.5.0

An original 2.5D platform fighter built in Godot 4. Ten distinct fighters, three arenas, local two-player combat and a single-player CPU opponent. Fight with signature abilities, build damage percentage and knock opponents out of the arena.

## Windows download

- [Download SmashFrnds-v1.5.0.exe](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0.exe) — standalone Windows x64 executable.
- [Download ZIP](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SmashFrnds-v1.5.0-windows-x64.zip) — extract and run the same EXE.
- [SHA-256 checksums](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v1.5.0/SHA256SUMS.txt) and [release history](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases).

These v1.5.0 links become active only after the gated release workflow publishes the validated build. Double-click the EXE; no Godot installation is needed. The executable is unsigned. The original [v0.1.0 backup release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.4) remains available separately.

## In-game screenshots

Actual viewport captures; the loading-screen illustration is promotional artwork, not a gameplay scene.

<!-- screenshot-gallery:start -->
![Loading screen](docs/screenshots/00-loading-screen.png)
![Character selection](docs/screenshots/01-character-selection.png)
![Player versus CPU](docs/screenshots/02-player-vs-cpu.png)
![Local multiplayer](docs/screenshots/03-local-multiplayer.png)
<!-- screenshot-gallery:end -->

## Features

- Ten HD RGBA character animation atlases, ten matching portraits and three arena backgrounds.
- Signature combat, directional blocking, status effects, projectile clashes, deflection and reflection.
- Three stocks, three-minute matches, local versus and CPU opponent.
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

P toggles controls, Esc pauses, F3 displays collision geometry, F4 displays FPS. The resilience meter is visual only: knockouts depend on stocks and ring-outs.

## Development and validation

Open `project.godot` with Godot 4.3 or later (Compatibility renderer). Run `python tests/check_assets.py` and `python tests/check_release_ready.py`. Run the Godot headless smoke probe and graphical tests before changing gameplay or artwork. See [current checkpoint](docs/CURRENT_STATE.md), [release gates](docs/FINAL_RELEASE.md), [combat design](docs/COMBAT_SYSTEM.md) and [project skill](.agents/skills/smashfrnds/SKILL.md), [AGENTS.md](AGENTS.md) and [SKILLS.md](SKILLS.md).

Graphical CI uses software rendering. It cannot certify pixel-perfect artwork or FPS on every GPU. The original game and asset history are preserved in Git; source documentation and development screenshots are excluded from exported builds.
