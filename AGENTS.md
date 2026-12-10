# SmashFrnds — developer and AI handoff

Start with [SKILLS.md](SKILLS.md), [.agents/skills/smashfrnds/SKILL.md](.agents/skills/smashfrnds/SKILL.md) and [docs/CURRENT_STATE.md](docs/CURRENT_STATE.md). These files and current Git/CI evidence supersede historical conversation summaries. Retrieve only the relevant source and tests to conserve context.

## Contract
- Godot 4, GDScript, 1280×720 logical coordinates, Compatibility rendering. Ten fighters and three arenas. Preserve the accepted 1.25× scale, foot anchors, stock/percentage mechanics, player controls and distinct signature abilities.
- Read combat profiles and shared geometry before adjusting movement, skills, hitboxes or timing. Animation release frames are physics driven; use existing projectile sweep and status-effect systems rather than duplicating them.
- Preserve the approved HD artwork and cinematic loading banner; verify image hashes, grid, anchor and alpha. The banner is key art, not a gameplay screenshot. Keep only runtime-used assets in the export. Use real Godot viewport captures for README.
- Maintain graphics presets and the F4 FPS display. Avoid hardware-specific performance claims without measurements.
- Check the branch, clean staged changes, and current SHA before edits. Never force-update an active branch, reset user work, or replace an existing stable release. The owner explicitly authorized retiring the old backup branch after v1.5.0 publishes.
- Test asset contracts, source import/smoke, graphical animation/UI, 45 crossmatch pairings and exported Windows EXE as applicable. Report exact observed results and pending tests separately.

## Release workflow
Development branch: `develop/v0.1.1-hd-visuals`. Stable release: `v1.5.0`. The owner authorized this specific promotion after all integrated tests pass. The release workflow validates exact source, captures and assets, then fast-forwards main and publishes raw EXE/ZIP/checksums. Do not bypass a failed gate or claim publication before verifying the release. Future releases require new explicit approval. Use main and develop/v0.1.1-hd-visuals only. Historical commits and releases are not active development targets.

Read [README.md](README.md) for the game and controls, [CHANGELOG.md](CHANGELOG.md) for changes, [docs/FINAL_RELEASE.md](docs/FINAL_RELEASE.md) for gates. Update the current checkpoint after meaningful changes.
