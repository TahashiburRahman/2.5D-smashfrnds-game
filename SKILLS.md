# SmashFrnds — AI development skills

Read [AGENTS.md](AGENTS.md) for the working contract, [the project skill](.agents/skills/smashfrnds/SKILL.md) for targeted workflow, and [V4 checkpoint](docs/V4_CHECKPOINT.md) for exact verified commits and remaining tasks.

| Skill | Where to work | Evidence required |
| --- | --- | --- |
| Godot 4 / GDScript | scripts/fighter.gd, main.gd, catalog.gd | import + smoke tests |
| Combat/collision | combat_geometry.gd, projectile_system.gd, combat_profiles.json | swept collision, release frames, all signature skills |
| Sprite atlas integration | assets/characters/animations/ | actual dimensions, RGBA, cell anchors, hashes |
| UI/UX and low-end graphics | main.gd, graphics_quality.gd | graphical UI and animation probes, local FPS feedback |
| Fighter-select usability | [Readable interface](.agents/skills/smashfrnds-readable-interface/SKILL.md) | Real compact capture, tap areas, complete roster navigation and input probes |
| Launch-to-rematch presentation | [Presentation QA](.agents/skills/smashfrnds-presentation-qa/SKILL.md) | Full playthrough, real arena art, wrapped carousel, distinct K.O./Time Up and rematch |
| Fighter voices and optional audio | [Voice casting](.agents/skills/smashfrnds-voice-casting/SKILL.md) | Exact line/clip match, playback, cooldown and no-preview fallback |
| Mobile touch editor | [Mobile touch QA](.agents/skills/smashfrnds-touch-qa/SKILL.md) | Per-button size and opacity, save/reload/reset, left-handed fit and distinct hit areas |
| QA and balance | tests/, runtime_probe.gd | exact CI logs; 45 pairings, seeded diagnostics |
| Arena art and collision | [Arena geometry](.agents/skills/smashfrnds-arena-geometry/SKILL.md) | Visible platform alignment, reach, both falls, clean respawns |
| Device verification | [Device QA](.agents/skills/smashfrnds-device-qa/SKILL.md) | Exact build identity, launch vs match evidence, native vs emulator results |
| Health-only three-platform handoff | [.agents/skills/smashfrnds-health-release/SKILL.md](.agents/skills/smashfrnds-health-release/SKILL.md) | historical health release workflow; V4 uses its own checkpoint |
| Windows release engineering | .github/workflows/final-release.yml | strict assets, exact source/export checks, SHA256 |

Use the existing repo-specific skill instead of installing arbitrary external skills. Read only needed files. Preserve 1.25x fighter scale, control bindings, existing artwork, release history. Never force-update active branches, overwrite a release or call a mockup a real screenshot. Stable release promotion requires all gates at the exact integrated commit. No unneeded assets in the runtime export.

## Released baseline

Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

Use the V4 checkpoint for current tasks. No artwork installation or v1.5.0 publication remains pending. The version-specific release workflow is historical automation; create or adapt a new version workflow before the next public release.
