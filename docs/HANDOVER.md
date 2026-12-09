# SmashFrnds — developer / AI handover

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

Last verified asset checkpoint 2026-12-09: 15e7692eb700bff797012803fa60037889e1fc1c. This documentation follows that commit. Always inspect actual latest head and CI, not just this snapshot.

## Resume here
- Repository: https://github.com/TahashiburRahman/2.5D-smashfrnds-game
- Active branch: develop/v0.1.1-hd-visuals. Continue animation work there. Main now contains the approved interim portrait/map checkpoint; no further promotion without owner approval.
- Safe original V0.1.0: backup/v0.1.0-core at 5b4e3a4f63ad0cee02294d4f4e7ae2e965af0fac. Historical branch develop/v0.1.0-core-game is unchanged. [Playable V0.1.0 backup](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.4).
- Owner generates artwork in Gemini; assistant validates actual files, integrates metadata and code, tests, updates GitHub/docs and supplies PowerShell when needed. Owner chose portraits -> maps -> animations. No need to redo completed assets.
- **Next exact task:** receive/review blaze_animations.png or ZIP. Approve only if technically/visually suitable. Integrate Blaze alone, test mixed HD/legacy gameplay, obtain visual approval before remaining nine.
- Read AGENTS.md, README, HD_VISUAL_PLAN, ASSET_GENERATION, TEST_PLAN, VALIDATION and CHANGELOG. No prior conversation needed.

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

Verified CI runs: [pipeline 48258712010](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48258712010), [portraits 48273054678](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48273054678), [maps 48278212628](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48278212628). Owner uses Windows Godot 4.7.2; Intel HD Graphics 530 uses ANGLE fallback. No final manual acceptance, measured FPS or V0.1.1 exported EXE test yet.

## Local Windows workflow
Repo: $HOME\Downloads\smashfrnds\2.5D-smashfrnds-game. VS Code PowerShell. Prior generation folders $HOME\Downloads\characters and $HOME\Downloads\maps; confirm actual path for new files. Keep originals outside repo.

```powershell
cd "$HOME\Downloads\smashfrnds\2.5D-smashfrnds-game"
git status
git fetch origin
git switch develop/v0.1.1-hd-visuals
git pull --ff-only origin develop/v0.1.1-hd-visuals
git log -1 --oneline
```

Do not discard tracked changes. Untracked .vscode/, *.png.import and *.gd.uid are expected; stage only intended paths. Do not git add -A. Close game before replacing assets. Windows case-insensitivity means copying to known lowercase destination works; use lowercase for Linux CI.

```powershell
python tests/check_assets.py
$godot = Get-ChildItem "$HOME\Downloads" -Recurse -Filter "Godot_v4.7.2-stable_win64_console.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $godot) { throw "Godot not found; locate actual executable." }
& $godot --headless --editor --import --path .
& $godot --headless --path . --script tests/smoke_test.gd
& $godot --path .
```

Check exit codes and logs after each step; do not push if validation fails. Import whenever assets change. F3 collision overlay, P guide. On success stage explicit filenames, git diff --cached --stat, git commit, git push origin develop/v0.1.1-hd-visuals; verify remote head and CI.

## Assets and source
Ten IDs: aegis, blaze, dune, frost, meilin, nyx, shade, thorn, titan, volt.
- assets/characters/<id>.png: portraits, current 1024x1024 RGBA, roster.json per-entry canvas_px; preserve IDs.
- assets/characters/animations/<id>_animations.png: legacy 512x512, 4x4, 128 cells. animations.json global grid/anchor/clips plus fighter entries. Per-fighter overrides supported. See ASSET_GENERATION for exact mapping and example.
- assets/maps/forest_ruins_arena.png, golden_bazaar_sunset_arena.png, sunset_neon_rooftop_arena.png: current 1920x1080 upscaled, not native 4K.
- scripts/catalog.gd: assets, stage geometry and metadata; fighter.gd: movement/AI/combat; main.gd: match/UI/hit resolution; runtime_probe.gd: test logic. tests/check_assets.py, smoke_test.gd, capture_screenshots.gd. project.godot: 1280x720 logical, canvas_items, GL Compatibility. Preserve geometry rather than changing viewport to 4K.

