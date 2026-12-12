# SmashFrnds — development skills

Read [AGENTS.md](AGENTS.md) for the working contract, [the project skill](.agents/skills/smashfrnds/SKILL.md) for source routing, and the [4.1 development review](docs/V4_1_DEV_REVIEW.md) for evidence and limitations. The [changelog](CHANGELOG.md) records player-facing changes.

## What works best for a 2.5D platform fighter

1. **Prove the fight before growing the roster.** Build a playable slice with two contrasting fighters, one arena and a complete round: select, move, jump, attack, block, get knocked out, rematch. Make those actions feel good on keyboard and touch before adding more fighters.
2. **Keep the rules 2D and the art expressive.** For SmashFrnds, keep Godot 4.3, GDScript and the Compatibility renderer. Use one authoritative physics update for movement, hit timing, terrain and knockback. Use sprites, layered scenery, lighting and effects for depth; do not turn visual polish into collision changes. Keep tuning in the fighter profiles rather than duplicating logic per fighter. Use Blender for source art only if a real 3D asset or rendered sprite workflow calls for it; this project does not need an engine switch.
3. **Animate for readability first.** Give every move a tell, contact pose and recovery. A block, clean hit and whiff must look different at phone scale. Keep feet planted where the collision says they are, avoid changing a hit window just to make a pose prettier, and capture actual Godot playback, not only a concept sheet.
4. **Design for two thumbs and a keyboard.** Keep movement and attacks independently usable; test a held joystick plus a second-finger attack. Check cancel, background/resume, rematch, landscape safe areas, and keyboard focus from the first screen to rematch. Fade visuals near fighters without shifting touch targets. Put the most important choice on screen instead of hiding it in a dropdown.
5. **Balance with people and repeatable tests.** Track each move’s startup, reach, recovery and punish options. Use seed-controlled bot matrices to spot outliers and bugs, then swap sides and players in real playtests. A bot win rate is not a human tier list. Keep network input, gameplay balance and rendering performance as separate measurements.
6. **Use specialists with a shared handoff.** Work in parallel on character art, animation, combat, UI and QA with clear file ownership. Give independent reviewers the same build and captures before looking at one another’s scores. Fix reproduced failures before cosmetic refinements. Integrate small changes and rerun the relevant tests before merging.
7. **Ship the exact build you tested.** Use a source commit and artifact hash. Separate import and headless tests from an actual rendered match, a simulator from a physical device, and loopback networking from real Wi-Fi. Keep prior stable downloads until the replacement is verified. Test frame time on representative hardware before claiming smooth performance.

## Repository skills

| Task | Skill or entry point | Minimum evidence |
| --- | --- | --- |
| Combat and animation | [Project skill](.agents/skills/smashfrnds/SKILL.md) | Import, smoke, strike and block poses, airborne K.O./timeout, behavior unchanged where intended |
| Visual and usability review | [Design council](.agents/skills/astra-design-council/SKILL.md) · [Readable interface](.agents/skills/smashfrnds-readable-interface/SKILL.md) | Real matched captures, compact roster legibility, keyboard and touch navigation; distinguish an internal score from a judge’s |
| Launch through rematch | [Presentation QA](.agents/skills/smashfrnds-presentation-qa/SKILL.md) | Start, arena picker, all roster slots, live fight, K.O./Time Up and rematch |
| Touch and joystick | [Touch QA](.agents/skills/smashfrnds-touch-qa/SKILL.md) | Movement, second-finger actions, cancel/focus loss, saved layouts and physical-device caveats |
| Sprite atlases and arenas | [Arena geometry](.agents/skills/smashfrnds-arena-geometry/SKILL.md) · `tests/check_assets.py` | Roster and atlas contracts, authored platforms, safe-area fit, both fall outcomes |
| Voices | [Voice casting](.agents/skills/smashfrnds-voice-casting/SKILL.md) | Exact line-to-clip mapping, pronunciation, playback, notices |
| Balance | `tests/balance_audit.gd`, `tests/balance_bench.gd` | Seeds, arena, sides, sample size, and separate CPU-only and human findings |
| Device QA and release | [Device QA](.agents/skills/smashfrnds-device-qa/SKILL.md) | Exact source and checksums; native desktop, Android emulator, simulator and signed-device distinctions |

Older release workflows and the [health release skill](.agents/skills/smashfrnds-health-release/SKILL.md) are historical. Work on the agreed development branch, avoid force pushes, and promote only the verified build after owner approval. Keep real screenshot paths and platform caveats current.
