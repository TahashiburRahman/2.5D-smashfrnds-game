# SmashFrnds — developer and AI handoff

Start with [SKILLS.md](SKILLS.md), [.agents/skills/smashfrnds/SKILL.md](.agents/skills/smashfrnds/SKILL.md) and [docs/ANDROID_CHECKPOINT.md](docs/ANDROID_CHECKPOINT.md). These files and current Git/CI evidence supersede historical conversation summaries. Retrieve only the relevant source and tests to conserve context. For the current EXE/APP/APK gate use the [health release skill](.agents/skills/smashfrnds-health-release/SKILL.md); historical v1.5.0 reports are not coverage for the candidate.

## Contract
- Godot 4, GDScript, 1280×720 logical coordinates, Compatibility rendering. Ten fighters and three arenas. Preserve the accepted 1.25× scale, foot anchors, 100 HP, zero-HP KO, 25 HP arena-fall penalty with opposite-side nonlethal respawn, and health-based timeout, player controls and distinct signature abilities.
- Read combat profiles and shared geometry before adjusting movement, skills, hitboxes or timing. Animation release frames are physics driven; use existing projectile sweep and status-effect systems rather than duplicating them.
- Preserve the approved HD artwork and cinematic loading banner; verify image hashes, grid, anchor and alpha. The banner is key art, not a gameplay screenshot. Keep only runtime-used assets in the export. Use real Godot viewport captures for README.
- Maintain graphics presets and the F4 FPS display. Avoid hardware-specific performance claims without measurements.
- Check the branch, clean staged changes, and current SHA before edits. Never force-update an active branch, reset user work, or replace an existing stable release. The obsolete backup branch has been retired.
- Test asset contracts, source import/smoke, graphical animation/UI, 45 crossmatch pairings and exported Windows EXE as applicable. Report exact observed results and pending tests separately.

## Release workflow
Active development branch: `develop/android-multiplayer`. Stable release: `v1.5.0`. The first stable release is published and immutable. Read docs/FINAL_RELEASE.md for its verified SHA and artifacts. For a future release, choose a new version, update version/export settings and release workflow accordingly, test the integrated commit, and obtain owner approval before publishing. Do not reuse the v1.5.0-specific workflow to publish another build. Main is available for owner-directed work; normally use development for changes that need testing. Use develop/android-multiplayer for active work; preserve main unless separately authorized. Historical commits and releases are not active development targets.

Read [README.md](README.md) for the game and controls, [CHANGELOG.md](CHANGELOG.md) for changes, [docs/FINAL_RELEASE.md](docs/FINAL_RELEASE.md) for gates. Update [the current checkpoint](docs/ANDROID_CHECKPOINT.md) after meaningful changes: full Git SHA, exact run/job, package identity and distinction between native/headless, emulator and human playtesting. Link rather than duplicating transient status in other files.

For V2 preview wiring, see [LAN preview and validation](docs/V2_LAN_PREVIEW.md). No public infrastructure or matchmaking is required for LAN.
