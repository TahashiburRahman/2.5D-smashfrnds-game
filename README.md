# SmashFrnds — V0.1.0

Original Godot 4.3+ platform fighting game with 2D physics and 2.5D-style raster artwork. The V0.1.0 core milestone is promoted to `main` with owner approval. The development branch `develop/v0.1.0-core-game` is retained for history. Windows build 4 passed automated source and exported runtime checks; full manual gameplay and visual acceptance remain open. The downloadable build is an unsigned development prerelease.

## Windows download
[Download SmashFrnds V0.1.0 for Windows x64 (build 4)](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v0.1.0-dev.4/SmashFrnds-v0.1.0-windows-x64.zip)

Extract the ZIP and launch `SmashFrnds-v0.1.0.exe`; Godot is not required to run the executable. [Release notes, SHA256 checksum and runtime logs](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.4). This build contains the tested game code at `1ab1855`; subsequent changes are screenshots and documentation only.

<!-- screenshot-gallery:start -->
## In-game screenshots

Actual 1280 × 720 Godot viewport captures from an automated graphical game session using the current assets and scripted player input.

### Character selection
![SmashFrnds character and arena selection](docs/screenshots/01-character-selection.png)

### Player vs CPU — Forest Ruins
![SmashFrnds player versus CPU gameplay](docs/screenshots/02-player-vs-cpu.png)

### Local multiplayer — Golden Bazaar (compact controls guide)
![SmashFrnds local two-player gameplay with compact controls guide](docs/screenshots/03-local-multiplayer.png)
<!-- screenshot-gallery:end -->

## Run
1. Clone the repository or switch to `main` and pull the latest code.
2. Import `project.godot` in Godot 4.3 or newer and wait for assets to import. For command-line launches, first run `godot --headless --editor --import --path .` (use your actual executable path).
3. Press F5 or run `godot --path .`. Choose a match mode, both fighters, and an arena.

## Implemented in source
- All 10 fighters and 3 maps selectable; original portraits and 10 animation clips per fighter read from existing JSON.
- Local 1v1 and player vs CPU; running, double jump, drop through upper platforms, light/heavy attack, block, dodge, damage percentage, hitstun and knockback.
- Three stocks, three minutes, ring-out, respawn protection, HUD, pause, rematch and match results.
- Basic CPU movement, attacks, guarding and recovery. Aegis/Titan are heavier; Nyx/Shade are faster. Other moves are shared.
- Windows Desktop export preset (embedded PCK, JSON included).

## Keyboard controls
| Action | Player 1 | Player 2 |
| --- | --- | --- |
| Move | A/D | Left/Right |
| Jump / double jump | W | Up |
| Drop through upper platform | S+W | Down+Up |
| Light attack | F | J |
| Heavy attack | G | K |
| Show / hide control guide | P | P |
| Block (hold) | H | L |
| Dodge | R | U |
| Pause | Esc | Esc |
| Platform debug | F3 | F3 |

During a match, click the small [P] GUIDE button inside the timer or press P. The P1 and P2 panels fit the two narrow gaps beside the original wide timer, leaving the arena clear. Click or press P again to hide them. The match continues while the guide is visible. P1 heavy attack remains G. Both players have a color-changing HP indicator (100 minus damage, clamped to 0–100; refills on respawn). It is a visual meter, not a new HP-based KO rule: existing stock and ring-out mechanics are unchanged. A gold FINISH! banner freezes combat and appears for 0.9 seconds before results on time-out or final stock loss. See [Releases](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases) for newer tested builds.

## Source structure
scripts/catalog.gd loads assets and stage geometry; scripts/fighter.gd owns physics and combat states; scripts/main.gd owns UI, match flow and combat resolution. scenes/main.tscn is the entry point. Do not modify the existing assets casually.

## Validation
Run python tests/check_assets.py. After importing in Godot, run godot --headless --path . --script tests/smoke_test.gd (substitute your actual Godot binary path). Follow docs/TEST_PLAN.md and record results in CHANGELOG.md. [Windows CI build 4](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48253670345) passed the asset, import, source runtime and exported Windows EXE probes. [Graphical screenshot capture](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48253670290) passed and refreshed the three gallery files. The owner ran an earlier revision locally; the complete manual acceptance checklist for the final build is not recorded as passed.

## Export
Install matching Godot export templates, create builds/, then Project > Export > Windows Desktop. CLI: godot --headless --path . --export-release "Windows Desktop" builds/SmashFrnds-v0.1.0.exe. The current verified executable is development build 4, available from the download above.

## Known limitations
Map art is static, with estimated collision geometry. Animation art is prototype resolution with some costume differences and single-frame states. Attacks use approximate directional range checks. No audio, unique specials, online play, controllers, ledge grabs or final balance. The V0.1.0 core milestone is complete for promotion to main; these limitations are future development work, not claims of a fully finished commercial game.

## Automated development build
The Windows CI pipeline imports the project, validates assets, runs the shared runtime probe, exports an x86-64 EXE, and launches that exported EXE with --headless -- --smashfrnds-smoke. A successful pipeline may publish a versioned unsigned development prerelease; see GitHub Actions and Releases for actual results. Headless checks are not a substitute for the interactive checklist. The owner authorized this V0.1.0 promotion to main. Future changes require their own tests and approval.

## V0.1.1 HD visual development
This branch prepares the HD asset pipeline, while main retains V0.1.0. The current artwork is still the original low-resolution prototype. See [HD visual plan](docs/HD_VISUAL_PLAN.md) for target resolutions, incremental pilot and acceptance gates. Per-fighter atlas grid, anchor and clips may now override the legacy defaults. No new HD artwork is included in this checkpoint.
