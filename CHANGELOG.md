# Changelog

## 4.1.0: Ringside

**Final official release.** The original project is no longer actively maintained. Development can continue in community forks under the existing [licensing terms](LICENSING.md).

### Added

- Expanded to 20 playable fighters and five arenas. Rivet, Kheya, Pivvi, Jori, Kiln, Nuri, Orrik, Benu and Ghum join the original roster. Each has their own moves, story and voiced lines.
- Added a customizable mobile joystick with separate Jump; the directional-button layout remains available. Desktop uses the keyboard and in-game key guide.
- Changed the command special to tap and release **Block → Dodge → Light**. A clean hit deals 40 HP. Added a separate 60 HP Finisher that unlocks after taking 60 HP from the opponent, and a separate Regen action that restores up to 15 HP on a 30-second cooldown.

### Changed and fixed

- Rebuilt the launch art, tightened Hero Select, and improved roster labels on phones. Mobile launcher art uses separate adaptive layers on Android.
- Fighters now land after an airborne K.O. or timeout; blocked hits keep a braced pose rather than a clean-hit flinch.
- Fixed invisible fighters on the Android Compatibility renderer by drawing the authored animations without the optional pose shader.
- Interrupted swipes no longer switch or lock the arena picker. Desktop keyboard focus goes to Match Options and the round results instead of getting lost.
- Same-Wi-Fi play requires matching builds. It is local network play, not internet matchmaking.
- Kept obsolete source art out of the current exports and refreshed the README with real game captures.

## V4.0.9: command specials

- Added one original command special for all 11 fighters. Tap Down twice, then Light. A clean hit removes up to 40 HP.
- Each move uses its own wind-up, strike and recovery pose sequence.
- Same Wi-Fi matches require both players on 4.0.9.

## V4.0.8: playtest fixes

- Corrected Blaze’s opening line and recording.
- Improved CPU approach, defensive reactions, and Taal’s beat timing without changing human move stats.
- Made fighter tags, touch arrows, and the desktop results screen easier to read.

## V4.0.7: Hero Select and Taal voice

- Fighters swap who advances and retreats every half second until the matchup is confirmed.
- Added original Taal dialogue for selection, match intro, Downbeat, and victory.

## V4.0.6: responsive arenas

- Rebuilt all five arenas as centered panoramas; the playable floor and ledges match the artwork across screen shapes.
- Storm Observatory has one moving upper deck. Forest Ruins has two swinging decks with a decorative connecting chain. Riders move with the surface and can jump or drop through.
- Same-Wi-Fi sessions require matching arena builds and reset platform motion on rematch.
- Fixed a near-center fall edge case so respawn uses the fighter’s starting side when needed.

## Unreleased: launch-to-rematch redesign

- Restored the illustrated loading banner with Titan’s animation in a separate strip. Start opens Mode & Arena with direct mode choices and swipeable arena art.
- Replaced paginated fighter browsing with one wrapping eleven-card Hero Select carousel, keeping separate P1 and P2 choices.
- Added arena-specific side scenery without stretching the playfield or changing collisions. Added original menu sounds that respect Master and SFX volume.
- Show K.O., Double K.O. or Time Up before the winner or Draw, then reveal the lower results bar and its Rematch and Main Menu controls.
- These source changes are not included in the published v4.0.4 downloads.

## V4.0.4: keep Android arena artwork visible

- The unmodified arena sprite stays visible even if a device cannot draw the decorative widescreen shader. The stage dimensions and collision geometry are unchanged.

## V4.0.3: expanded same-Wi-Fi and audio

- Same-Wi-Fi support now covers all 11 fighters and five arenas, with optional host-controlled healing. Both machines need the new protocol.
- Added Master, Music, and SFX controls, original fight music, and distinct impact, block, jump, dash, and KO cues.
- Retuned Titan’s delivery without changing his lines.

## Unreleased: audio options

- Added persistent Master, Music, and SFX controls to setup, fighter select, and offline pause. The Coinlight menu loop can be enabled from Audio without a launch flag. Added the original Round Current battle loop and synthesized impact, block, jump, dash, and KO effects.

## V4.0.2: optional recovery

- Added optional offline healing on a clean heavy hit, capped at 8 HP and on an 18-second per-fighter cooldown. Neither knockouts nor the Wi-Fi rules change.
- Removed the visible version badge and use SmashFrnds as the Android launcher label.

## V4.0.1: widescreen and guided launch

- Added an 11-fighter boot banner and a short Titan dash. Start leads to Mode & Arena, Ready opens Hero Select, and Start Match enters the arena.
- Preserved arena proportions and collision geometry, removed duplicate side art, kept Android Exit within the safe area, and exposed Controls before a match.
- Put the eleventh fighter and both new arenas in the normal offline flow; maintained the existing LAN roster and arena compatibility.

