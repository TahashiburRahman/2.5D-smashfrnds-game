# SmashFrnds — current resume checkpoint

Updated 2026-12-10. This file supersedes outdated progress statements in older AGENTS.md, README.md, HANDOVER.md and ANIMATION_PROGRESS.md; retain those as history. Read the repository skill at .agents/skills/smashfrnds/SKILL.md. This documentation-only checkpoint does not change the validated source.

## Verified state
- Repo: https://github.com/TahashiburRahman/2.5D-smashfrnds-game
- Active branch: develop/v0.1.1-hd-visuals
- Last verified gameplay commit: 91c0ad0a3324d245ea99d8bd976dbc569272d926 (graphics quality and HUD optimizations).
- Main: e3d4a84687941a60fdfc4b25169cf960c7356ecc (interim portrait/map checkpoint).
- Original rollback: backup/v0.1.0-core at 5b4e3a4f63ad0cee02294d4f4e7ae2e965af0fac; original playable release v0.1.0-dev.4. Preserve.
- Latest gameplay commit passed [Linux CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48499290141) 589/589, 180 paired short matches; [Windows CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48499290088) 589/589 source and 589/589 exported executable; [graphical CI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48499290378) 57/57. All completed success; software GL graphical test is not owner GPU FPS evidence. Latest Windows build is a CI artifact only, not a published beta.
- Owner approved 1.25x fighter size, confirmed Meilin freeze did not recur after 7c73df0, supplied clean startup/shutdown log. Latest owner feedback after graphics update: "Now i think it's good." No measured FPS provided. Owner uses Godot 4.7.2 Windows and Intel HD 530, ANGLE D3D11 fallback, driver 27.20.100.9664. CI Godot 4.3.
- Graphics dropdown Performance/Balanced/High: cosmetic redraw 15/30/60Hz; reduced optional particles/glow/AA; F4 FPS; 60 FPS cap in real sessions. Default Balanced; Performance recommended on Intel. No art or gameplay changes.

## Current game
10 fighters, 3 arenas, original Smash-inspired percent/knockback and ring-out combat, 3 stocks/180s; 1280x720 logical canvas, GL Compatibility. Shared 45x115 body, 1.25x default display cell height (216 logical px), feet alignment. Physics-synchronized prep/strike/recovery, swept projectiles, terrain occlusion, collision debug, pause and guide. Profile v8 is current. Unique roles:
| Fighter | Signature |
| --- | --- |
| Aegis | Timed shield reflection, tank |
| Blaze | Ember Rush and burn combo |
| Dune | Long-range arrows and heavy clash |
| Frost | Slow shard, Glacial Prison freeze |
| Meilin | Gale Palm wind/close frontal deflect |
| Nyx | Poison, rapid visual shadow echoes (no bonus damage) |
| Shade | Blink teleport, orb and damage drain |
| Thorn | Binding and bonus lash |
| Titan | One-shot projectile-shattering charge, heavy armor |
| Volt | Contact Overload paralysis, ranged bolt |

## Balance evidence and outstanding tuning
Profile v7 540-match audit passed; profile v8 [630-match audit](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48492419659) completed all nine jobs. 540 short tests (30s, only 2 natural finishes) plus 90 full normal rounds (all finished). Outright wins, draws listed separately; short 108 per fighter, full 18 each. CPU heuristics, limited seeds and capped tests are not human competitive rankings.
| Fighter | Short W/D | Full W |
| --- | ---: | ---: |
| Aegis | 80/2 | 18 |
| Blaze | 59/2 | 7 |
| Dune | 50/3 | 2 |
| Frost | 26/1 | 7 |
| Meilin | 46/1 | 7 |
| Nyx | 54/2 | 8 |
| Shade | 53/5 | 10 |
| Thorn | 43/1 | 10 |
| Titan | 70/3 | 14 |
| Volt | 47/4 | 7 |
Aegis/Titan strong in full rounds, Dune weak there despite reasonable short results. Frost weak in short tests. Avoid endless tuning without owner request; owner now likes gameplay. Keep v8 until more human playtest or explicit balance task. Graphics changes after audit were visual-only; 180-match smoke comparison also passed.

## Most important release blocker
Remote tree at 91c0ad0a3324d245ea99d8bd976dbc569272d926: all ten atlases still exactly match original legacy blob IDs (512x512). Ten replacement portraits (1024x1024 RGBA) and three map PNGs (1920x1080 upscaled from 1344x756 JPEG, not native 4K) are committed. Ten replacement animation sheets were prepared from owner-provided Gemini artwork outside repo in previous chat, but their actual local installation and binary push are NOT verified. Do not regenerate them or assume previous ZIP exists. Locate original package/files in Downloads or recover from conversation/library if available. Previous package name SmashFrnds-Beta-1.5.0-Integration.zip; installer was prepared against older branch, so inspect against current HEAD before applying. Preserve newer combat/graphics/docs. Expected 1024 RGBA 4x4 256 cells, [128,224] anchor, default display height 172.8 before 1.25x multiplier, Titan 150. Verify exact metadata, actual art alignment, and hashes. Legacy global fallback remains. No beta version bump, main merge or beta release yet.

