# AGENTS.md — SmashFrnds development contract

## Objective
Build an original Godot 4 platform fighter. V0.1.0 focuses on the local core match loop, not online play or final artwork.

## Workflow
- V0.1.0 is promoted to main with owner approval. Retain develop/v0.1.0-core-game as history. Create a fresh versioned development branch from main for future work; do not merge new changes without owner approval.
- Read README.md, CHANGELOG.md, docs/TEST_PLAN.md and docs/VALIDATION.md before edits.
- Inspect git status and branch. Do not force push, hard reset or delete assets to fix routine conflicts.
- Make scoped changes; update CHANGELOG.md and validation notes with actual test outcomes, known bugs and next steps.
- Do not commit .godot/, builds/, executable files or unapproved third-party assets.

## Asset contracts
- assets/characters/roster.json is the source of truth for 10 IDs and portrait names (384x448 PNG).
- assets/characters/animations/animations.json supplies 4x4 row-major 128x128 cells, anchor (64,112), right-facing, 10 clip definitions and sheet paths. Atlases are 512x512. Do not guess clip order.
- assets/maps contains forest_ruins_arena.png, golden_bazaar_sunset_arena.png, sunset_neon_rooftop_arena.png (1672x941). No nested maps/maps folder.
- Preserve paths, IDs and asset art. No copyrighted franchise assets.

## Architecture
catalog.gd: asset loader, stage coordinates and SpriteFrames cache.
fighter.gd: movement, combat state, AI, damage, stocks. Physics drives displacement; visuals do not.
main.gd: menus, stage physics, hit resolution, HUD, pause and results.
Use explicit timers, typed GDScript where practical and small testable changes. Do not claim tests pass unless executed.

## Next checkpoint
V0.1.0 build 4 passed automated Windows import, source and exported EXE probes and graphical screenshot capture. Keep main stable; complete the remaining manual acceptance checklist, tune platform geometry and CPU as needed, and plan V0.1.1 on a new development branch. Do not claim unrecorded manual checks as passed.

## Build gate
The shared runtime probe lives in scripts/runtime_probe.gd and runs in both source and the exported Windows game. Keep CI green, do not bypass the build gate, and label automated prereleases as development builds. Manual visual and gameplay tests remain mandatory before stable release.

## Screenshot gallery
Use tests/capture_screenshots.gd in a graphical Godot session (not headless) to refresh the three README images. Never replace real captures with mockups. Keep all gallery files in docs/screenshots/.

## In-match controls
P is reserved for the shared guide; P1 heavy attack is G. The button sits inside the timer; the two compact guide panels must fit the marked gaps (left x=356..484, right x=792..922, y=20..116 at 1280x720). Keep the menu, both HUD guide panels, README and runtime probe consistent when changing bindings. The guide is nonmodal and closes on pause, match end and rematch.

## Health and match ending
HP bars visualize clamp(100 - damage, 0, 100) and reset on respawn. Do not add HP-based elimination without explicit approval; the core game retains stock/ring-out rules. Freeze fighters immediately at match end, show FINISH for 0.9 seconds, then reveal results. Guard the delayed transition against stale match UI.

## V0.1.1 branch instructions
On develop/v0.1.1-hd-visuals, follow docs/HD_VISUAL_PLAN.md. Preserve main and the original assets until an accepted HD pilot. Use native HD source renders, not interpolated legacy images. Per-fighter atlas overrides are supported; retain the current combat and collision coordinate system. Avoid caching every HD atlas at once. Do not publish or merge as V0.1.1 until the actual assets and visual/performance tests are complete.
