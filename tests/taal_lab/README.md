# Taal training lab

**Local developer lab, not a production roster entry or part of any export.**
This training scene injects Taal as P1 into a local match with the existing P2 fighter.
The default block silhouette is drawn at runtime. Approved portrait and atlas files can be auditioned in this lab only.

From the Godot 4.3 project root, after importing the normal game assets:

```sh
godot res://tests/taal_lab/training.tscn
godot --headless --fixed-fps 60 --script res://tests/taal_lab/probe.gd -- --smashfrnds-lan-preview
```

- **P1 Taal:** A/D move, W jump, F light, G Downbeat, H block, R dodge.
- **P2 sparring partner:** arrows, J light, K heavy, L block, U dodge.
- **Timing:** 1.2 s pulse; the grounded timing window is ±0.12 s across the wrap. Downbeat samples timing when the attack starts, not when it hits. Gold marks the window. Add `-- --taal-beat-audio` to the training scene launch for a soft cue at the actual pulse; default is quiet. The current tune is 15 HP timed, 6 HP mistimed; a mistimed or airborne version leaves 0.34 s of extra recovery and no armor. Standard guard, hit checks, falls, health and knockouts still apply.
- **Scope:** Normal menu, exports, roster, network and assets are unchanged. The stable picker still has ten fighters. No CPU beat logic or LAN compatibility is claimed.

Before production: approve a character design and original atlas; add roster, metadata and voice/story through their existing loaders; measure reach and recovery against all matchups (especially fast pressure and aerial zoning); playtest gold-window accessibility, touch, controller, and authoritative LAN behavior.

## Audition approved art here

Apply the SmashFrnds sprite-intake contract before creating the approval marker. Place
the accepted 1024 × 1024 RGBA portrait at `art/taal.png`, and the standard 4 × 4 HD
pose sheet at `art/taal_animations.png`. After automated preflight **and visual
review**, record the raw PNG SHA-256s in `art/approved.json` under
`portrait_sha256`, `atlas_sha256`, and record `"id":"taal"`. Missing or mismatched
art fails closed to the original greybox. Reimport and run:

```sh
godot --headless --editor --path . --import
godot --headless --fixed-fps 60 --script res://tests/taal_lab/probe.gd -- --taal-require-approved-art
```

This uses a separate isolated loader based on the stock catalog's clip timings.
No changes to the main picker, stock roster, combat profiles, or LAN protocol.

The checked-in Taal portrait and sheet were artist-reviewed and passed the RGBA
atlas preflight (zero failures or flags). Both are loaded only in this lab.
Use `godot --script res://tests/taal_lab/capture.gd` in a graphical environment
to verify the real sprite's idle and timed Downbeat contact pose. Files go to the
Godot user-data directory, not the repository. This does not validate an iPhone
build or any other hardware.

## Try the 11-fighter V4 offline picker

```sh
godot res://extras/taal/offline_roster.tscn
godot --headless --fixed-fps 60 --script res://tests/taal_lab/offline_roster_probe.gd -- --smashfrnds-lan-preview --smashfrnds-arcade-night
```

Open **Taal Lab · Offline** in the standard menu to reach the separate
11-fighter picker. It opens on Taal, and his approved portrait and atlas
load in either slot. **Back · Standard Roster** returns to the normal menu. His **Downbeat** grounded heavy deals 15 HP when committed during
the gold pulse; a mistimed or airborne heavy deals 6 HP and leaves 0.34 s more
recovery. Pulse timing is independent in a mirror. The standard menu and LAN still use the unchanged ten-fighter roster.
The lab and its approved art are included in V4 export presets; the tests are not.

## Owner-approved visual checkpoint

On 2026-12-11 at 03:34 UTC, the owner approved the revised Taal visual style:
the matched-light portrait and 16-pose atlas from commit
`3fbda9461e119113043ac89727bc687a2a8df4f7`. The exact file hashes are in
[`art/approved.json`](art/approved.json). Keep this art as the visual baseline.
The approval covers appearance only, not competitive balance, online play,
merging into the main roster, release, or signing.

- This art snapshot passed **250/250** matchup checks (every original fighter,
  either slot, all three arenas) and **29/29** focused checks (timed/mistimed
  Downbeat, art loading and animation frame selection, audio, and LAN isolation).
- Meter's exploratory CPU sweep found Taal won **3/120** with the stock CPU and
  **10/120** with beat-aware CPU input on the same baseline. A separate
  reach/recovery tuning variant drew **1/120** with stock CPU and **20/120**
  with beat-aware CPU, but was rejected due to problem matchups. These are not
  human balance tests. Retain the existing Downbeat and stock CPU behavior.