## Unreleased: mobile controls

- Redesigned the eight touch controls and aligned them in movement and action diamonds. Jump is on the movement side; Light sits at the outer edge of the attack side.
- Touch Layout editor now saves per-button size and opacity as well as placement. Left/right-handed modes and global defaults still work. Malformed saved values fall back safely.
- This is newer source than the public V4 Preview downloads.

## V4 submission candidate

- Replaced the drop-down flow with a two-slot face-off: inward-facing animated fighters, a shared picker, stories, and compact pagination.
- Added branded startup/loading, clearer compact touch targets, and a readable Leave control in the touch LAN interface.
- Added 130 voiced selection, intro, signature, and victory cues with captions. The optional original Coinlight menu loop is off by default.
- Checked the Windows, macOS and Android packages and reran gameplay and two-process LAN probes. This is not a public release, an iPhone build, or evidence of physical-device cross-play. See the [V4 checkpoint](docs/V4_CHECKPOINT.md).

## V3 development preview (not released)

- Added the optional Arcade Night local tournament bracket and prepared an unsigned iOS simulator build. The V3 simulator result does not apply to V4.

## V2 development candidate (not released)

- Added dedicated Windows, macOS and Android Wi-Fi preview exports and host-authoritative local-network matches. Cross-device tests gate promotion.
- Arena falls still cost 25 HP. Surviving fighters now respawn on the opposite side; 0 HP never respawns.

- Added movable mobile controls, clearer health cards, and consistent Frost ice effects across platforms.
- Added Easy, Normal and Hard CPU behavior and fixed a cooldown issue that could prevent edge recovery.

- Retuned five fighters for health-only combat using matched and held-out AI bouts; preserved their signature effects. The tests found narrower disparities, not competitive parity.
- Consolidated duplicate projectile-lifetime bookkeeping without changing hit rules. Cross-platform validation of this combined candidate is pending.

## Unreleased — health-only candidate

- Replaced displayed percentages and stocks with 100 HP, zero-HP KOs, a 25 HP fall penalty, HP-based timeout results, and full-health rematches.
- Repaired projectile ownership on reflection and invalidation on fighter respawn or KO. Added regression checks for normal HP loss, lethal projectiles and lingering shots.
- Added Android developer export, wide-screen support, touch controls, and emulator checks, plus offline desktop validation. LAN transport is groundwork, not playable multiplayer.
- Added a same-commit Windows, macOS, and Android test-bundle procedure. See the [current checkpoint](docs/ANDROID_CHECKPOINT.md) for verified and pending platform results. This candidate is not the v1.5.0 public download.

## v1.5.0

- Ten distinct signature fighters and three arenas with revised HD artwork.
- Swept projectile collisions, terrain checks, animation-synchronized strikes and improved defensive mechanics.
- Character scale 1.25×, revised character select and HUD, and cinematic loading artwork.
- Three graphics presets, FPS indicator, rendering efficiency improvements and compact runtime asset inventory.
- Comprehensive source, graphical, collision and Windows executable regression checks.
- All ten 1024×1024 HD atlases, compressed cinematic banner and four actual viewport captures integrated at 9b7c93b.
- Final integrated Windows export, Linux regression, UI, animation and 45-pair graphical audit passed. Fixed release checksum CRLF handling; stable publication succeeded with LF-only checksums.
- Main and development are the only supported branches; the obsolete rollback branch has been retired. Older development details remain in Git history.

- Published 2026-12-10 09:39 UTC. Stable tag v1.5.0 at 560036a6d48c3e8d60f57877c2843d095c9c78cc. [Release](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/releases/tag/v1.5.0) · [Successful release workflow](https://github.com/TahashiburRahman/2.5D-smashfrnds-game/actions/runs/48516309898). All ten HD atlas hashes and final asset gate passed; Linux source, Windows source and Windows standalone EXE each passed 593/593 checks; 45/45 graphical crossmatches (1,413/1,413 checks), 38/38 UI checks, 57/57 animation render checks and 180/180 balance simulations completed. Both downloadable executable and ZIP SHA-256 verified. Legacy branch deletion succeeded.

## V4 source completion

- Added fighter edge contrast, clearer compact roster portraits, and an offline Taal Lab with a separate touch layout.
- Verified Taal against the ten original fighters across both sides and three arenas; the normal LAN roster is unchanged.
- The public V4 Preview binaries remain pinned to their earlier tested source. An iPhone IPA must be signed and provisioned before it can be installed.

## V4 offline stage and display polish

- Added Ferry Ghat at Dusk and Storm Observatory to the offline lab; standard LAN retains its three maps.
- Added a small backing behind desktop shortcut hints and simplified the V4 header.
- Added skills for arena collision alignment and exact platform QA.
