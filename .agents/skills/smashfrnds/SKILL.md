---
name: smashfrnds
description: Resume and maintain the SmashFrnds Godot 4 fighting game. Use for combat, animations, graphics, balance, regression tests, GitHub changes, Windows builds and stable releases.
---

# SmashFrnds project skill

Read [current checkpoint](../../../docs/ANDROID_CHECKPOINT.md) first. For the three-platform bundle and source promotion use the [health release skill](../smashfrnds-health-release/SKILL.md). It supersedes dated status sections in AGENTS.md, README and HANDOVER.md. Repository and exact CI logs are authoritative. Do not replay the old chat or regenerate accepted assets.

## Working loop (minimal context)
1. Inspect active development HEAD, main, relevant diff and CI. Retrieve only the files needed for the task. Read existing code before editing.
2. Preserve owner-approved 1.25x art scale, feet origin, original controls, signature abilities, all existing art and three maps unless owner requests a change. Use data-driven profiles and shared geometry; avoid duplicated physics, render and collision logic.
3. Implement the smallest coherent fix. Add focused regression tests. Validate assets, import, headless smoke, graphical and Windows export checks as relevant. Verify exact commit logs, not just workflow existence. Distinguish pending jobs, headless evidence, software-rendered evidence and owner's actual PC playtest.
4. Push source via GitHub connector on development using a non-force expected-HEAD update. Check success and remote HEAD. If editing locally, preserve unstaged changes and only stage intended files. No force push, reset, deletion, or main promotion without explicit approval. Never claim a binary upload occurred if only source/docs were uploaded.
5. Update docs/ANDROID_CHECKPOINT.md after meaningful milestones with dated current source SHA, test evidence, owner feedback, open blockers, and next action. Keep history in COMBAT_SYSTEM/BALANCE_AUDIT/RELEASE_READINESS. Avoid repeating long logs or old instructions in chat.

## Source routing
- Fighter state/animation/AI: scripts/fighter.gd; metadata and frame loading: scripts/catalog.gd; assets/characters/animations/animations.json. Attack damage fires once on strike pose; physics authoritative.
- Attack profiles: assets/characters/combat_profiles.json; hit resolution/menus/HUD: scripts/main.gd; shared geometry: scripts/combat_geometry.gd; projectile sweep: scripts/projectile_system.gd; projectile visuals: scripts/projectile.gd.
- Status: scripts/status_effects.gd and status_visual.gd; Nyx echoes: scripts/shadow_echo.gd; F3 debug: scripts/combat_debug.gd; graphics presets: scripts/graphics_quality.gd.
- Tests: tests/check_assets.py, tests/check_release_ready.py, tests/smoke_test.gd + scripts/runtime_probe.gd, tests/animation_render_probe.gd, tests/balance_bench.gd, tests/balance_audit.gd.
- Read docs/COMBAT_SYSTEM.md only for relevant historical decisions, docs/BALANCE_AUDIT.md for benchmark methods, docs/RELEASE_READINESS.md for promotion gates.

## Invariants
Godot GL Compatibility, 1280x720 logical coordinates, 60 physics ticks/s; no renderer switch for old Intel GPU without measured reason. Render presets are cosmetic only. No damage from clone VFX. One reflection per projectile. Shared hard-control immunity, no stacking DOT. Area/melee and projectile muzzle terrain checks, swept projectile collisions, no rear hits. 100 HP, 3 min, zero-HP KO, 25 HP fall penalty with respawn if still alive; HP bars authoritative. Respawn epochs invalidate stale projectiles. Retain damage-dependent knockback and signature effects. Local 1v1 and CPU mode, pause/guide/debug preserved.

## Asset/release discipline
Ten portraits, ten HD atlases, cinematic banner and three maps are integrated. Verify actual local and remote atlas bytes/dimensions before release; 1024x1024 4x4 RGBA replacements require per-fighter 256-cell grid and correct anchor. Do not copy metadata blindly; Titan display override differs. Preserve Git history; obsolete legacy branch retirement is complete. Avoid staging .godot/, builds/, .vscode/, *.png.import or *.gd.uid unintentionally. Main stays stable; verify exact integrated release gates before promotion. Do not promise future background work or fabricate performance measurements. Use verified current paths only for download links.

## Token discipline
Use this skill and the checkpoint instead of full historical handover. Fetch small targeted functions and summaries from logs. For each update report changed files/commit, observed test counts, pending gates, and concise pull/run commands. If a prior context is missing, retrieve the exact relevant file or commit rather than guessing.

## Stable release handoff
Owner authorized v1.5.0 promotion. Read root SKILLS.md and docs/FINAL_RELEASE.md. Final workflow performs strict integrated asset and screenshot validation, all regression jobs and Windows export before a non-force fast-forward to main and publishing raw EXE/ZIP. Do not manually bypass it or rerun an existing stable tag. If protected branch or Actions permissions block promotion, report the precise failure. The current cinematic banner is promotional artwork, not gameplay; use actual captured screenshots for README.

## Current v1.5.0 state
Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

No pending installation or publication work. Keep the published tag and binary assets immutable. Adapt the release workflow to a new version for future public releases. Owner can direct work on main; normally test changes on the remaining development branch first.
