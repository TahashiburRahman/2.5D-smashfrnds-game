# SmashFrnds 4.0.9 command specials

With a grounded, free-to-act fighter, tap **Down**, release, tap **Down** again, then press **Light**. P1 keyboard: S, S, F. P2 keyboard: ↓, ↓, J. The existing eight-button touch layout uses the same command. A held direction, same-tick Down + Light, a stale sequence, or an interrupted/airborne attempt does not activate a command; ordinary Light still works when permitted. Down + Jump is still the one-way-platform drop. CPU fighters retain their existing move choices.

The second Down must arrive within 24 physics ticks (0.40 s) of the first and at least two ticks later; Light has 20 ticks (0.33 s) after the second Down. An activation commits to a visible windup, contact window, and recovery, with an eight-second cooldown. A clean contact is exactly 40 HP before clamping to zero. A front-facing guard blocks all damage; normal dodge invulnerability still applies. A whiff, block or dodge uses the cooldown. These moves add no status, life drain, healing, or repeat damage.

| Fighter | Command | What to watch |
| --- | --- | --- |
| Blaze | Cinder Brake | Forward low ember palm |
| Meilin | Silk Turn | Tight jade pivot and mid palm |
| Aegis | Bell Gate | Rooted gold shield fan |
| Dune | Dune Wake | Low traveling sand ridge, stops at ledge edge |
| Titan | Anchor Drop | Short ring at floor height |
| Nyx | Cut Frame | Quick step and slash; cannot dash through a rival |
| Volt | Circuit Rung | Fixed column marked forward |
| Frost | Still Air | Slow traveling mid-height shard |
| Thorn | Briar Hinge | Planted upward leaf fan |
| Shade | Lantern Snuff | Back feint then short follow-through |
| Taal | Closing Beat | Two-beat short drum pulse; no extra rhythm input |

Same Wi-Fi uses protocol **9**: ordered fresh button edges go to the host, which owns timing, cooldown and damage. Guest pose/special visuals are projections of the host, not speculative combat. Use matching 4.0.9 builds on both ends. Older releases are rejected. The rhythm, healing, ordinary projectile, and stage rules are unchanged by these commands.

Verification: `tests/command_special_probe.gd` (real key and touch entry, all roster IDs, damage, defense, cooldown, timing and LAN input order), `tests/command_special_pose_probe.gd` (rendered pose choices at real physics ticks), and `tests/lan_command_peer.gd` (two actual game scenes with Android-shaped touch guest).
