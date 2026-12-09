# Six-character animation checkpoint — 2026-12-09

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

## Prepared artwork and move concepts

| Fighter | Light | Heavy | Block | Dodge |
|---|---|---|---|---|
| Aegis | Radiant Fist | Guardian's Judgment | Aegis Barrier | Guardian Dash |
| Blaze | Flame Jab | Inferno Punch | Flame Guard | Ember Dash |
| Dune | Sandshot | Sandstorm Arrow | Dune Barrier | Mirage Dash |
| Frost | Ice Shard | Glacial Prison | Crystal Barrier | Frozen Glide |
| Meilin | Gale Palm | Cyclone/Wind Strike (generated palm thrust) | Wind Veil | Zephyr Step |
| Nyx | Venom Slash | Toxic Crossstrike | Shadow Guard | Venom Step |

Actual generated dimensions 1024x1024, 16 poses in a 4x4 grid, 256px cells; true RGBA. Converted from six uploaded Gemini WebP images, removed distant detached fragments and cleared one-pixel cell borders. Some source effects reach boundaries; check them in gameplay. No upscaling. Proposed per-fighter metadata: grid 4x4, cell 256x256, anchor [128,224], display_cell_height 172.8. Preserve global legacy defaults and existing clips. Four pending fighters remain 512x512. New move concepts are visual only: ranged projectiles, freeze/slow, poison, ground slam area damage and distinct guard/dodge mechanics have not been implemented. No runtime tests of these six until local install.

## Handover

Package prepared as SmashFrnds-six-animations.zip, including six cleaned PNGs, manifest checksums and install_animations.py. Download from the conversation, extract to Downloads, run installer from repository root on develop/v0.1.1-hd-visuals with clean tracked files. It verifies original blob hashes, package hashes, PNG dimensions and current metadata, installs six assets and updates docs, runs existing asset checker, restores originals on failure. It never pushes or modifies main. Import Godot and play before staging explicit assets/metadata/docs and pushing. Continue Shade (dark magic), Thorn (nature), Titan (strength), Volt (electricity). Do not redo six sheets unnecessarily.

Prior approved main/dev baseline e3d4a84687941a60fdfc4b25169cf960c7356ecc passed CI 48280246285. Original backup remains 5b4e3a4.
