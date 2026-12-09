# AGENTS.md — SmashFrnds development contract

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

## Start here
Read docs/HANDOVER.md, README.md, docs/HD_VISUAL_PLAN.md, docs/ASSET_GENERATION.md, CHANGELOG.md, docs/TEST_PLAN.md and docs/VALIDATION.md before editing. Inspect current branch, HEAD, diff and CI; this checkpoint may be superseded by later commits. Repository is the source of truth, not prior chat memory.

- Repository: TahashiburRahman/2.5D-smashfrnds-game.
- Active branch: develop/v0.1.1-hd-visuals. Continue here.
- Main: owner-approved interim V0.1.1 portrait/map baseline. Original V0.1.0 rollback: backup/v0.1.0-core at 5b4e3a4f63ad0cee02294d4f4e7ae2e965af0fac; historical branch develop/v0.1.0-core-game remains unchanged. Animation changes stay on develop/v0.1.1-hd-visuals until further explicit approval.
- Last verified asset checkpoint 15e7692eb700bff797012803fa60037889e1fc1c, CI 48278212628 success. Handover 217871b also passed CI 48279688433. Owner then authorized an interim main promotion with docs-only updates.
- User chose portraits, then maps, then animations. Ten portraits and three maps committed; all ten atlases unchanged. NEXT: receive/review Blaze HD animation pilot. Do not redo accepted work or roll out all nine other sheets before pilot approval.
- Owner generates assets in Gemini to conserve image-generation usage. Review uploaded ZIPs/images and handle metadata, integration, tests and repo updates. Give precise Windows PowerShell instructions when changes must be local.

## Workflow
Preserve main, existing asset IDs, paths, gameplay and controls. No main merge, force push, hard reset, old-release deletion or destructive cleanup without explicit owner approval. Check git status and branch, use fast-forward pull and targeted staging; do not use git add -A. Leave untracked .vscode/, *.png.import and *.gd.uid alone unless a deliberate policy change is agreed. Do not commit .godot/, builds/, Godot executables or caches. Keep original generation files outside repo.

Record changes, actual test evidence, known issues and next step in README, CHANGELOG, VALIDATION and HANDOVER. Never claim tests passed without execution/evidence. Keep V0.1.0 version labels/old export workflow until the V0.1.1 release gate; do not publish an HD build with an old version.

## Asset contracts
- Roster: ten lowercase IDs/filenames. Current per-entry canvas_px [1024,1024]; global 384x448 canvas and anchor are legacy fallback, not current portrait dimensions.
- Animations: ten legacy 512x512 RGBA atlases, 4x4 cells of 128x128, anchor [64,112], right-facing, ten clips. New accepted sheets override grid, anchor_px, clips and/or display_cell_height in the respective fighter entry. First target 2048x2048 RGBA, 4x4 of 512px cells, anchor [256,448], original frame order and FPS. See docs/ASSET_GENERATION.md.
- Inspect actual dimensions/format/alpha, all poses and margins. RGBA type alone does not prove transparency. No baked checkerboards, overlap, cropping, costume changes or fake HD by mere interpolation. Update metadata to actual verified values, not requested values.
- Maps: three existing lowercase paths, current 1920x1080 PNG converted/upscaled from 1344x756 JPEG; not native 4K. Check F3 collision alignment; don't silently change geometry. Preserve provenance and original semi-realistic style; no copyrighted franchise assets.

## Architecture
- project.godot / scenes/main.tscn: Godot 4.3+ GL Compatibility, 1280x720 logical coordinates, canvas_items stretch. Owner uses Windows Godot 4.7.2, Intel HD 530 with ANGLE fallback. Avoid unnecessary renderer switches.
- scripts/catalog.gd: asset paths, map geometry, metadata overrides, SpriteFrames cache. visual_settings computes offset = cell center minus foot anchor; scale = display cell height / source cell height (default 172.8). KO copies fighter transform. Preserve world size/hitboxes. Match cache cleared at start; measure actual memory, don't assume.
- scripts/fighter.gd: CharacterBody2D movement, AI, combat, damage, stocks. Physics drives displacement. scripts/main.gd: menus, HUD, stage, hits and lifecycle.
- tests/check_assets.py checks PNG signature/CRC/dimensions/RGBA/metadata, not visual content. scripts/runtime_probe.gd and tests/smoke_test.gd exercise gameplay. tests/capture_screenshots.gd captures actual rendered gameplay.

## Gameplay/UI invariants
P1 A/D move, W jump, S+W drop, F light, G heavy, H block, R dodge. P2 arrows move/jump/drop, J light, K heavy, L block, U dodge. P toggles both control guides; Esc pause; F3 debug. Guide inside wide timer; panels in marked gaps x=356..484 and x=792..922, y=20..116. Nonmodal, closes on pause/end/rematch. HP bars visualize clamp(100 - damage,0,100), reset on respawn; zero is not a new KO rule. Three stocks, three minutes, ring-out. Gold FINISH freezes fighters for 0.9 seconds before results. Preserve both local 1v1 and Player vs CPU.

## Gates
Run asset checker, Godot import, headless smoke and exact commit CI (.github/workflows/hd-validation.yml; Linux Godot 4.3). Check mixed HD/legacy, foot alignment, mirroring, all ten states, attack reach and F3 geometry. Inspect larger-screen clarity (1080p/1440p/4K), measure FPS/memory/input on owner hardware; 60 FPS target, not achieved claim. Current screenshot gallery is historical V0.1.0; refresh using real captures, not mockups. Old capture/Windows workflows target core branch; adapt separately for HD. V0.1.1 Windows export test, final manual acceptance, version updates and approval for the future animation promotion are still open.
