# SmashFrnds — V0.1.1 HD visuals (development)

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

Original Godot 4.3+ platform fighter with 2D physics and semi-realistic 2.5D raster artwork. Main now contains the owner-approved interim V0.1.1 portrait/map checkpoint. Continue animation development on develop/v0.1.1-hd-visuals; do not promote further changes without approval. Original V0.1.0 is preserved at 5b4e3a4 on backup/v0.1.0-core and develop/v0.1.0-core-game. This is not the final V0.1.1 release.

**New developer or AI assistant? Read [AGENTS.md](AGENTS.md) and [docs/HANDOVER.md](docs/HANDOVER.md) first.** No prior chat is required. [HD visual plan](docs/HD_VISUAL_PLAN.md) · [Reusable generation prompts](docs/ASSET_GENERATION.md) · [Validation record](docs/VALIDATION.md).

## Current development checkpoint — 2026-12-09

| Component | State |
| --- | --- |
| HD pipeline | Complete, source CI passed (5099269) |
| Portraits | 10/10 replaced, native file dimensions 1024x1024 RGBA (4246afa) |
| Maps | 3/3 replaced, 1920x1080 PNG upscaled from 1344x756 JPEG (15e7692); not native HD/4K |
| Gameplay atlases | 0/10 replaced; original 512x512 sheets remain |
| Next task | Validate Blaze HD animation pilot before rolling out to remaining nine |
| V0.1.1 release | Not built or published; manual visual/performance checks remain open |

13/23 replacement PNGs committed (56.5% by file count, not total development completion). Latest asset checkpoint 15e7692 passed [source CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48278212628). The owner reported successful local asset validation, import, launch and map check; exact F3 alignment and FPS measurements are not recorded. The published executable and current screenshot gallery are still V0.1.0.

## Windows download — V0.1.0 backup only
[Download SmashFrnds V0.1.0 for Windows x64 (build 4)](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/download/v0.1.0-dev.4/SmashFrnds-v0.1.0-windows-x64.zip)

Extract the ZIP and launch `SmashFrnds-v0.1.0.exe`; Godot is not required to run the executable. [Release notes, SHA256 checksum and runtime logs](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.4). This build contains the tested game code at `1ab1855`; subsequent changes are screenshots and documentation only.

<!-- screenshot-gallery:start -->
## In-game screenshots

Historical 1280 × 720 Godot viewport captures of V0.1.0, before the HD asset replacements, produced by automated gameplay input. These are not current V0.1.1 screenshots.

### Character selection
![SmashFrnds character and arena selection](docs/screenshots/01-character-selection.png)

### Player vs CPU — Forest Ruins
![SmashFrnds player versus CPU gameplay](docs/screenshots/02-player-vs-cpu.png)

### Local multiplayer — Golden Bazaar (compact controls guide)
![SmashFrnds local two-player gameplay with compact controls guide](docs/screenshots/03-local-multiplayer.png)
<!-- screenshot-gallery:end -->

## Run
1. Clone the repository or switch to `main` and pull the current playable portrait/map checkpoint. For animation development switch to `develop/v0.1.1-hd-visuals`. See [local commands](docs/HANDOVER.md#local-windows-workflow). Original V0.1.0 is available on `backup/v0.1.0-core`.
2. Import `project.godot` in Godot 4.3 or newer and wait for assets to import. For command-line launches, first run `godot --headless --editor --import --path .` (use your actual executable path).
3. Press F5 or run `godot --path .`. Choose a match mode, both fighters, and an arena.

## Implemented in source
- All 10 fighters and 3 maps selectable; new portraits, replacement arenas and ten legacy animation clips per fighter read from existing JSON.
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
Install matching Godot export templates, create builds/, then Project > Export > Windows Desktop. CLI: godot --headless --path . --export-release "Windows Desktop" builds/SmashFrnds-v0.1.0.exe. The currently published executable is V0.1.0 development build 4. Project version and old Windows packaging workflow still identify V0.1.0; update them only at the V0.1.1 release gate.

## Known limitations
Map art is static, with estimated collision geometry. Animation art is prototype resolution with some costume differences and single-frame states. Attacks use approximate directional range checks. No audio, unique specials, online play, controllers, ledge grabs or final balance. The owner approved the interim portrait/map checkpoint on main; these limitations are still future work, not claims of a fully finished commercial game.

## Automated development build
The Windows CI pipeline imports the project, validates assets, runs the shared runtime probe, exports an x86-64 EXE, and launches that exported EXE with --headless -- --smashfrnds-smoke. A successful pipeline may publish a versioned unsigned development prerelease; see GitHub Actions and Releases for actual results. Headless checks are not a substitute for the interactive checklist. The owner authorized the V0.1.0 core promotion and now the interim V0.1.1 portrait/map promotion. Future animation changes require their own tests and approval. The old Windows publishing workflow targets the historical core branch; the HD source CI is separate.

## V0.1.1 HD visual development
The owner generates images with Gemini; the assistant reviews real pixels, normalizes accepted artwork, adjusts metadata, tests and commits on the HD branch. Portraits then maps were completed in the owner's chosen order. The pipeline supports per-fighter atlas grid, anchor, clip and display-height overrides. The next task is a single Blaze HD animation pilot. The original animations still drive gameplay. Expanded frame counts, native 4K maps, final quality/FPS checks and a new Windows release remain future work.

## Branch policy
- `main`: approved playable portrait/map checkpoint, with legacy gameplay animations.
- `develop/v0.1.1-hd-visuals`: ongoing animation work; initially synchronized with main at the promotion.
- `backup/v0.1.0-core`: original playable checkpoint 5b4e3a4, preserved without changes.
- `develop/v0.1.0-core-game`: original historical development branch.

The handover commit 217871b passed [CI 48279688433](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48279688433). Promotion is documentation-only relative to that tested tree; no asset or source changes. New Windows build and final acceptance remain open.
