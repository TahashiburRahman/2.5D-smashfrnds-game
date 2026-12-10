# Current development checkpoint — health-only candidate

This is the status source for the next coding agent. Start here, then use [AGENTS.md](../AGENTS.md) and the [skill index](../SKILLS.md). Treat live Git and CI status as authoritative.

## Branches and constraints

- Runtime candidate: `ac7cfaf11aa413555f0d3c7e628797f499bb89ab` on `develop/android-multiplayer`. Verify branch heads before acting; `release/health-only-handoff` stages documentation and packaging separately.
- Public [v1.5.0](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) and its historical screenshots use stocks. The health-only candidate is not published. Keep existing downloads intact; do not substitute their binaries into the candidate ZIP.
- Keep the approved artwork, 1.25× scale, movement, shared collision, and signature abilities. No new assets, paid infrastructure, multiplayer integration, or UI polish for this gate. LAN transport tests do not mean Wi-Fi or online play is available.

## What changed

Fighters start with 100 HP and are knocked out at zero. Falling subtracts 25 HP; fighters respawn only if still alive. Higher HP wins at timeout, equal HP is a draw, and rematches restore full HP. The internal damage value still drives knockback. Direct hits, projectiles, and damage-over-time can cause KOs.

The prior build failed because projectiles still read the removed stock counters. The candidate snapshots each fighter's respawn generation, refreshes ownership on reflection, and retires projectiles after respawn or zero HP. Ordinary HP loss does not invalidate shots. Android builds include wide-screen layout and adjustable touch controls; the freeze effect was changed to look less like a debug hitbox. The owner tested a pre-health APK, not this candidate.

## Exact candidate verification

| Gate | Evidence on the runtime candidate |
| --- | --- |
| Linux source | Godot headless gameplay: 609 checks, zero failures. |
| [Windows](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48614090491) | Source and exported Windows EXE each passed 609 checks. The headless tests emitted an existing Godot ObjectDB warning at exit; graphical/human play was not verified. |
| [Android](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48614090509) | Source passed 609 gameplay, 38 mobile-input and 13 LAN-transport checks. The signed debug APK installed, launched and reached a match on an API 34 emulator at 20:9. Physical-device verification is separate. |
| [macOS](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48614090491) | Build job 149394039131 was cancelled before steps. The same-SHA retry built a universal app and passed 609 exported checks on both Apple Silicon and Intel. The health-only test ZIP was privately delivered; it is not V2. |
| [Balance simulations](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48614090292) | All nine CI jobs passed, including 90 finished full simulations. Balance review and tuning are a separate pending task, not proof of human play quality. |

An isolated readability cleanup reused the epoch snapshot and split the projectile validity check without changing order. Godot 4.3 Linux passed 609/609 before and after. Do not treat that separate check as cross-platform executable coverage.

## Resume in this order

1. Check the Mac retry and confirm the universal ad-hoc signed app passes both native exported smoke jobs. If still queued, keep the independent Windows/Android results and record the blocker instead of mixing commits.
2. Use the [health release skill and pack helper](../.agents/skills/smashfrnds-health-release/SKILL.md) to make one checksum-verified EXE/APP/APK ZIP from artifacts of the same runtime SHA. The helper was exercised with actual Windows/Android artifacts and a synthetic Mac fixture; the fixture is not shippable. Windows is unsigned, Mac is not notarized, and Android is debug-signed.
3. Promote source only after the three-platform gate and verified bundle; do not replace the existing public release. On real devices, start with Frost/Volt KO and rematch, then Nyx/Frost freeze visibility and Android controls. Record observed results separately from CI.
4. After this gate, split improvements into small tested changes: balance review, code readability, then multiplayer and UI work under the next owner priorities. Never regenerate approved art to fix a code issue.

## V2 balance and code cleanup candidate

