# SmashFrnds — AI development skills

Read [AGENTS.md](AGENTS.md) for the working contract, [the project skill](.agents/skills/smashfrnds/SKILL.md) for targeted workflow, and [current state](docs/CURRENT_STATE.md) for exact verified commits and remaining tasks.

| Skill | Where to work | Evidence required |
| --- | --- | --- |
| Godot 4 / GDScript | scripts/fighter.gd, main.gd, catalog.gd | import + smoke tests |
| Combat/collision | combat_geometry.gd, projectile_system.gd, combat_profiles.json | swept collision, release frames, all signature skills |
| Sprite atlas integration | assets/characters/animations/ | actual dimensions, RGBA, cell anchors, hashes |
| UI/UX and low-end graphics | main.gd, graphics_quality.gd | graphical UI and animation probes, local FPS feedback |
| QA and balance | tests/, runtime_probe.gd | exact CI logs; 45 pairings, seeded diagnostics |
| Windows release engineering | .github/workflows/final-release.yml | strict assets, exact source/export checks, SHA256 |

Use the existing repo-specific skill instead of installing arbitrary external skills. Read only needed files. Preserve 1.25x fighter scale, control bindings, existing artwork, original backup and release history. Never force push, overwrite a release or call a mockup a real screenshot. Stable release promotion requires all gates at the exact integrated commit. No unneeded assets in the runtime export.
