# SmashFrnds fighter animation atlases

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

At the V0.1.1 checkpoint all ten atlases remain legacy AI-generated 512x512 PNG sheets (4x4 of 128x128 RGBA cells). The portraits are now 1024x1024, but these sheets drive actual gameplay. This is the remaining major pixelation bottleneck.

Runtime automatically creates SpriteFrames using scripts/catalog.gd and animations.json. Global grid/anchor/clips are legacy fallback, per-fighter overrides supported. No manual editor resource creation required. Legacy anchor [64,112], scale 1.35; target 512px cell anchor [256,448], scale 0.3375 at default logical display cell height 172.8. KO inherits transform.

## Next: Blaze pilot
Use original sheet and current HD blaze.png in Gemini, prompt in [ASSET_GENERATION.md](../../../docs/ASSET_GENERATION.md). Target 2048x2048 RGBA, 4x4 cells, same order:

| Row | Col 1 | Col 2 | Col 3 | Col 4 |
| --- | --- | --- | --- | --- |
| 1 | 0 idle 1 | 1 idle 2 | 2 run 1 | 3 run 2 |
| 2 | 4 run 3 | 5 run 4 | 6 jump | 7 fall |
| 3 | 8 light prep | 9 light strike | 10 heavy prep | 11 heavy strike |
| 4 | 12 block | 13 dodge | 14 hit | 15 knockout |

Inspect real dimensions, alpha, pose content and anchor. Update only approved fighter metadata with actual values; preserve clip timing and other nine sheets. Test mixed HD/legacy before rollout. Expanded frame counts later. Source CI passed with legacy sheets; HD visual tests pending. See [handover](../../../docs/HANDOVER.md).

## Branch policy
Main holds the owner-approved portrait/map checkpoint with these legacy atlases. Commit animation replacements only on develop/v0.1.1-hd-visuals until approved. Original V0.1.0 rollback: backup/v0.1.0-core at 5b4e3a4.
