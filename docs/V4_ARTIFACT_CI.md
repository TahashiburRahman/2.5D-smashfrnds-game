# V4 artifact-only validation

This is a proposed checklist, not a workflow dispatch or a release. The previously delivered ZIP remains tied to its pinned source and hash in the [V4 checkpoint](V4_CHECKPOINT.md); these presets apply to the next tested candidate, not retroactively to that ZIP.

| Godot 4.3 preset | Expected output | Identity |
| --- | --- | --- |
| `Windows V4 Submission` (`--export-release`) | x64 EXE with embedded PCK | 4.0.0.0 shell metadata when resource editing works; unsigned |
| `macOS V4 Submission` (`--export-release`) | Universal app in an inner ZIP | 4.0.0, `io.github.tahashiburrahman.smashfrnds.v4submission`; ad hoc, not notarized |
| `Android V4 Submission` (`--export-debug`) | arm64-v8a and x86_64 APK | 4.0.0, same suffix; debug signing, LAN permission; not Play Store distribution |
| `iOS V4 Xcode Project` | Generated Xcode project (separate) | 4.0.0; not an IPA or evidence of launch |

The V4 presets opt in to `lan_preview` and `fighter_dialogue_preview`. Legacy presets remain unchanged. Use the installed Godot 4.3 editor and matching export templates. The Android job needs its SDK, JDK, and normal debug-signing configuration; never upload the signing config or debug keystore. For Windows shell metadata use Godot's configured rcedit and inspect the final EXE version resource. Archive/PE checks alone are not verification of shell stamping.

## Exact-commit artifact gate

- [ ] Run only after approval to place the candidate in the CI repository. Pin the integrated SHA including the phone-layout fix; verify checkout before import and again before package upload.
- [ ] Use artifact-only jobs with `contents: read`, `persist-credentials: false`, and no signing/publication credentials. No tag, release, branch push, README rewrite, deployment, or existing artifact overwrite.
- [ ] Use the explicit V4 presets above, not their similarly named legacy/V2 counterparts. Record tool/template versions, run ID, source SHA and SHA-256 for every output.
- [ ] Run source gameplay, compact layout, dialogue and two-process multiplayer gates. Check the intended orientation, safe-area geometry, backgrounds, Fight/pause controls, and 0 HP/fall rules.
- [ ] Inspect each produced archive for platform identity and packaging, confirm 10 fighters and 130 voices, and test the resulting binaries (never a downloaded v1.5.0 app) where native or emulated infrastructure exists.
- [ ] Label exact results as package inspection, Linux process tests, Android emulation, Windows/macOS native launch, iOS simulation, or physical-device play. A simulator build is not an installable device IPA. A native launch is not cross-platform play.
- [ ] Upload artifacts and receipts only. Send a single validated ownership-scoped ZIP after package inspection; keep unresolved platforms out of the playable list. Keep release/publish and merging decisions separate.

The existing `final-release`, `branded-build`, and `macos-build` workflows are tied to v1.5.0. Do not repurpose or manually dispatch them for V4. Existing `macos-graphics` can launch a historical binary even on a new commit; it is not V4 export evidence.