On a separate candidate branch, Aegis and Dune were toned down, and Frost, Thorn and Meilin were strengthened. Matched baseline/candidate AI win-rate spread over 630 bouts went from 47.6 to 27.0 percentage points. Independent full matchups across three arenas and both spawn orders (270 per version, all reached the end) went from 42.6 to 29.6 points. The isolated tuning passed Godot 4.3 Linux 609 gameplay, 38 mobile-input and 13 transport checks, plus asset validation; the cleanup was independently tested. A free Wine attempt could not start the Windows EXE in the cloud, so do not treat those source results as Windows or exported V2 testing. Retest the combined candidate and human matchup feel. V2 requires playable cross-platform Wi-Fi 1v1 on Windows, macOS and Android; separate UI/network changes remain in progress. Do not repurpose the health-only binaries as V2.

## V2 UI candidate

The pause menu can open a movable touch layout editor with reset, safe screen bounds, saved normalized controls, and no combat input during editing. HUD cards use one numeric HP label and a wider health bar without recoloring the fighter name. Combined source (balance, cleanup, touch layout and HUD) passed Godot 4.3 Linux with 609 gameplay, 54 touch, 13 transport and 31 HUD checks. Run `godot --headless --path . --script tests/health_hud_probe.gd` for HUD geometry and cleanup. On a physical Android phone verify drag, multi-touch, persistence across restart and behavior near the screen edges. On Windows/macOS verify actual HUD readability. Multiplayer protocol, match wiring and cross-device proof remain separate; this candidate is not a release.

## V2 second balance pass and collision sweep

Aegis recovery +20 ms, Blaze heavy −1 HP, Frost and Volt recovery −20 ms, and Shade drain +0.5 HP. Compared with the first tuning pass, 1,080 full AI matches (two fresh seeds per version, all stages and both starting sides) reduced overall win-rate spread from 38.9 to 34.3 points. Worst seed×arena gap improved from 61.1 to 50.0, but Forest Ruins was slightly worse and Aegis remains an outlier. This is a candidate, not proof of competitive parity.

Frost's freeze cue now uses the same ice crystals on every platform, rather than the desktop rectangle resembling a hitbox. Godot 4.3 Linux combined source passed 609 gameplay, 54 touch, 13 transport, and 31 HUD checks. The new `tests/ramp_collision_probe.gd` also passed 270 checks across all ten fighters and three arenas: upper landing, jump-through, intentional drop, ledge walk-off, and the lower floor's 25 HP fall penalty. Headless tests establish behavior, not artwork alignment. No geometry or assets were changed.

## V2 CPU settings

Easy, Normal and Hard change CPU decisions rather than fighter stats. A separate recovery cooldown avoids an attack timer blocking a jump back toward the stage. See [CPU difficulty](CPU_DIFFICULTY.md). Combined V2 source passed Godot 4.3 Linux checks: 17 CPU, 609 gameplay, 54 touch, 13 transport, 31 HUD and 270 platform/edge checks. Physical-device experience and playable V2 cross-platform multiplayer are still pending.

## V2 integration gate

The owner kept one HP ruleset: 0 HP ends the round; a fall out of the arena deducts 25 HP once and respawns the fighter opposite the exit if still alive. Dropping between platforms costs no HP. Match authority stays on the host during the opt-in Wi-Fi preview. The existing health-only bundle is an earlier test build, not the V2 artifact. Verify the current [V2 preview workflow](../.github/workflows/v2-preview-validation.yml), recorded logs and exported artifacts before promoting. See [LAN setup and remaining gates](V2_LAN_PREVIEW.md). Do not substitute older binaries, and don't claim publicly hosted multiplayer.

Local combined preview (Godot 4.3 Linux): 610 gameplay, 17 CPU, 54 touch, 13 basic transport, 31 HUD and 420 platform checks passed; LAN protocol 37 and playable host/guest loopback 24 passed. This is not yet exported cross-device play. All 23 PNGs passed existing asset validation without adding art.
