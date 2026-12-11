---
name: smashfrnds-readable-interface
description: Tune and verify SmashFrnds fighter select, captions, and touch HUD on compact landscape screens while preserving arcade navigation and combat inputs.
---

# Readable arcade interface

1. Capture the actual Godot window before editing at 1280×720 and 740×333; no mockup or resized desktop shot as evidence of runtime behavior.
2. Preserve a clear path: choose slot → choose fighter → Fight. Keep the face-off grounded and facing inward, story and captions readable, and Match options secondary. Do not move controls for decorative motion.
3. Show a complete, reachable roster on short touch windows. For a carousel, check swipe, arrows, keyboard/controller if supported, wrap across Taal and Blaze, opponent selection, and returning to the original slot. Do not strand one fighter on a mostly empty page. Inspect device safe areas and measure tap regions, not glyphs. The 740×333 rendered proxy is not a points or dp compliance test.
4. Make dialogue readable with a named speaker and a solid backing. Check it does not block roster, HP, or touch controls, and still conveys the cue with audio off.
5. Run `tests/fighter_select_probe.gd`, `tests/compact_roster_probe.gd` in an actual graphical window, and touch regressions. Inspect compact and wide layouts. For launch-through-rematch presentation, see [presentation QA](../smashfrnds-presentation-qa/SKILL.md). Report simulation separately from native mobile testing.

References: [Apple game controls](https://developer.apple.com/design/human-interface-guidelines/game-controls), [Android touch accessibility](https://developer.android.com/guide/topics/ui/accessibility/apps), [Xbox subtitle guidance](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/104).
