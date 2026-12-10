# Signature combat — prototype 4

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

## Prototype 3 — Paladin parry and defensive identities

Aegis's Radiant Reflection uses the existing H/L guard. Raise the shield just before a frontal projectile arrives: a 0.22-second active window, 1.20-second cooldown starting when raised, and one successful reflection per window. Holding guard after the window still blocks normally. Reflected shots reverse direction, change ownership, retain their attack/status type and remaining clash strength, restart their original travel budget, and deal 80% of their current damage. Each shot can reflect only once; no endless ping-pong. A parry consumes its window and does not deal chip damage or grant healing. It does not reflect melee or area attacks, or attacks from behind. Aegis CPU attempts a timed guard for incoming shots. PARRY READY, REFLECT and REFLECT! visual cues use existing procedural effects.

Other defensive distinctions: Blaze burn duration x0.5; Frost slow duration x0.6; Nyx poison duration x0.5; Thorn root duration x0.6; Volt stun duration x0.7. Titan has 35% less incoming knockback during grounded heavy windup, but still takes damage and can be interrupted. Dune remains the long-range archer, Meilin the aerial wind fighter, Shade the blinking life-drain mage. Dune and Frost outgoing attack balance unchanged. These are provisional tuning values, not final balance. No additional images, inputs or asset changes.

Runtime tests cover timed guard reflection, ownership transfer, returned damage, expired guard, rear hits, respawn and matching status resistance. Manual acceptance remains open.

## Prototype 4 — fighter identity polish
- Aegis: unchanged timed frontal shield reflection (0.22s, 1.2s cooldown, 80% returned damage).
- Blaze: burn pressure; light attacks gain +2 percentage points on an already burning opponent when unblocked. No stacking burn or bonus through guard.
- Dune: unchanged rapid long-range light and heavy arrows; heavy shot is the high-clash-strength ranged option.
- Frost: unchanged slow projectile and area freeze; hard-control lock prevents repeated disables.
- Meilin: Gale Palm deflects one nearby frontal incoming shot (92 logical px at light release or at contact during light startup from 0.035s). 1s cooldown, 65% returned damage and 80% knockback. Consumes light attack; no extra wind projectile. Otherwise light casts the ordinary wind crescent. No second reflection of an already reflected projectile. Aegis remains stronger at defensive reflection.
- Nyx: fast melee poison, heavier attack refreshes stronger poison; short poison resistance. No stacking.
- Shade: unchanged 155px instant blink, life-drain and cursed orb.
- Thorn: Briar Binding pins a grounded victim (no initial launch); movement/jump/dodge restricted for 0.8s, can guard/attack after hitstun. Airborne victims still fall. Follow-up hits can knock them away; shared hard-control immunity remains.
- Titan: Stone Charge replaces ordinary dodge with a 0.32s, 500px/s forward charge; 1.30s cooldown, 0.12s ordinary invulnerability and one frontal projectile shatter during the charge. Rear or subsequent shots can hit after ordinary invulnerability. No charge contact damage, no unlimited projectile immunity. Keeps heavy windup knockback resistance.
- Volt: light electric bolt remains ranged, heavy is now Contact Overload (105px frontal, 13 damage, 0.70s paralysis). Blocks and dodge counter it; shared immunity prevents chaining. Stun resistance remains.
Procedural bind/electric/burn/poison/freeze/charge cues and DEFLECT/SHATTER/BOUND/PARALYZED labels. CPU can attempt Gale Palm and Stone Charge against incoming shots. No changes to artwork, version or main branch. Tests cover actual light/dodge input, direction, returned damage, grounded binding, contact range and burn bonus. Values are initial tuning; balance requires human matches.

## Prototype 5 — Nyx Shadow Echo
Each light dagger strike creates two short-lived purple silhouettes from Nyx's actual atlas strike pose. Successive light strikes within 0.85 seconds create three echoes. They trail behind the facing direction, drift and fade over 0.24s; they are purely Sprite2D visuals with no collision, invulnerability, extra damage or independent poison. Heavy strike, damage received, stock loss and match finish clear the effect and chain; pause freezes the lifetime, and match teardown frees the nodes. Light attack timing, damage, knockback and poison values remain unchanged. The effect works with both old and replacement atlases. No new artwork. Automated tests exercise actual light input, rapid chains, pause, expiration, single-hit damage and respawn cleanup.

## Prototype 5 bug audit
Corrected CPU Aegis dropping guard once cooldown starts; CPU attack facing no longer overrides projectile-response facing, and active dodge/charge direction remains committed. Normal invulnerability lets projectiles continue through a protected overlap instead of deleting them, with no late damage from the same overlap. Titan's explicit one-projectile shatter still takes priority. Collision event time now uses full per-tick velocity plus remaining travel lifetime, so expiring projectiles cannot cancel shots after they cease to exist. Gale Palm cannot redirect through a blocking platform. Attack animations explicitly restart at frame zero. Runtime regression cases and a 30-match roster/map/mode sweep (each fighter on all three maps, alternating modes) were added; CI logs are the test evidence, not a claim of graphical playtesting. No balance-stat changes, asset changes or main promotion. Local HD atlases still require owner integration and visual verification.

## Prototype 6 — scale and frame/collision polish
Character rendering is 1.25x the existing display-cell height (216 logical pixels for the default 172.8 cell height); original per-fighter visual overrides and feet anchor remain. The maps, window sizing, movement speeds, damage, projectile travel budgets and area attack ranges are unchanged. The physics body and projectile hurtbox use a shared 45x115 logical rectangle with the origin at the feet. Projectiles spawn from the scaled torso and sweep against the actual hurtbox plus projectile radius. Melee attacks use forward rectangular reach (15% longer than prior center distance) and scaled vertical tolerance with terrain occlusion, not only center distance. Shadow Step landing checks use the same enlarged body. F3 shows blue hurtboxes, foot anchors, amber attack boxes/release points and pink projectile bounds, alongside platform lines. Attack animation frames now advance from the authoritative physics clock (including frame durations); strike fires once at frame index 1 for existing prep/strike/recovery clips, with single-frame fallback. Default light/heavy cycle duration stays at least 0.30/0.46s. All status visuals, shield, shadow and KO/echo art inherit the new scale. No PNGs or animation metadata changed; source checks validate timing/geometry, not visual pixel-perfect alignment of uncommitted HD sheets. Manual laptop/PC review required.
