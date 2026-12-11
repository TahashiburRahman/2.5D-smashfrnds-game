---
name: smashfrnds-arena-geometry
description: Integrate or review SmashFrnds stage backgrounds, platform collision, jump reach, screen-edge falls, and safe respawns in Godot 4.3.
---

# Stage art and collision

Keep the full-resolution approved background as the reference. Identify the painted top of the lower deck and the visible lips of upper ledges. Convert raster positions into the actual arena coordinate space before changing collision; do not position an invisible ledge against a decorative shelf or a shadow. Validate against the cropped/scaled in-game image, not just against the raw art. New stage effects are visual unless the user explicitly asks for hazards.

A stage is ready for local use when:

- Both fighters have safe starts and respawns; they face toward the center.
- Every supported fighter reaches both one-way platforms from below, can pass through, land, and drop back to the floor without HP loss.
- Walking off a real arena edge costs exactly 25 HP once, with opposite-side respawn at positive HP and no respawn after a KO.
- The smallest touch layout and strongest foreground lighting still make the platforms and characters easy to distinguish.
- Existing arenas pass their baseline collision checks. Keep unnegotiated stage IDs offline; do not let a local map change the normal LAN handshake or ordering.

Use `tests/ramp_collision_probe.gd` as the baseline, and use the [Arena Lab invocation](../../../docs/ARENA_LAB.md) with `--arena-lab-only --smashfrnds-lan-preview` for Ferry Ghat and Storm Observatory. Report base and new coverage separately. Keep the lossless source art with the creator; if using a WebP in-game, inspect the resulting floor edges and gradients in a real capture before accepting it.

Reference: [Godot 4.3 CanvasItem and texture filtering](https://docs.godotengine.org/en/4.3/classes/class_canvasitem.html). [godot-gamedev](https://github.com/setcodes/gamedev-skills/tree/main/skills/godot-gamedev) is optional reading for version-matched, behavior-first verification.
