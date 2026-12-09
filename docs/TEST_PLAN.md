# V0.1.0 acceptance checklist

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

Record Godot version, OS, commit and PASS/FAIL for each test. Do not treat pending tests as passes.

1. Import project and launch F5: no parser or runtime errors.
2. Main menu: all 10 fighters and 3 map previews work; test both modes.
3. Animation: run, jump/fall, light/heavy, block/dodge, hit/KO poses play and mirror correctly. Check feet alignment.
4. On each arena, spawn on main floor, jump through both upper ledges, land on them, drop through upper platforms only; F3 overlay matches artwork.
5. Local controls: both players move and attack independently, double jumps reset on landing; no extra aerial jumps.
6. Combat: light/heavy strikes only hit targets in range and facing direction; guard reduces damage and knockback, dodge grants brief immunity; no repeated hits per attack.
7. Knockback increases with damage. Falling or crossing bounds loses one stock; respawn resets percent and grants temporary invulnerability.
8. CPU approaches, attacks, guards, attempts recovery, can lose stocks and finish a match.
9. Pause freezes physics/timer; resume, rematch and main menu work without duplicate fighters/UI.
10. Timeout and final stock end match; correct winner/tie; rematch resets all state.
11. Export Windows build with templates, launch EXE independently of Godot editor, verify JSON resources and playable match.

Run tests/check_assets.py and tests/smoke_test.gd before final manual testing. Release only after fixes and user approval.

## Automated candidate gate
Run python tests/check_assets.py, import Godot 4.3, run the source smoke probe and launch the exported Windows EXE with --headless -- --smashfrnds-smoke. Require exit code zero, a SMASHFRNDS_SMOKE_RESULT with failures=0, and no engine script errors. This covers basic logic, not visual fidelity or human control feel. A CI prerelease is not a stable release.

## Control guide
In both modes, verify the small [P] GUIDE button within the timer opens/closes compact left P1 and right P2 panels. P does the same without triggering a strike; G performs P1 heavy attack. Match continues with guide open. Check held P does not flicker, no keyboard focus steals controls, and pause/results/rematch/menu clear the guide. At 1280x720, both panels must remain above y=120, not overlap the timer or obscure the arena, and have readable text. CPU mode labels the right panel.

## HUD gaps, HP and FINISH
Verify the wide timer stays at x=500..780, left guide inside x=356..484 and right guide inside x=792..922 (both y=20..116). Check both health bars are full on start, decrease with damage, change green/yellow/red, clamp at zero without ending the stock, and refill on respawn. Final stock must empty the bar. On timeout or final stock loss, fighters stop immediately, guide closes, FINISH appears before results for 0.9 seconds, and rematch/menu clear all transient UI. Repeat in both modes and verify at the user's display size.

## V0.1.0 checkpoint results
Automated Windows build 4 and graphical screenshot capture succeeded (see VALIDATION.md for runs and release). The owner authorized promotion of the core milestone to main. The full manual checklist above remains open; the downloadable executable is a development prerelease. Do not equate automated probes with full gameplay/visual acceptance.

## HD visual groundwork and future acceptance
Verify legacy sprites maintain their original world scale and foot alignment; use per-fighter 512x512 atlas metadata and verify clip count, anchor and mirrored feet. Test a mixed HD/legacy match before replacing all assets. Inspect 1080p, 1440p, 4K screenshots and F3 geometry; measure memory and FPS on the actual laptop/PC. See HD_VISUAL_PLAN.md. No final HD quality claim before these tests.

## V0.1.1 acceptance matrix (2026-12-09)
| Check | Status |
| --- | --- |
| Pipeline source CI | PASS 48258712010 |
| Portrait source CI | PASS 48273054678 |
| Map source CI | PASS 48278212628 |
| Local Windows import and launch | Owner reported success for portraits/maps |
| Exact F3 map geometry | OPEN, specific measurements not recorded |
| Blaze HD atlas | OPEN, awaiting candidate |
| Remaining nine HD atlases | OPEN, after pilot |
| All clips/mirroring/feet/attack visual alignment | OPEN for HD |
| 1080p/1440p/4K clarity and FPS/memory | OPEN |
| V0.1.1 standalone Windows export/runtime | OPEN |
| Updated real screenshot gallery | OPEN, V0.1.0 gallery remains |
| Interim portrait/map main promotion | APPROVED by owner; source CI passed |
| Owner approval for final animation promotion | OPEN |

For each sheet inspect decoded alpha, actual native dimensions, 16 correctly ordered occupied cells, no clipping/overlap/checkerboard, costume and scale consistency, centered feet and mirrored direction. Run Python checker, import and source probe after matching metadata. Test mixed HD/legacy in both modes. Record exact commit, screenshots and FPS; generic smoke success is not full visual acceptance.
