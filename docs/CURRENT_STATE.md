# SmashFrnds v1.5.0 — current checkpoint

Repository: https://github.com/TahashiburRahman/2.5D-smashfrnds-game
Active development: develop/v0.1.1-hd-visuals. Stable: main. Owner explicitly requests both at v1.5.0 and removal of obsolete legacy branch. Historical Git commits/tags retained.

## Released game
Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

All ten HD 1024×1024 RGBA atlases, ten portraits, three maps, cinematic WebP, four actual game screenshots and final version/export settings are committed. No asset reinstall required. The published tag identifies the exact tested runtime; the post-release documentation update changes no runtime or exported assets.

## Gameplay and invariants
Godot 4.3 CI / 4.7.2 owner Windows; GL Compatibility, 1280×720 logical coordinates; 60 Hz physics, 60 FPS display cap. 10 fighters, 3 arenas, 3 stocks / 180 seconds, percent damage/ring-outs, local 1v1 or CPU. Profile v8. Preserve accepted 1.25x scale, 45×115 body, feet anchors, animation-clock release, terrain occlusion, swept shots, shared CC immunity, one reflection, visual-only Nyx echoes. Keep all signature abilities: Aegis reflection; Blaze Ember Rush/burn; Dune arrows; Frost freeze/slow; Meilin deflect/wind; Nyx poison/echo; Shade blink/drain; Thorn binding/bonus lash; Titan charge/shatter; Volt paralysis. Presets Performance/Balanced/High, F3 collision and F4 FPS. Owner Intel HD530 ANGLE fallback, freeze not reproduced after optimization. Do not claim hardware FPS or human competitive balance from software CI. 630-match v8 audit: see BALANCE_AUDIT.md for evidence; no aggressive changes without request.

## Next work
Verify actual branch SHAs, v1.5.0 release asset list and exact CI before any changes. Use SKILLS.md, AGENTS.md and .agents/skills/smashfrnds/SKILL.md. Read relevant code only. Do not reinstall approved artwork or overwrite stable release. Future releases require a new version, not replacement of v1.5.0. No force-updating active branches. Keep main stable; owner explicitly directs signing preparation to main. Normally use development for gameplay changes. Legacy branch retirement completed; only main and development remain. No outstanding release blockers. Next feature work is owner-directed.

Local Windows: cd "$HOME\Downloads\smashfrnds\2.5D-smashfrnds-game"; git fetch --prune origin; git switch main; git pull --ff-only origin main. Preserve any uncommitted changes before switching. Run standalone EXE from Releases or Godot with --path .; find actual Godot executable again after terminal restart. P1 A/D W S+W F G H R; P2 arrows J K L U; P guide, Esc pause.

## Signing preparation on main — 2026-12-10
Owner initially approved GPL-3.0-only for own source code; subsequent authorization also covers original owner-created Gemini-assisted artwork to the extent rights are held. GPL text, scope, Godot notices, partial asset audit, draft signing policy and intentionally non-executing signing workflow template prepared. Asset rights, privacy audit, Godot export eligibility, SignPath approval, MFA and configuration remain pending. No runtime changes or stable release changes. See docs/SIGNPATH_SETUP.md. Do not activate signing or publish until gates are cleared.

Owner reports the whole game was built with AI and explicitly requests this signing preparation on main. Record provenance in docs/ASSET_LICENSE_AUDIT.md; separate media license permission subsequently granted; independent rights clearance still pending. Signing template remains inactive and no executable or version was changed.

Owner clarified artwork is made by owner and Gemini AI, not assumed ChatGPT artwork. Application brief: docs/SIGNPATH_APPLICATION.md. SignPath must review project reputation, licensing and the Godot export/installer route; no certificate or account authorization is available through the repository. Media license grant subsequently confirmed. Do not submit signing requests or overwrite v1.5.0. Even a valid signature cannot guarantee no SmartScreen prompts. See https://learn.microsoft.com/en-us/windows/apps/package-and-deploy/smartscreen-reputation.

Owner explicitly authorized GPL-3.0-only for all original SmashFrnds artwork created by the owner with Gemini to the extent rights are held. LICENSING.md, README, asset audit and application brief updated on main. No artwork bytes, gameplay, workflow activation or release files changed. Application submission, provider eligibility, account/MFA authorization, and actual signing remain pending.

## Unsigned Windows diagnostic — 2026-12-10
Owner reports SignPath application submitted; approval and certificate not yet available. Added an artifact-only Windows test workflow on main, using the verified Godot 4.3 CI export procedure with separate PCK, source and EXE smoke tests and SHA256 manifest. The diagnostic is explicitly unsigned, does not change the game version or stable export preset in Git, and cannot establish SmartScreen reputation or OS compatibility. No public release publication step. Check exact workflow results before downloading; do not disable Windows security. Existing v1.5.0 tag remains immutable.

## macOS port — 2026-12-10
Owner requests Universal 2 Mac app and direct README download, with Gatekeeper acceptance. Added macOS preset and artifact-only default workflow on main, with optional manually authorized Apple Developer ID signing/notarization, native smoke checks on both Intel and Apple Silicon runners, and publish/update README only after verification. Apple credentials and notarization are not available yet. Existing Windows tag/EXE unaffected. See docs/MACOS_DISTRIBUTION.md. Verify exact CI before claiming a Mac build exists; do not publish ad-hoc signed test as a warning-free release.

## Three-download layout and macOS export fix — 2026-12-10
Owner requests Windows standalone EXE, Mac .app and one combined ZIP containing both. README now uses a three-row availability table; public Mac and combined links gated on notarization and successful tests, while old Windows EXE remains unsigned. Initial Mac run 48534650264 passed source smoke 593/593 but failed export because ETC2/ASTC import was disabled. Enabled Godot texture import setting for Universal export and added combined archive job with original Windows EXE hash and re-extracted Mac signature validation. Verify new CI before claiming binary availability. No stable release overwrite.

## Mac runnable preview — 2026-12-10
Owner prioritizes a working .app over waiting for notarization. Run 48537241194 completed native export but failed on lipo argument order; corrected both invocations. Enable public ad-hoc-signed preview release v1.5.0-macos-preview.1 and combined ZIP after exported native smoke tests and package checks; disclose Gatekeeper limitations, retain optional separate notarized release path. No stable Windows overwrite or security bypass. CI results pending.
