# 4.1.0 development review

This is a development build, not the repository's public release. The verified
eleven-fighter checkpoint is `761e92f`. The development branch now adds nine
real playable fighters:

- **Rivet** (anti-air boxer), **Kheya** (single-ring lane control), and **Pivvi**
  (jump-clearable low sweep).
- **Jori** (long tip-only ribbon strike), **Kiln** (short lid clap), and **Nuri**
  (short-range orb and wings).
- **Orrik** (grounded shove), **Benu** (long step kick and short turn), and
  **Ghum** (shallow tail sweep).

All 20 use the same round rules and input system. The command special
(Block → Dodge → Light) hits for 40 HP, the separate locked Finisher for 60 HP,
and the separate Regen action restores up to 15 HP with a 30-second cooldown.
Android and iPhone layouts default to a digital stick with a separate Jump and
an optional button layout. Desktop has keyboard controls and an in-game guide.
There are five arenas. Same-Wi-Fi is not internet matchmaking; peers must
match the roster order and rules revision.

## Evidence and known limits

- Local Godot 4.3: 1,137 smoke checks, 159 command checks, 266 finisher checks,
  and all 120 Ogg voice cues validated in the 20-fighter source.
- The loopback check covered all 20 slots on both seats. This does not replace
  physical Android-to-iPhone testing. A locally signed Android debug artifact,
  Windows EXE, ad-hoc Mac app, iPhone Simulator and unsigned iPhoneOS compile
  are distinct things; the unsigned IPA is not installable.
- Matchup balance is a separate workstream. CPU-vs-CPU results estimate the
  shipped bot behavior for the chosen seed and arena mix. They do not establish
  human competitive balance. Regen and the player-triggered command specials
  are not part of the CPU balance matrix.
- See `FIGHTER_VOICE_CREDITS.json` for local synthetic voice provenance.
  The original new fighter imagery and the new Rivet–Aegis key art were
  AI-assisted; the 20-fighter banner is composed from the in-game sprite poses.
  This development history makes no claim of external endorsement or name
  clearance.

To review the build: **Start → Mode & Arena → Ready → Hero Select → Start Match**.
Try a fighter on each side of the roster wrap, switch between stick and buttons
on the phone layout, and confirm the result screen and rematch. CI artifacts
are attached to the development commit's Actions runs, not GitHub Releases.
