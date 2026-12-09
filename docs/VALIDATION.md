# Validation status

GitHub review: both branches began at asset baseline 9014fddb20df78e4bfde35830367ecd6160d4d9d. The repository tree contains 10 fighter portraits, 10 atlas PNGs, 3 map PNGs, roster JSON, animation JSON and asset documentation. All metadata paths, 4x4 grid, anchor and clip names were inspected. No existing art was intended to be changed.

This revision is based on the prior core prototype, with metadata-driven atlas filenames and separate ground/upper ledge collision layers. Godot executable is unavailable in the authoring environment; engine import, GDScript compilation, automated smoke tests, manual playtest and EXE export are NOT executed. The provided tests must be run on a machine with Godot. Collision coordinates are estimates. Visual quality and frame consistency require manual inspection.

See TEST_PLAN.md for pending acceptance checks.

## Candidate review (2026-12-09)
Local prior asset checker passed all 23 PNGs and the JSON contract. All 26 asset files from the local archives match the current GitHub blob hashes. The source was reviewed and patched for identified gameplay issues. Direct Godot download failed due to unavailable network/DNS in the authoring environment, and no installed Godot executable was found. No engine run or executable build has been performed locally. CI source and exported-binary probes are prepared; check the actual Actions logs for pass/fail. No human playtest has taken place.
