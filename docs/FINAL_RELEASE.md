# v1.5.0 final release gate

Owner requested first final release on 2026-12-10. This is a stable tag, not beta. No main promotion until the actual ten HD sheets, version and exact tested commit are integrated.

1. Run python tests/check_assets.py and python tests/check_release_ready.py on the integrated tree. The second gate deliberately fails on legacy art.
2. Verify Linux regression, Windows source and exported binary, Meilin render probe and final 45-pair graphical audit at that exact commit. The latter captures all pairings, tests both fighters' moves, statuses, cooldown recovery and cleanup. Existing runtime probe covers reflection, deflection, clashes, teleport, charge, binding, poison and paralysis.
3. Real rendered captures are evidence of nonblank output and runtime stability on software GL, not pixel-perfect visual approval or Intel GPU performance. Owner accepted previous local build; test integrated art on PC.
4. Refresh README, changelog and screenshots from actual HD build. Fast-forward main only after gates succeed; preserve original backup and release.
5. Publish v1.5.0 Windows standalone unsigned x64 executable ZIP and SHA256 after final validation; do not reuse old audit executable or publish legacy assets as HD.

No balance statistics, collision sizes or maps changed in this pass. Graphics readiness labels now avoid needless repeated invalidation; debug release marker no longer indicates a lingering hit after the actual release tick.

## Completed source audit (legacy atlases)
Commit 5fcdf8c passed 593/593 Linux and Windows source/export checks, 57/57 graphical Meilin checks, and all 45 crossmatches (470+471+472 = 1413 checks; 45 captures; zero failures). These are not validation of uncommitted HD artwork. [Crossmatch](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48501285837). UI redesign adds a consistent charcoal/gold theme, two portrait cards, stage/setup column, new loading composition using original roster, compact HUD treatment and actual loading transition. The final compressed WebP is supplied with the local asset integration package, not in the remote tree yet. Before integration the fallback uses existing portraits. Strict gate validates image hash, all 10 approved atlas hashes and runtime asset allowlist. All 23 existing gameplay images are referenced; no valid gameplay art removed. Export includes only three required runtime JSON files, excludes development docs/screenshots/tests, fixtures, manifest and tooling. Final package/test gates still required; no main push or published release yet.

## UI and release pipeline validation
06884a9 passed 593 source/export checks on Linux/Windows, 57 graphical animation checks, 38 UI checks, and 1413 checks across 45 pairs. Final release workflow triggers on main only, requires the strict asset gate and tested Windows export, creates stable tag v1.5.0 and ZIP/checksum without overwriting any existing release. Dev validators additionally enforce strict gate for 1.5.0. Local asset integration package uses verified original bytes, updates metadata/version/readme, and must be committed and pushed to development. Verify integrated exact commit across all required CI workflows before fast-forwarding main. No additional approval is needed for the requested v1.5.0 promotion after gates pass. Preserve backup branch and old release.
