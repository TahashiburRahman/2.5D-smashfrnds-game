# Signature combat — prototype 2

This is an independent source-code upgrade for the HD development branch. It works with both legacy and replacement atlases. No new artwork, version change, release, or main promotion. All ten generated atlases are prepared in the separately supplied beta integration ZIP; GitHub binary installation remains a separate task. Older documentation referring to only six generated sheets is historical. Local uncommitted artwork and docs must be preserved.

## Features
The original controls, stocks, timer, maps and animation clips remain. assets/characters/combat_profiles.json is the balance source. Each fighter has distinct damage, range, movement speed, weight, block mitigation, dodge speed/cooldown and recovery. Meilin jumps higher; Aegis takes less damage; Thorn resists knockback on ground; Shade reduces his own damage percentage by 1.5 on successful unblocked hits. Values are initial tuning, not final balance.

| Fighter | Light | Heavy |
| --- | --- | --- |
| Aegis | Radiant Fist, melee | Guardian's Judgment, radial slam |
| Blaze | Flame Jab | Inferno Punch, burn |
| Dune | Sandshot, travelling arrow | Sandstorm Arrow, faster/longer projectile |
| Frost | Ice Shard, travelling slow projectile | Glacial Prison, area freeze |
| Meilin | Gale Palm, travelling wind crescent | Cyclone Strike, increased knockback |
| Nyx | Venom Slash, poison | Toxic Crossstrike, stronger poison |
| Shade | Cursed Orb, travelling orb | Abyss Eruption, area |
| Thorn | Briar Lash, extended reach | Root Breaker, area root |
| Titan | Boulder Fist, heavy melee | Seismic Cataclysm, area knockback |
| Volt | Arc Shot, travelling bolt | EMP Overload, area stun |

Projectile and ground-ring graphics are procedural (no new PNGs). Projectile movement uses a swept horizontal test against the opponent's body; finite travel, one hit, no self-hit, cancellation on either fighter's stock loss and match finish. All projectiles are now advanced together using swept horizontal contact times against fighter bodies, opposing projectiles and the actual stage floor/ledge rectangles. Shots on different heights pass when their collision radii do not overlap. Equal strength cancels both; heavy beats light, loses one clash strength and continues with 75% damage and 85% knockback (no extra hit from the clash itself). Same-owner shots do not clash. Terrain precedes clash, then fighter hit on exact ties. One-way ledges are solid for projectiles. Impact/clash flashes and procedural trails require no artwork. Status timers pause with fighters; root limits movement/jump/dodge, slow reduces movement, freeze/stun lock actions, poison/burn increase damage percentage over time; no status on frontal block. Hard CC capped at 0.85 seconds with a shared immunity window. DoT refreshes rather than stacks, clears on respawn. CPU has first-pass range preferences and faces the target when attacking. Shade's Shadow Step instantly blinks up to 155 logical pixels in facing direction (R/U), with original dodge protection and cooldown. It may cross an opponent but searches shorter destinations if the endpoint overlaps a fighter or solid platform, and keeps the landing x-coordinate within safe floor bounds. It preserves vertical momentum; it is not flight or unlimited recovery. Other fighters retain movement-based dodges. Meilin's Gale Palm is a short-medium range travelling wind crescent; her heavy remains close-range knockback. Dune and Frost damage, speed, range and effects are unchanged. No additional buttons or new animation clips required.

## Local test
From the repo root on develop/v0.1.1-hd-visuals: python tests/check_assets.py; import with Godot; run --headless --path . --fixed-fps 60 --script tests/smoke_test.gd; then launch game normally. Test Dune/Frost/Shade/Volt using F/G and J/K at a distance; face correct direction, stand on same level, jump over a shot, block with H/L, and verify status text and stock resets. Try melee fighters close up and area moves. Test pause/rematch and CPU. Verify all ten updated assets separately before Beta 1.5.0 release. Do not publish or merge until actual runtime and owner visual/balance checks pass.

New runtime probe checks projectile travel, pause, expiry, respawn, hit/status/block and hard-control lock. See GitHub Actions for actual results. No human playtest claims yet.

## Prototype 2 tests
Added ranged tests for Meilin, equal-strength clashes, heavy/light survivor damage, ledge blocking, unobstructed shot, actual dodge input for Shade, cooldown, stage edge and opponent landing clearance. Manual feedback still required for timing, visual quality and balancing on the owner's hardware. No atlas or release changes in this commit.