## Resume / release checklist
1. Ask owner to run git status --short, git branch --show-current, git log -1 --oneline, python tests/check_assets.py and python tests/check_release_ready.py. Inspect actual local atlas dimensions; do not discard edits.
2. Reconcile 10 prepared HD sheets/metadata and commit binary changes from local Windows checkout, only intended paths. If missing, recover original files first. Verify remote tree, current exact CI, graphics alignment and F4 FPS.
3. Update beta version/export path to 1.5.0-beta, new screenshot gallery with real captures, README and changelog; run strict gate, source, graphical and exported EXE checks.
4. Obtain explicit owner approval before fast-forward main, then publish verified Windows beta prerelease with checksum. Original backup/release stay intact. Do not use old prerelease workflow on main or label legacy asset build as full beta.

## Windows quick commands
Close game. VS Code PowerShell; variables disappear after terminal restart. Repo path below:
```powershell
cd "$HOME\Downloads\smashfrnds\2.5D-smashfrnds-game"
git status --short
git branch --show-current
git pull --ff-only origin develop/v0.1.1-hd-visuals
# Only continue if on the development branch and pull succeeded.
$godot = Get-ChildItem "$HOME\Downloads" -Recurse -Filter "Godot_v4.7.2-stable_win64_console.exe" -File -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName
if (-not $godot) { throw "Godot executable not found" }
& $godot --headless --editor --import --path .
& $godot --path .
```
Controls: P1 A/D W S+W F G H R; P2 arrows J K L U. P guide, Esc pause, F3 collision, F4 FPS. If freeze recurs launch with --verbose --log-file "$HOME\Downloads\smashfrnds-debug.log"; capture whether timer or only fighter stops. Local smoke: & $godot --headless --path . --fixed-fps 60 --script tests/smoke_test.gd.

## Start a fresh chat
"Continue SmashFrnds in TahashiburRahman/2.5D-smashfrnds-game on develop/v0.1.1-hd-visuals. Read .agents/skills/smashfrnds/SKILL.md and docs/CURRENT_STATE.md, verify current HEAD and CI, then continue the next open task. Preserve all owner-approved features and main."

## Final v1.5.0 promotion request (2026-12-10)
Owner explicitly requested stable v1.5.0, final graphical crossmatch and collision/skill validation, and main promotion when ready. New final audit exercises all 45 distinct pairs, 15 per arena, both fighters' light/heavy/dodge and status checks, one rendered capture per pair, CPU exchange and cleanup. Reduced readiness label churn; F3 highlights actual strike release rather than a whole pose. Final gate requires ten verified HD atlas hashes, anchors, final version/export name. Recovered original prepared HD integration archive from conversation attachments; new local installer required to transfer bytes into owner checkout without overwriting current code. No claim of remote HD upload, final release, or main merge until actual verified results. Previous 589/57 checks at 91c0ad0 remain valid for that commit only.

UI/compact release request: owner requested professional UI, ensemble loading screen and removal of unused runtime assets. 5fcdf8c passed all 45 pairings (1413/1413), Linux/Windows 593/593 and Meilin 57/57. UI redesign and compact export filter follow; see FINAL_RELEASE.md. Original approved portrait composition is compressed WebP 129370 bytes, source bytes must still be integrated locally with ten HD atlases. Do not treat source-only validation as complete v1.5.0.

UI commit 06884a9 verified success: Linux 593/593, Windows source/export 593/593 each, 57/57 Meilin render, 38/38 UI, 45/45 unique graphical pairings (1413/1413 checks). [UI](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48502883369), [crossmatch](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48502883299), [Linux](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48502883476), [Windows](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48502883245). These ran with legacy atlases and loading fallback. Final release workflow prepared for main, strict v1.5.0 gate required. Dev validators run strict gate when version 1.5.0. Local integration of prepared 10 atlases and 129370-byte loading WebP remains necessary; no actual main promotion or published tag yet. Owner already authorized main promotion after integrated tests. Source-only commit is not permission to bypass the gate.

## Final release handoff (cinematic banner)
Owner approved v1.5.0 stable main promotion and requested updated AGENTS, SKILLS, README, CHANGELOG, project version, export name, actual screenshots and playable Windows EXE. Replaced roster lineup loading layout with cinematic art presentation; final WebP hash 0546017e1f23bbb0cece9875918792d0ef2c9b6164af508da1a6c495224d1933, 260834 bytes. The ten HD atlas binaries and WebP still require local installation/push. New release workflow is gated on exact version 1.5.0 and all assets/screenshots, runs Linux + graphical 45-pair/UI/animation + Windows build and EXE tests at exact SHA, then non-force fast-forwards main and publishes the raw standalone EXE plus ZIP and SHA256. No release or main update until gates pass. Source-only prior CI is not evidence of integrated asset success. Updated local package supersedes earlier Final.zip.

<!-- FINAL-ASSET-INTEGRATION-V150 -->
## Final v1.5.0 asset integration
The local release installer has installed the ten exact prepared 1024×1024 RGBA atlases and the compressed 1280×720 cinematic loading WebP. Per-fighter metadata, final version and export filename were updated. `beta_manifest.json` retains SHA-256 records for the approved atlas bytes. Older notes describing 0/10 committed HD atlases are historical; verify the actual commit and CI before asserting that the assets were uploaded or the release published. All original portraits and maps remain unchanged. The final integrated candidate must pass the strict gate, gameplay, animation, UI, full 45-pair graphical sweep and Windows export checks. Main promotion is authorized by the owner once those checks pass. The gated GitHub workflow promotes the exact tested commit and publishes the standalone EXE, ZIP and checksum; verify the actual result, not just the workflow definition.
<!-- END-FINAL-ASSET-INTEGRATION-V150 -->
