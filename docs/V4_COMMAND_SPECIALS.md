# SmashFrnds command specials

**4.1.0 development**: standing on the ground, tap and release **Block**, tap and release **Dodge**, then press **Light**. P1: **H → R → F**. Local P2: **L → U → J**. Use the same three taps on touch. A Wi-Fi guest uses P1 controls. The released 4.0.9 download still uses Down → Down → Light.

Each step needs a fresh, separate press. From Block to Dodge allow up to 12 physics ticks (0.20 s), then up to 10 ticks (0.17 s) for Light. The first tap is a normal guard. Only a qualifying short, released Block tap reserves the following Dodge: you have no dash immunity while waiting, and if you leave it unfinished the dodge starts on tick 11 if legal. Hold Block while pressing Dodge to evade immediately. Ordinary Dodge, held guard, Down + Jump, FINISH and REGEN keep their own actions. Getting hit, leaving the ground, jumping or entering a different action interrupts the sequence.

An activation commits to a visible windup, contact window, and recovery, with an eight-second cooldown. A clean contact is exactly 40 HP before clamping to zero. A front-facing guard blocks all damage; normal dodge invulnerability still applies. A whiff, block or dodge uses the cooldown. These moves add no status, life drain, healing, or repeat damage.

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

Same Wi-Fi uses protocol **12**: ordered fresh button edges go to the host, which owns timing, cooldown and damage. Guest pose/special visuals are projections of the host, not speculative combat. Use matching 4.1.0 development builds on both ends. The packet layout is unchanged, but protocol 11 peers are rejected because they expect a different command. The rhythm, healing, ordinary projectile, and stage rules are unchanged by these commands.

Verification: `tests/guard_command_probe.gd` (both slots, guard and dodge timing, interruption and fallback), `tests/command_special_probe.gd` (real key and touch entry, all roster IDs, damage, defense, cooldown, timing and LAN input order), `tests/command_special_pose_probe.gd` (rendered pose choices at real physics ticks), and `tests/lan_command_peer.gd` (two actual game scenes with Android-shaped touch guest).
