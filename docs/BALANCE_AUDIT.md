# Extended balance audit

Unmodified profile v7, current collision and animation fixes, 1.25x character scale. 45 unique pairs x 3 arenas x 2 seed sets x 2 starting sides = 540 CPU-vs-CPU simulations. Each uses up to 1800 physics ticks (30 simulated seconds), or stops when the normal match ends. Score by stock lead then lower damage (0.01 tolerance); a draw counts separately. Same seed for reversed starting positions. Six shards of 90 matches each. Seed differs by arena, trial and opponent pairing.

Analyze win/loss/draw count, score rate (win + half draw), per-opponent and per-arena results, starting side bias, early finish count, stock margin. The CPU policy is not a representative sample of human skills; short capped matches are not full competitive rounds, nor do they prove optimal play. Use results to select future targeted experiments, not force equal win rates. No production gameplay, profile, artwork or release settings changed. Check exact workflow logs before claiming results.

Prior verified audit: 442/442 source checks on Linux and Windows, 442/442 exported Windows checks, and 180 paired short simulations ([Linux](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48485956027), [Windows](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48485956115)).
