# V0.1.1 — HD visual overhaul

Status: asset pipeline groundwork; no HD artwork delivered yet. Stable V0.1.0 stays on main.

## Problem
Legacy 128x128 animation cells contain character figures only 21–85 pixels tall across all poses; enlarging them cannot restore detail. Legacy portraits are 384x448; maps 1672x941. The 1280x720 canvas_items reference coordinate system is appropriate for scalable HUD and collision geometry; replacing it with 4K coordinates alone would not improve texture fidelity.

## Art direction
Keep existing original 10 characters, costume silhouettes, and three arena themes. Aim for semi-realistic 2.5D with consistent lighting, proportions, facial details, materials, and combat silhouettes. Prefer rigged 3D source models rendered orthographically into transparent 2D frames (or consistently hand-authored HD frames). Do not enlarge low-resolution sprites and label them HD.

## Asset contract
- Portraits: true 1024x1024 RGBA source render; per-character optional canvas_px in roster.json allows incremental replacement.
- Animation: 512x512 transparent cells, typically figure ~330–350 px tall for standing pose; center x=256, foot anchor y=448, right-facing. Keep feet and scale consistent. Target 40–64 distinct poses per fighter, 8–12 run frames, 4–8 attack frames, multiple jump, fall, guard, dodge, hit and knockout poses. Preserve current ten named clips and tune fps to combat timings.
- Single atlas per fighter (up to 4096x4096), row-major, zero-based. Use 8x8 cells for 64 slots; unused cells are permitted, but clips must point only to valid authored poses. Put grid, anchor_px, clips and optional display_cell_height (default 172.8 logical px) in that fighter's animations.json entry. Existing global values remain fallback for legacy fighters. No change to hitboxes, attack timing, or stage geometry in this step.
- Arena backgrounds: native 3840x2160 16:9 artwork. Preserve existing normalized collision lines and walkable ledges; compare overlay F3 to new art. Keep paths stable.
- Import at full source resolution, linear texture filtering, no nearest-neighbor pixel enlargement. Measure memory and frame rate before committing to all 10 4K atlases. A single 4096x4096 uncompressed RGBA texture is 64 MiB before mipmaps; only active fighter atlases should be retained by the match.
- Preserve working assets until HD pilot is accepted; no copyrighted franchise artwork. Record asset provenance.

## Production stages
1. Pipeline groundwork: per-fighter resolution/clip overrides, foot-anchor math, compatible validation; CI check. 
2. Pilot: Blaze and Neon Rooftop, HD portrait, complete consistent animation set and new 4K arena. Compare screenshots at 1080p, 1440p and 4K. Verify idle, run, attacks and foot placement; test collision overlay.
3. Roll out to nine remaining fighters and two arenas only after pilot is accepted. Keep art direction consistent; avoid mixing costumes across poses.
4. Performance and visual acceptance: target smooth 60 FPS on the actual development PC; check GPU memory, load time, input responsiveness, clear HUD and visual clarity. Use real screenshots, not mockups.
5. Build and release V0.1.1 on a separate release gate after all tests and owner approval. No main merge yet.

## Current limitation
Original assets remain unchanged. This commit makes the game accept higher resolution atlases; it does not improve the art by itself. HD rendering/source model production and manual visual testing are still required.
