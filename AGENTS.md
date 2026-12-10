# SmashFrnds — developer and AI handoff

Start with [SKILLS.md](SKILLS.md), [.agents/skills/smashfrnds/SKILL.md](.agents/skills/smashfrnds/SKILL.md) and [docs/CURRENT_STATE.md](docs/CURRENT_STATE.md). These files and current Git/CI evidence supersede historical conversation summaries. Retrieve only the relevant source and tests to conserve context.

## Contract
- Godot 4, GDScript, 1280×720 logical coordinates, Compatibility rendering. Ten fighters and three arenas. Preserve the accepted 1.25× scale, foot anchors, stock/percentage mechanics, player controls and distinct signature abilities.
- Read combat profiles and shared geometry before adjusting movement, skills, hitboxes or timing. Animation release frames are physics driven; use existing projectile sweep and status-effect systems rather than duplicating them.
- Preserve the approved HD artwork and cinematic loading banner; verify image hashes, grid, anchor and alpha. The banner is key art, not a gameplay screenshot. Keep only runtime-used assets in the export. Use real Godot viewport captures for README.
- Maintain graphics presets and the F4 FPS display. Avoid hardware-specific performance claims without measurements.
- Check the branch, clean staged changes, and current SHA before edits. Never force-update an active branch, reset user work, or replace an existing stable release. The obsolete backup branch has been retired.
- Test asset contracts, source import/smoke, graphical animation/UI, 45 crossmatch pairings and exported Windows EXE as applicable. Report exact observed results and pending tests separately.

## Release workflow
Development branch: `develop/v0.1.1-hd-visuals`. Stable release: `v1.5.0`. The first stable release is published and immutable. Read docs/FINAL_RELEASE.md for its verified SHA and artifacts. For a future release, choose a new version, update version/export settings and release workflow accordingly, test the integrated commit, and obtain owner approval before publishing. Do not reuse the v1.5.0-specific workflow to publish another build. Main is available for owner-directed work; normally use development for changes that need testing. Use main and develop/v0.1.1-hd-visuals only. Historical commits and releases are not active development targets.

Read [README.md](README.md) for the game and controls, [CHANGELOG.md](CHANGELOG.md) for changes, [docs/FINAL_RELEASE.md](docs/FINAL_RELEASE.md) for gates. Update the current checkpoint after meaningful changes.
