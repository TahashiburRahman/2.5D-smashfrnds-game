# SmashFrnds V3 concept: Arcade Night

**Status:** playable opt-in local prototype, not a V3 release. This branch starts from the V2 preview source; confirm the final stable V2 revision before implementing anything on top of it.

## What someone should see in five minutes

1. Enter **Training Room**, choose Frost or Volt, and see one readable prompt to land a signature move. A practice dummy can stand still or block. Use the existing art and the shared combat rules.
2. Return to the menu and start **Arcade Night**. Four friends enter a compact bracket and select fighters. Run two local semifinals and a final, with clear results and an easy restart. One device and two controllers or existing local bindings are enough for the first demo.
3. Add same-Wi-Fi match support to the bracket only after V2 cross-play is proven. The V3 demo must still work offline. Leave online matchmaking out of the first version.

## Why this is the next milestone

V2 gives friends a way to play; V3 gives them a reason to come back. Training teaches the existing cast without flattening move identities, and a short bracket makes the improvement obvious in a live demo. Reuse the fighters, arenas, sound, and simple V2 UI. Keep the optional contact sprites separate until visual review. No server, paid signing, new fighter art, or second combat ruleset is assumed.

## Build in this order

- **1. Bracket logic:** pure four-player bracket state in its own small script, using match result rather than duplicating combat. Cover semifinals, final, tie/replay, leaving a match, and reset. Keep it out of `main.gd` except a thin entry point.
- **2. Training drill:** one clear cue, existing fighter behavior, practice reset and clean exit. Confirm no change to normal local match, CPU levels, or 25 HP opposite-side respawn.
- **3. Presentation:** build a single readable bracket screen and one short drill screen. Test keyboard, touch, and text clipping at 16:9 and 20:9; reuse current palette and sprites.
- **4. Platform gate:** verify one local bracket and one drill on actual Windows and Android builds, then validate the native universal Mac app. Test same-Wi-Fi mixed-device bracket only if that enhancement is added; don't advertise it before a real played match and rematch.

## Judge it

From a fresh launch a new player can find the practice drill and start an offline bracket without instructions. All three normal modes remain intact, no regressions in V2 health/controls, and every match has a clear result. A real 30–60 second capture should show a drill success, a bracket advancing, and a final winner. Use real captures, not mockups, when presenting what works.

## Prototype checkpoint

`scripts/arcade_bracket.gd` now holds four-player registration, two semifinals and a final, draw replay, leave/retry, restart, and reset without accepting stale match results. `tests/arcade_bracket_probe.gd` passed 22 Godot 4.3 headless checks. The opt-in local menu connects this module to the existing fighter selector and match result. Desktop demo: `godot --path . -- --smashfrnds-arcade-night`. Start from the Arcade Night button; both semifinals and final use the same local controls. Godot 4.3 passed 22 bracket checks, 20 full flow checks (including draw/leave/rematch), 29 simulated iPhone touch checks, 54 mobile checks and 610 gameplay checks. No native iPhone export or physical playtest has been performed. Next capture a complete desktop playthrough and follow [the iPhone plan](IOS_V3_PLAN.md). See [open source references and clean-checkout proof](OPEN_SOURCE_REFERENCES.md). This branch is separate from V2.
