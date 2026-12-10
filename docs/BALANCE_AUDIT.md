# Extended balance audit

Unmodified profile v7, current collision and animation fixes, 1.25x character scale. 45 unique pairs x 3 arenas x 2 seed sets x 2 starting sides = 540 CPU-vs-CPU simulations. Each uses up to 1800 physics ticks (30 simulated seconds), or stops when the normal match ends. Score by stock lead then lower damage (0.01 tolerance); a draw counts separately. Same seed for reversed starting positions. Six shards of 90 matches each. Seed differs by arena, trial and opponent pairing.

Analyze win/loss/draw count, score rate (win + half draw), per-opponent and per-arena results, starting side bias, early finish count, stock margin. The CPU policy is not a representative sample of human skills; short capped matches are not full competitive rounds, nor do they prove optimal play. Use results to select future targeted experiments, not force equal win rates. No production gameplay, profile, artwork or release settings changed. Check exact workflow logs before claiming results.

Prior verified audit: 442/442 source checks on Linux and Windows, 442/442 exported Windows checks, and 180 paired short simulations ([Linux](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48485956027), [Windows](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48485956115)).

## Verified v7 results (540 simulations)
Exact workflow [48486412314](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48486412314): all six shards successful; 540 matches; 277 left wins, 258 right wins, 5 draws; only 3 ended naturally before 30 seconds. All fighters played 108. Results are outright wins, not half-draw scores.

| Fighter | W | L | D | Stock margin |
|---|---:|---:|---:|---:|
| Aegis | 79 | 28 | 1 | +62 |
| Titan | 69 | 37 | 2 | +42 |
| Dune | 68 | 39 | 1 | +14 |
| Blaze | 67 | 40 | 1 | +13 |
| Nyx | 57 | 51 | 0 | +4 |
| Volt | 53 | 52 | 3 | +1 |
| Meilin | 50 | 57 | 1 | -1 |
| Shade | 35 | 73 | 0 | -40 |
| Thorn | 33 | 74 | 1 | -30 |
| Frost | 24 | 84 | 0 | -65 |

## v8 targeted polish
Aegis guard damage multiplier .19 -> .23, unblocked damage taken multiplier .92 -> .96, recovery .11 -> .14; preserve reflect timing/damage and tank role. Frost shard damage 6 -> 7, speed 480 -> 550, heavy knockback .55 -> .78, recovery .11 -> .095, CPU preferred range 250 -> 165. Shade orb speed 430 -> 500, recovery .11 -> .095, CPU preferred range 245 -> 155 and existing approach-dodge heuristic enabled for blink. Thorn speed 315 -> 325, light knockback 1 -> 1.12, recovery .075 -> .055, CPU preferred range 135 rather than zero to exploit long vines. Other six profiles unchanged. No artwork or size changes, no CC duration increases. Same original v7 fixture preserved. New tests validate Frost effects and CPU Shade blink. Compare 540 short matches with identical seeds and add 90 normal-duration matches (one assigned arena and both sides per unique pair, new seed, normal 180s timer with 1s tolerance). Full-round shard must complete all 30 matches normally. No claim of human competitive balance.
