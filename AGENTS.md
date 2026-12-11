# SmashFrnds — developer and AI handoff

Start with the [V4 checkpoint](docs/V4_CHECKPOINT.md) and [skill index](SKILLS.md); open only the skill and source relevant to the task. Git commits, test receipts, and artifact contents supersede prior chat summaries. V2 and v1.5.0 evidence is historical, not coverage for V4.

## Contract
- Godot 4, GDScript, 1280×720 logical coordinates, Compatibility rendering. Ten standard fighters and three standard arenas; Taal and two more arenas remain offline in Taal Lab. Preserve the accepted 1.25× scale, foot anchors, 100 HP, zero-HP KO, 25 HP arena-fall penalty with opposite-side nonlethal respawn, and health-based timeout, player controls and distinct signature abilities.
- Read combat profiles and shared geometry before adjusting movement, skills, hitboxes or timing. Animation release frames are physics driven; use existing projectile sweep and status-effect systems rather than duplicating them.
- Preserve the approved HD artwork and cinematic loading banner; verify image hashes, grid, anchor and alpha. The banner is key art, not a gameplay screenshot. Keep only runtime-used assets in the export. Use real Godot viewport captures for README.
- Maintain graphics presets and the F4 FPS display. Avoid hardware-specific performance claims without measurements.
- Check the branch, clean staged changes, and current SHA before edits. Never force-update an active branch, reset user work, or replace an existing stable release. The obsolete backup branch has been retired.
- Test asset contracts, source import/smoke, graphical animation/UI, 45 crossmatch pairings and exported Windows EXE as applicable. Report exact observed results and pending tests separately.

## Mobile touch controls

- Android and iPhone share `scripts/mobile_controls.gd`. The movement diamond is Jump, Left/Right, Down. The attack diamond is Block, Heavy/Light, Dodge. Keep the four-by-four defaults and mirror both groups for left-handed play.
- In **Pause → Edit Touch Layout**, tap to select a button, drag to move it, and use Size and Opacity for that selection. **Done** saves its settings; **Reset All** clears per-button overrides without changing the global defaults. Preserve existing saved positions and fall back safely on invalid config types.
- Run `tests/mobile_input_probe.gd`, `tests/mobile_custom_collision_probe.gd`, `tests/iphone_touch_probe.gd`, and `tests/iphone_adaptive_layout_probe.gd` with Godot 4.3. Check both handednesses and test hit radius, release, save/reload, and reset. Source simulations are not physical-device results.

## Release workflow

- Freeze and record the candidate SHA before exporting. Keep README, changelog and checkpoint claims tied to the exact artifact tested; a docs-only commit does not create a new runtime.
- V4 submission remains private unless the owner authorizes publication and the applicable validation gates pass. Do not alter main, overwrite a published binary, or substitute an iOS project/archive from another version.
- Use the [V4 checkpoint](docs/V4_CHECKPOINT.md) for active work, [historical release gates](docs/FINAL_RELEASE.md) for v1.5.0, and [LAN preview](docs/V2_LAN_PREVIEW.md) for shared networking behavior. No public matchmaking or infrastructure is required for LAN.
