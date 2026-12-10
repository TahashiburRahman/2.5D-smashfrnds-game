# Main promotion / Beta 1.5.0 readiness

Audit starting point: bf2bb0d8ee838a968108945b68e5f092b7d2eb0c. Verified run [48485245245](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48485245245): 434 checks, zero failures, 180 short matchup simulations. Latest candidate wins out of 18: Aegis 15, Dune 12, Shade 11, Nyx/Titan 9, Blaze/Meilin/Volt 8, Frost 5, Thorn 4; Volt and Thorn each had one draw. CPU results are noisy; Aegis, Frost and Thorn merit more playtesting. New audit changes have their own CI run; do not reuse prior evidence.

## Gates
- Source audit: verify exact latest commit Linux CI and Windows HD audit. The Windows workflow is artifact-only, not a release publisher.
- All ten remote atlases still match legacy blob IDs at the starting commit; 0/10 HD animation replacements committed. All portraits/maps are already updated. Owner-local sheets and their precise metadata need to be committed. Do not overwrite local artwork or force push.
- Run `python tests/check_assets.py` and `python tests/check_release_ready.py` after asset integration. The second check deliberately fails until ten HD atlases and Beta version/export filename are present. It cannot certify pixel-level alignment.
- Inspect all ten actual HD animation sheets in play; both orientations, F3 hurtboxes and strikes, floor/ledge contact, effects and frame poses. Owner has approved 1.25x size; not all final HD hitboxes/frames.
- Check Windows exported binary runtime and real PC performance, capture current gameplay screenshots, update release README/changelog and version only when integrated; no publishing a build under an inaccurate label.
- Confirm final balance acceptance, then owner approval for fast-forward main promotion and separate prerelease. Preserve backup/v0.1.0-core and original release.

**Decision:** not ready for complete Beta 1.5.0 promotion at audit start. Main remains unchanged. No existing images or version labels altered by the source audit.

## Follow-up
Audit commit 4076a0a passed Linux 442 checks and 180 matchup simulations, Windows source and exported executable 442 checks each. Full v7 extended audit passed all 540 simulations; only 3 finished naturally in the 30s window. v8 targeted balancing is provisional pending its own regression and expanded short/full-round CI. HD asset integration, actual graphical alignment, release metadata and owner promotion approval remain open.

Animation freeze reported by owner; source/render mitigations added. Exact graphics driver cause unconfirmed. Verify new headless, Windows and graphical regression results and owner retest before promotion. v8 preceding commit 97f213d passed 447/447 checks on Linux, Windows source and Windows export; all nine balance jobs completed. No HD atlas integration or main promotion.

Owner retested Meilin after 7c73df0 and reported no freeze; supplied log clean. Previous 579 Linux/Windows source/export and 54 graphical checks passed. Graphics quality/efficiency update is pending its own verification; user hardware FPS and complete HD atlas integration remain open. Main unchanged.
