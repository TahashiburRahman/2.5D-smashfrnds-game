# Reusable asset generation prompts — SmashFrnds V0.1.1

Owner uses Gemini, assistant validates before integration. Keep source files and rejected candidates outside repo. Portraits/maps are already integrated. **Use the animation prompt next, starting with Blaze only.**

## Animation prompt (next)
Attach original animation sheet and corresponding approved HD portrait in Gemini. Paste:

> Act as a senior AAA game animator for SmashFrnds V0.1.1, a semi-realistic 2.5D platform fighter in Godot 4. Recreate the original sprite sheet using the approved HD character portrait. Preserve identity, face, hairstyle, costume, accessories, palette, realistic anatomy, proportions, lighting and materials across all poses. Sharp natural movement, no pixel art, cartoon, extra limbs or costume changes.
>
> Exactly 4 columns and 4 rows, 16 equally sized cells. Target native 2048x2048 PNG RGBA, 512x512 per cell. Genuine transparent alpha, no baked checkerboard, grid lines, borders, captions, numbers, ground shadows, environment or HUD. All poses fully inside cells, padding around extremities, no overlap/cropping. Facing right, consistent scale, horizontal center x=256, grounded foot anchor y=448. Preserve natural airborne and knockout positions; no independent stretching.
>
> Row 1: Idle 1, Idle 2, Run 1, Run 2.
> Row 2: Run 3, Run 4, Jump, Fall.
> Row 3: Light attack preparation, Light attack strike, Heavy attack preparation, Heavy attack strike.
> Row 4: Block, Dodge, Hit reaction, Knockout.
>
> Preserve order and purpose. No gameplay screenshot, promotional poster or character selection screen. Return only transparent sprite sheet. If exact native resolution or alpha is unavailable, do not claim it was achieved.

### Existing clip mapping (zero-based row-major)
| Clip | Frames | FPS | Loop |
| --- | --- | --- | --- |
| idle | 0,1 | 3 | yes |
| run | 2,3,4,5 | 9 | yes |
| jump | 6 | 1 | no |
| fall | 7 | 1 | no |
| light_attack | 8,9,8 | 10 | no |
| heavy_attack | 10,11,10 | 7 | no |
| block | 12 | 1 | yes |
| dodge | 13 | 1 | no |
| hit | 14 | 1 | no |
| knockout | 15 | 1 | no |

Keep this order/FPS for first pilot. More unique poses later.

### Integration example
For a confirmed 2048x2048 atlas with 512px cells and aligned [256,448] anchor, update only the matching fighter entry in animations.json (example, not a claim that output exists):
```json
{
  "id": "blaze",
  "sheet": "blaze_animations.png",
  "grid": {
    "columns": 4,
    "rows": 4,
    "cell_width": 512,
    "cell_height": 512,
    "index_base": 0,
    "order": "row-major"
  },
  "anchor_px": [256, 448],
  "display_cell_height": 172.8
}
```
Keep other entries and global clips/fallback; update/remove obsolete source_pose_size_px_range only if appropriate. Actual visible figure size must match gameplay; display_cell_height describes cell height, not body height. Stage specific sheet and metadata plus intended docs/tests. Run checker, import, smoke, CI and manual pilot before other sheets.

## Portrait prompt (completed, reusable)
> Recreate this original SmashFrnds fighter as a premium semi-realistic 2.5D game sprite. Preserve identity, costume, accessories, hairstyle, palette, facing and stance. Realistic anatomy, sharp face, natural fabric and detailed materials. Target 1024x1024 native PNG RGBA, genuinely transparent, full head-to-toe, centered with padding, no cropped limbs, labels, shadows, scenery or UI. Add real detail rather than interpolate old pixels. Return only standalone character.

All ten current files are 1024x1024; per-entry roster canvas metadata already updated.

## Map prompt (replacements completed; native 4K optional later)
> Recreate the attached SmashFrnds arena as a premium photorealistic 2.5D environment with detailed textures, realistic lighting/reflections/shadows and cinematic depth. Preserve original theme, camera, framing, normalized main platform edges/surface and both floating platform positions/widths, gaps and readable playable surfaces. Do not add, remove or move platforms. Target native 3840x2160 PNG, exact 16:9; no borders, watermarks, characters, text or HUD. Return only environment artwork. No fake native 4K by interpolation.

Current maps are 1344x756 generated JPEGs converted/upscaled to 1920x1080 PNG. Not native Full HD/4K; verify F3 and actual visual/performance acceptance.

## Review rules
Inspect actual bytes, dimensions, format, real transparency, frame content and geometry, not just filename or generator claims. Reject or request regeneration when needed. Normalize without distorting poses; disclose lower native resolution. Keep filenames lowercase and metadata matched. Main is the approved portrait/map checkpoint; do animation integration only on develop/v0.1.1-hd-visuals. Original V0.1.0 is on backup/v0.1.0-core.
