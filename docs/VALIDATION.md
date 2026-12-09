# Validation status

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
