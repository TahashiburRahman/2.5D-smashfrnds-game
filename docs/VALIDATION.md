# Validation status

<!-- SIX-ANIMATION-STATUS -->

**Current animation checkpoint (2026-12-09):** six new 1024x1024 RGBA animation sheets reviewed/prepared outside the repository (Aegis, Blaze, Dune, Frost, Meilin, Nyx); binary transfer to GitHub is pending local installation and push. Four sheets remain to generate: Shade, Thorn, Titan, Volt. The current committed atlases remain legacy until the installer and asset commit succeed. Next: install the six-sheet package on develop/v0.1.1-hd-visuals, validate and test gameplay, then push; continue with Shade after generation quota refresh. See docs/ANIMATION_PROGRESS.md. Main and original V0.1.0 backup stay untouched.

<!-- END-SIX-ANIMATION-STATUS -->

GitHub review: both branches began at asset baseline 9014fddb20df78e4bfde35830367ecd6160d4d9d. The repository tree contains 10 fighter portraits, 10 atlas PNGs, 3 map PNGs, roster JSON, animation JSON and asset documentation. All metadata paths, 4x4 grid, anchor and clip names were inspected. No existing art was intended to be changed.

This revision is based on the prior core prototype, with metadata-driven atlas filenames and separate ground/upper ledge collision layers. Godot executable is unavailable in the authoring environment; engine import, GDScript compilation, automated smoke tests, manual playtest and EXE export are NOT executed. The provided tests must be run on a machine with Godot. Collision coordinates are estimates. Visual quality and frame consistency require manual inspection.

See TEST_PLAN.md for pending acceptance checks.

## Candidate review (2026-12-09)
Local prior asset checker passed all 23 PNGs and the JSON contract. All 26 asset files from the local archives match the current GitHub blob hashes. The source was reviewed and patched for identified gameplay issues. Direct Godot download failed due to unavailable network/DNS in the authoring environment, and no installed Godot executable was found. No engine run or executable build has been performed locally. CI source and exported-binary probes are prepared; check the actual Actions logs for pass/fail. No human playtest has taken place.

## Verified CI result
GitHub Actions run [48233855219](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48233855219) completed successfully at 650cdea85b6243f4c4ef22e6515ba12a706e51e5. [v0.1.0-dev.1](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.1) was published with the Windows ZIP, SHA256 and both runtime logs. The screenshot workflow is a separate graphical smoke run, not human playtesting.

## Controls guide update
The user confirmed the preceding game runs locally. The new guide is a scoped HUD/input change; smoke-probe checks were added but the updated build has not been run locally in the authoring environment. Consult the new Windows CI run for results. Existing art and screenshot gallery are unchanged.

## Compact guide revision
Previous guide build [48242167536](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48242167536) succeeded and [development build 2](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.2) was published. User screenshot confirmed the prior guide was too large. New layout confines both panels to the original HUD height and reserves P for guide, G for heavy attack. Revised input and geometry checks are included; new CI/visual results pending. Existing fighter and map artwork is unchanged.

## Marked HUD gaps / HP / FINISH revision
Previous compact guide Windows CI [48252306707](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48252306707) and screenshot capture [48252306651](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48252306651) completed successfully. This revision aligns the guides to the supplied screenshot, adds a visual HP meter and introduces the finish transition. Existing stock and damage mechanics are unchanged. Runtime probe was extended; new Windows CI and graphical capture are pending. No local Godot execution of this revision.

## V0.1.0 main milestone — confirmed results
- [Windows CI build 4](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48253670345) at 1ab1855e88621749dc17ef8e3c562446178cc407: all configured steps successful (PNG/JSON checks, import, source smoke probe, export, exported EXE smoke probe, packaging and publication).
- [Published Windows build 4](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v0.1.0-dev.4): ZIP, SHA256SUMS.txt, source-smoke.log and export-smoke.log confirmed present.
- [Graphical capture](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48253670290): all steps successful; three screenshot files are present at development head 276f59564d39047599f2cf9431fb4a313e201ef1. Comparison with the tested code shows screenshot-only changes. Promotion adds documentation only.
- Comparison to the original main shows 21 added files and no changes to original assets. Main promotion explicitly authorized by owner. Manual acceptance of the final build is not independently verified; historical pending entries above describe their respective earlier checkpoints.

## V0.1.1 groundwork
Existing metadata confirms 128x128 legacy cells, 21–85 px figure heights across poses, 384x448 portraits, and 1672x941 maps. No original art has been changed. New HD-ready source and synthetic scale test added; CI is pending. Manual visual improvement cannot be claimed until native HD source artwork is delivered and rendered.

## V0.1.1 verified asset checkpoint (2026-12-09)
- [Pipeline CI 48258712010](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48258712010), commit 5099269b8ba42cc87ae69b1b28cb13d384c8676a: success.
- [Portrait CI 48273054678](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48273054678), commit 4246afa61818d42eeee83ea61c7f96abbdeaa8bd: success. Ten per-entry 1024x1024 canvases in roster; owner reported reimport of ten PNGs and game launch.
- [Map CI 48278212628](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48278212628), commit 15e7692eb700bff797012803fa60037889e1fc1c: success. All three source-smoke jobs and asset, import/source test and artifact steps confirmed successful. Linux Godot 4.3 CI, not V0.1.1 Windows export.
- Owner terminal reported PASS for 23 PNGs/metadata; maps 1920x1080, atlases 512x512, portraits 1024x1024. Three maps reimported, game launched on Windows Godot 4.7.2 (Intel HD Graphics 530, ANGLE fallback); owner checked and confirmed, exact F3 geometry and FPS unrecorded.
- Map ZIP review: 1344x756 JPEG source, bicubic conversion/upscale to PNG; not native HD/4K. Current screenshot gallery is V0.1.0, all ten atlases unchanged. No V0.1.1 EXE published.
- Comparison against main confirms ten portraits, roster, three maps, pipeline/tests/docs changed; no animation PNG changes. Main stays at 5b4e3a4f63ad0cee02294d4f4e7ae2e965af0fac. Handover is documentation only. Historical pending entries above describe earlier checkpoints.

## Interim main promotion
- [Handover CI 48279688433](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48279688433), commit 217871bc7cf4ea47b359b693ea12cd53dbbdbf12: completed successfully. This and the three earlier HD CI runs passed before promotion.
- Owner explicitly authorized interim portrait/map main promotion. Original main 5b4e3a4f63ad0cee02294d4f4e7ae2e965af0fac preserved on backup/v0.1.0-core and develop/v0.1.0-core-game. Earlier statements about main being unchanged are historical.
- Promotion changes documentation only relative to tested 217871b. Legacy gameplay atlases remain unchanged. No new Windows EXE, no native 4K maps, final visual/FPS acceptance and animation integration pending. All animation work stays on development branch until approved.
