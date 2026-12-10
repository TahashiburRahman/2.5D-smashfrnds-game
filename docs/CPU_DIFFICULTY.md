# CPU difficulty prototype

Choose Easy, Normal, or Hard on the match screen in Player vs CPU. Normal is the default. The choice lasts for rematches in the current session. Local two-player controls and fighter stats are unchanged; the choice does not affect LAN.

- **Easy** waits longer between decisions (roughly 0.34–0.56 seconds). Guards and signature counters are considered only at decision points, giving the player more openings.
- **Normal** keeps the prior attack cadence (0.18–0.36 seconds) and reactive defenses.
- **Hard** considers attacks more often (0.09–0.20 seconds) with the same reactive defenses as Normal. It does not gain HP, attack damage, movement speed or extra jumps.

All levels can recover near arena edges even if they recently considered an attack. The separate recovery cooldown stops repeated jump requests, and stun does not spend it. Balance simulations that do not select a level use Normal; record the build and difficulty when comparing historical results, since the recovery fix can change CPU outcomes.

After a Godot import, run `godot --headless --path . --fixed-fps 60 --script tests/cpu_difficulty_probe.gd`, then the standard gameplay smoke suite. Compare all levels in a real match before changing character stats. In particular, report the fighter, arena and game action when observing a bot that behaves unexpectedly.
