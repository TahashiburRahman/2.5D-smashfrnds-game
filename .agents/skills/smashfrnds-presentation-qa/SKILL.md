---
name: smashfrnds-presentation-qa
description: Design and review the SmashFrnds launch-to-rematch flow, including loading, mode and arena selection, fighter carousel, and K.O. presentation. Use for UX redesigns, phone screenshot feedback, and full pre-release visual playthroughs.
---

# Launch-to-rematch presentation

Define the action and visual focus for each screen before styling. A screen can pass geometry checks and still communicate the wrong action.

- **Launch/loading:** an illustrated banner tells players the game is loading, not an array of apparently tappable fighter cards. Keep the loading animation in its own strip; remove it before the actionable Start button appears. Preserve loading/readiness semantics when changing the screen.
- **Setup:** display supported modes as direct choices. Let arrows and swipe move the visible arena preview while keeping Ready in the same accessible spot. Let the selected arena supply the energy through art and accents, not a busy layer across the controls. Do not stretch arena art or change the collision plane.
- **Fighter select:** make the fighters large and animated, keep a continuous roster with all fighters reachable; verify forward/back wrap without changing the inactive slot. Distinguish P1 from the opponent with labels as well as color. Keep story and match options secondary. No popup may cover Start Match.
- **Finish:** show the result of the last action before covering it. Preserve the defeated fighter and avoid a full-screen modal during the K.O. or win beat. Check K.O./Double K.O. separately from Time Up; the winner or Draw follows, then the lower results bar. Keep Rematch and Main Menu visible. Reconnect/rematch must reset HP, timers, and presentation; respect reduced motion.
- **Evidence:** render and click through the actual game on standard and compact landscape, plus a representative wide notched layout. Capture Start, Setup, Fighter Select, live arena, finish beat, results, and rematch. Actively check both slots, all arena/roster endpoints, touch and focus, and option panels open. On Android, prove the arena art actually renders; a live match marker also passed one build that showed no arena background. A rendered phone-shaped Godot window is not a native device test.
- **Promotion:** pin the render and playthrough to the source/build being published. Distinguish unsigned iPhone compile, simulator run, and real-device testing. Use the [device evidence skill](../smashfrnds-device-qa/SKILL.md) for package checks and the [readable interface skill](../smashfrnds-readable-interface/SKILL.md) for focused layout/input.

For visual references, open [fighting-game references](references/fighting-game-visuals.md). Borrow the hierarchy or pacing, not screenshots, type, branding, or effects.
