# V0.1.1 — HD visual overhaul

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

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

## Goals
Legacy 128x128 cells contain character figures only 21–85 px tall across all poses; enlarging cannot restore detail. Original portraits 384x448, maps 1672x941. Keep 1280x720 canvas_items reference coordinates for gameplay/HUD; source resolution is independent. Semi-realistic 2.5D, natural anatomy, consistent costumes and detailed materials. Owner generates images with Gemini; assistant validates and integrates. Prefer native detail and consistent renders, not interpolated pixels.

## Revised production order
1. HD pipeline — complete: per-fighter grid, anchor, clips and display-height overrides; linear filtering; match cache clearing; tests.
2. Portraits — all ten integrated and initially accepted.
3. Maps — all three experimental replacements integrated; native 4K source quality, F3 alignment and performance acceptance remain open.
4. **Next: Blaze pilot.** Original atlas plus current HD portrait as references. Keep exact 4x4 layout, inspect actual transparency, dimensions, identity, pose order, anchors and margins. Test one HD fighter vs legacy opponent on Neon Rooftop in both modes. Owner approves visuals before other nine.
5. Roll out other nine using the same accepted process. Keep ten clips and FPS for initial pilot. Expanded 40–64 poses (8–12 run, 4–8 attack and additional state frames) later if approved.
6. Compare real gameplay at 1080p, 1440p, 4K where available, F3 platform lines, memory, load time, input and measured FPS (60 FPS target where feasible on Intel HD 530).
7. Update version, new Windows export and screenshot workflow; test standalone EXE and get owner approval before main merge.

## Technical contract
Portraits use per-entry canvas_px in roster.json. Initial HD atlas target 2048x2048 transparent PNG, 4x4 row-major, 512x512 cells, center x=256, grounded feet y=448, consistent body scale. Keep natural airborne/KO poses. Only accepted actual dimensions/anchors go into per-fighter animations.json overrides; global values remain legacy fallback. Catalog computes offset = cell center - anchor and scale = default logical height 172.8 / source cell height. Max atlas 4096x4096 (64 MiB uncompressed RGBA before mipmaps); bound active atlas references and measure. Preserve collision and attack timings. Map target native 3840x2160, exact 16:9 and normalized platforms unchanged; current maps are upscaled instead. Preserve paths and provenance. Full acceptance required before release.

See [generation prompts](ASSET_GENERATION.md), [handover](HANDOVER.md) and [test plan](TEST_PLAN.md).

## Interim promotion
Owner approved main containing the tested portrait/map stage. Original V0.1.0 rollback branch backup/v0.1.0-core remains at 5b4e3a4. Next animation work remains on develop/v0.1.1-hd-visuals. Final animation merge, release and quality gates still require separate approval.
