# Changelog

## v1.5.0

- Ten distinct signature fighters and three arenas with revised HD artwork.
- Swept projectile collisions, terrain checks, animation-synchronized strikes and improved defensive mechanics.
- Character scale 1.25×, revised character select and HUD, and cinematic loading artwork.
- Three graphics presets, FPS indicator, rendering efficiency improvements and compact runtime asset inventory.
- Comprehensive source, graphical, collision and Windows executable regression checks.


<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

## V0.1.0 — development prototype (2026-12-09)
- Re-reviewed asset-only main and development branch at 9014fddb20df78e4bfde35830367ecd6160d4d9d.
- Added Godot project, menus, selection, stage collisions, animations, two match modes, core combat, stocks, timer and results.
- Uses metadata-driven animation paths, upper-only drop-through collision layer and basic weight/speed differences.
- Added Windows export preset, test scripts, README and agent instructions.
- Asset paths and schemas reviewed against GitHub. Engine compilation, smoke tests, manual gameplay and EXE export pending.
- Next: import on development PC, resolve errors, align platform collisions and tune gameplay. No main merge.

### V0.1.0 development candidate — testing and polish
- Reviewed current development source and revalidated 23 PNGs from byte-matching local asset archives (26/26 asset blobs match GitHub).
- Added grounded contact gravity, buffered jump, short coyote window, one aerial jump after walking off, respawn state reset and improved CPU facing.
- Added ground contact shadows and damage popups; fixed simultaneous final-stock draw and result shield cleanup.
- Added shared runtime probe for source and exported game: all fighters, all stages, jump limits, attacks, guard, invulnerability, stocks, pause, timeout and CPU.
- Automated test/export/prerelease pipeline prepared. Engine unavailable locally; GitHub Actions results determine actual build status. Manual gameplay and visual polish remain pending.

### V0.1.0 development build 1 and screenshot capture
- Windows CI run 48233855219 succeeded; v0.1.0-dev.1 is published with EXE ZIP, SHA256 and runtime logs.
- Added a reproducible graphical screenshot capture test and automated README gallery publication. Gallery images are captured from the running Godot game, not composited artwork.

### V0.1.0 — in-match controls guide
- Added a floating [G] CONTROLS button below the match timer and two color-coded control panels. Click or press G to toggle both without pausing the match.
- Reserved G for the shared guide; moved P1 heavy attack to T. Updated menu and README. Guide resets on rematch, pause and results.
- Added runtime probe checks for key binding, mouse button signal, keyboard input, guide visibility and cleanup. New CI result pending; user confirmed the preceding build runs locally.

### V0.1.0 — compact timer-row controls guide
- User tested the first guide locally and requested less map obstruction and restoration of the original G attack.
- Reduced each guide from 328x278 to 192x104 reference pixels. Moved both into the top HUD row, beside a compact timer with an integrated [P] GUIDE button. Nothing extends below the existing player cards.
- P now toggles the guide; restored G for P1 heavy attack. Updated menu, HUD, README, agent instructions and test plan.
- Added geometry and revised key-binding smoke checks; scheduled refreshed graphical captures through the existing screenshot workflow. Previous build 2 passed Windows CI; this revision's tests are pending.

### V0.1.0 — marked HUD gaps, health bars and FINISH
- Restored the original wide timer (280 px) and resized guide panels to 128/130 x 96 px inside the user's two marked gaps. P toggles both; G remains P1 heavy.
- Added color-changing HP indicators to both existing player cards, derived from damage without changing stock or ring-out rules; replenish on respawn.
- Added animated FINISH! banner for 0.9 seconds before results, freezing fighters immediately on timeout or final stock loss.
- Updated runtime checks for exact guide bounds, health values, respawn and FINISH transition. Previous compact guide CI and screenshot run succeeded. New CI and visual capture pending.

### V0.1.0 — main milestone (2026-12-09)
- Latest HUD, health meters, P guide / G heavy attack and FINISH transition passed Windows CI run 48253670345, including source and exported EXE probes. Build v0.1.0-dev.4 is published with Windows ZIP, SHA256 and both test logs.
- Graphical capture run 48253670290 passed and refreshed the three README screenshots. The executable's source commit is 1ab1855; later changes are documentation/screenshots only.
- Owner approved promoting the completed V0.1.0 core milestone to main; retain the development branch and all original assets. No additional gameplay changes in this promotion.
- Full manual acceptance, final balance, higher-resolution animations, unique moves, audio and online play remain future work. The executable remains an unsigned development prerelease.

## V0.1.1 HD visual overhaul — groundwork
- Created a separate development branch from the verified V0.1.0 main checkpoint.
- Added per-fighter grid, anchor, clip and display-height overrides with legacy compatibility; KO art inherits fighter scale and offset. Explicit linear filtering and match-level atlas cache clearing.
- Updated asset validator and runtime probe to cover flexible atlas dimensions and synthetic HD anchor/scale math. Added HD source artwork production plan and separate validation workflow.
- No HD artwork replaced yet; new runtime CI pending. No main merge or V0.1.1 executable release.

### V0.1.1 — verified asset checkpoint and handover (2026-12-09)
- Pipeline commit 5099269 passed CI 48258712010.
- Owner generated all ten 1024x1024 RGBA portraits with Gemini; copied lowercase PNGs and updated per-character canvas_px. Commit 4246afa passed CI 48273054678; owner reported successful import/launch.
- Owner supplied three 1344x756 JPEG maps, converted/upscaled to 1920x1080 PNG. Commit 15e7692 passed CI 48278212628; owner reported local validation, import and gameplay check. Not native 4K; exact F3 alignment/FPS unrecorded.
- 13/23 replacement PNGs; all ten gameplay atlases unchanged. Next: Blaze 4x4 HD pilot, then other nine upon acceptance. Larger frame counts later.
- Handover and generation prompts added; active docs corrected. Docs-only checkpoint, no changes to assets, runtime or main.

### V0.1.1 — interim portrait/map checkpoint promoted (2026-12-09)
- Handover commit 217871b passed CI 48279688433. Owner explicitly approved moving the playable portrait/map checkpoint to main while animation generation continues.
- Original V0.1.0 main commit 5b4e3a4 preserved on backup/v0.1.0-core and historical develop/v0.1.0-core-game; existing executable remains available.
- Main and develop/v0.1.1-hd-visuals initially synchronized at this documentation-only promotion. All ten gameplay atlases remain legacy. Continue animation work on development only. No final V0.1.1 release or EXE yet.
