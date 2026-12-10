# v1.5.0 final release gate

Owner requested first final release on 2026-12-10. This is a stable tag, not beta. No main promotion until the actual ten HD sheets, version and exact tested commit are integrated.

1. Run python tests/check_assets.py and python tests/check_release_ready.py on the integrated tree. The second gate deliberately fails on legacy art.
2. Verify Linux regression, Windows source and exported binary, Meilin render probe and final 45-pair graphical audit at that exact commit. The latter captures all pairings, tests both fighters' moves, statuses, cooldown recovery and cleanup. Existing runtime probe covers reflection, deflection, clashes, teleport, charge, binding, poison and paralysis.
3. Real rendered captures are evidence of nonblank output and runtime stability on software GL, not pixel-perfect visual approval or Intel GPU performance. Owner accepted previous local build; test integrated art on PC.
4. Refresh README, changelog and screenshots from actual HD build. Fast-forward main only after gates succeed; preserve original backup and release.
5. Publish v1.5.0 Windows standalone unsigned x64 executable ZIP and SHA256 after final validation; do not reuse old audit executable or publish legacy assets as HD.

No balance statistics, collision sizes or maps changed in this pass. Graphics readiness labels now avoid needless repeated invalidation; debug release marker no longer indicates a lingering hit after the actual release tick.