## Preserve gameplay
Local 1v1 and Player vs CPU, 10 fighters/3 arenas, double jump, drop through, light/heavy, block, dodge, percent knockback, 3 stocks/3 min, ring-out, respawn, pause, results and rematch. HP bars visual only (zero does not KO). Gold FINISH freezes for 0.9s before results. Guide fits marked gaps next to timer.
| Action | P1 | P2 |
| --- | --- | --- |
| Move | A/D | Left/Right |
| Jump | W | Up |
| Drop | S+W | Down+Up |
| Light | F | J |
| Heavy | G | K |
| Block | H | L |
| Dodge | R | U |
| Guide | P | P |
| Pause / debug | Esc / F3 | Esc / F3 |

## Exact next action
1. Review Blaze candidate: actual PNG signature, dimensions, real alpha (not baked checkerboard), 4x4 layout, exact order, full contained poses, no adjacent bleed, costume/face consistent, native detail. Report any generator shortfall; do not claim 2048 if smaller.
2. If acceptable, keep source backup, normalize spacing/feet without distortion, update only matching fighter entry in animations.json to actual verified cell dimensions and anchor. Target 2048x2048 / 512 cells / [256,448]. Preserve global fallback and existing clip timing. Other nine atlases unchanged. Keep visual world scale close to current hitboxes.
3. Commit only Blaze sheet, animations.json and needed docs/tests. Run Python, import, probe and exact CI. Test mixed HD/legacy both modes, every state, mirrored feet, attacks and map alignment. Get owner visual approval before remaining nine.
4. Repeat other nine. Capture real gallery, check larger screens and measure FPS/memory on actual hardware. Later enhancements: expanded 40–64 poses, native 4K sources. Update version, build workflow and exported EXE only at release gate.
5. No main merge without explicit owner approval; update documentation after each milestone.

## Rollback
For the approved interim portrait/map baseline, ensure no conflicting tracked edits, run git fetch origin, git switch main, git pull --ff-only origin main; reimport and run. For original V0.1.0 play, use git fetch origin then git switch --track origin/backup/v0.1.0-core (first time only; subsequently git switch backup/v0.1.0-core), or use the published backup build. The original commit can also be inspected without changing branches via git show 5b4e3a4. To undo rejected HD changes, inspect history and use targeted git revert commit or restore a specific tracked asset from accepted checkpoint with owner approval, plus matching metadata. Never force push, hard reset or blindly revert the whole branch.

## Copyable new-chat instruction
Continue SmashFrnds from https://github.com/TahashiburRahman/2.5D-smashfrnds-game on develop/v0.1.1-hd-visuals. Read AGENTS.md and docs/HANDOVER.md first, then inspect latest head and CI. Main is my approved interim portrait/map baseline; original V0.1.0 rollback is backup/v0.1.0-core at 5b4e3a4. Follow the recorded next action; don't redo completed assets or merge main without my approval. I generate artwork with Gemini; you validate, integrate, test and update the repo/documentation.

## Approved main checkpoint
Owner explicitly requested promoting the completed portrait/map stage while working on animations. Both main and HD development are synchronized at the docs-only promotion checkpoint. All ten legacy animation sheets remain. Handover 217871b passed CI 48279688433. To play current main, close game and use PowerShell:

```powershell
cd "$HOME\Downloads\smashfrnds\2.5D-smashfrnds-game"
git fetch origin
git switch main
git pull --ff-only origin main
git status
git log -1 --oneline
```

Reimport before play. Before replacing or committing animations, switch back to develop/v0.1.1-hd-visuals and pull it. Preserve both main and original backup until further explicit approval. No V0.1.1 EXE is published.
