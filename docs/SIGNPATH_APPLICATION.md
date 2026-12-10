# SignPath Foundation application brief (draft; not submitted)

Application: https://signpath.org/apply
Terms: https://signpath.org/terms
Project: SmashFrnds
Maintainer / GitHub owner: TahashiburRahman
Source and homepage: https://github.com/TahashiburRahman/2.5D-smashfrnds-game
Published release: https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0
Verified historical release CI: https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898
Source-code license: GPL-3.0-only for owner's contributions; original owner-created Gemini-assisted artwork also GPL-3.0-only to the extent rights are held. Upstream Godot and bundled dependency notices are preserved separately.

## Proposed application description
SmashFrnds is a free-to-download original 2.5D platform fighting game developed with AI assistance, using Godot 4 and GDScript. It includes ten distinct fighters, three arenas, local two-player play and single-player CPU combat. The project owner created the artwork with assistance from Google Gemini. The project is publicly maintained on GitHub and has a published Windows x64 release and automated regression testing. We seek trusted signing for future Windows builds to reduce unrecognized-publisher warnings, using verifiable GitHub Actions artifacts, manual release approval, product/version metadata, and signature and checksum verification.

## Questions for Foundation
- Is a Godot 4.3 game export with official upstream engine template and project-authored game data eligible for direct Authenticode signing under the own-binaries rule? If not, may we sign a project-built installer EXE containing the upstream runtime and separate PCK?
- Is the chosen media license sufficient for the AI-assisted original artwork as explicitly granted and documented in LICENSING.md?
- Does the project's currently verifiable reputation meet the requirements, or is further evidence needed?

## Before submitting
Owner has approved GPL-3.0-only for original Gemini-assisted artwork to the extent rights are held; confirm relevant input and redistribution rights, document all components, confirm maintainer roles and MFA on GitHub and SignPath, finish privacy and dependency review, and accept provider terms. Use truthful, current project evidence; do not claim approval, ownership of third-party assets, download volume, or results of tests that were not performed. Do not submit passwords, private keys, recovery codes or API tokens in application text.

## After approval
Authorize the GitHub integration, configure a restricted signing API token in GitHub Actions secrets and the approved project/artifact/signing policy IDs, enforce verified build origin and manual approval, and implement and test the approved packaging route for a new release. The published v1.5.0 tag is immutable and its embedded-PCK executable remains unsigned. Any new signed release requires fresh checksums, exact-source references, notices, and post-signing tests. A trusted signature does not guarantee the absence of all SmartScreen prompts or support on Windows 7/8. A project-built setup EXE is an alternative single-download distribution if direct signing is not eligible.

References:
- https://signpath.org/terms
- https://docs.signpath.io/trusted-build-systems/github
- https://docs.godotengine.org/en/4.3/tutorials/export/exporting_for_windows.html
- https://learn.microsoft.com/en-us/windows/apps/package-and-deploy/smartscreen-reputation
- https://policies.google.com/terms?hl=en-US
